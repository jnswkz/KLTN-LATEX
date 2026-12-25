<#
.SYNOPSIS
    Biên dịch khóa luận (main.tex) thành PDF: pdflatex + biber, giống cấu hình CI.

.DESCRIPTION
    Thứ tự chọn công cụ (khi -Mode auto):
      1. TeX cài trên máy (MiKTeX / TeX Live): dùng latexmk nếu chạy được, nếu không thì
         tự chạy pdflatex -> biber -> pdflatex -> pdflatex.
      2. Docker Desktop (image texlive/texlive): khi máy không có TeX nhưng Docker đang chạy.
      3. Docker trong WSL: tự khởi động daemon nếu cần.
    Kết quả: build\main.pdf, đồng thời chép ra main.pdf ở thư mục gốc.

.EXAMPLE
    .\build.ps1                 # tự chọn công cụ
    .\build.ps1 -Open           # biên dịch xong mở PDF
    .\build.ps1 -Clean          # xóa thư mục build rồi biên dịch lại từ đầu
    .\build.ps1 -Mode docker    # ép dùng Docker Desktop
    .\build.ps1 -Mode wsl       # ép dùng Docker trong WSL (-WslDistro Ubuntu để chọn bản phân phối)
#>
[CmdletBinding()]
param(
    [ValidateSet('auto', 'local', 'docker', 'wsl')]
    [string]$Mode = 'auto',
    [switch]$Clean,
    [switch]$Open,
    [string]$DockerImage = 'texlive/texlive:latest',
    [string]$WslDistro = ''
)

$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot
$Doc = 'main'
$OutDir = Join-Path $Root 'build'

function Find-Tool([string]$name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        "$env:LOCALAPPDATA\Programs\MiKTeX\miktex\bin\x64\$name.exe",
        "$env:ProgramFiles\MiKTeX\miktex\bin\x64\$name.exe"
    )
    $candidates += Get-ChildItem 'C:\texlive\*\bin\windows', 'C:\texlive\*\bin\win64', 'C:\texlive\*\bin\win32' `
        -Filter "$name.exe" -ErrorAction SilentlyContinue | ForEach-Object FullName
    foreach ($c in $candidates) { if ($c -and (Test-Path $c)) { return $c } }
    return $null
}

function Invoke-Step([string]$exe, [string[]]$arguments) {
    Write-Host ">> $(Split-Path $exe -Leaf) $($arguments -join ' ')" -ForegroundColor Cyan
    # Công cụ ghi tiến trình ra stderr; không để PowerShell coi đó là lỗi, chỉ xét mã thoát.
    $ErrorActionPreference = 'Continue'
    & $exe @arguments 2>&1 | ForEach-Object { "$_" } | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "$(Split-Path $exe -Leaf) lỗi (mã $LASTEXITCODE). Xem build\$Doc.log" }
}

function Build-Local {
    $pdflatex = Find-Tool 'pdflatex'
    $biber = Find-Tool 'biber'
    if (-not $pdflatex) { return $false }
    if (-not $biber) { throw 'Có pdflatex nhưng thiếu biber. MiKTeX: mở MiKTeX Console và cài gói "biber".' }

    $texArgs = @('-interaction=nonstopmode', '-file-line-error', '-synctex=1', "-output-directory=$OutDir", "$Doc.tex")

    # latexmk cần Perl; nếu thiếu Perl thì chạy tay đủ các lượt.
    $latexmk = Find-Tool 'latexmk'
    $perl = Find-Tool 'perl'
    if ($latexmk -and $perl) {
        Invoke-Step $latexmk @('-pdf', '-interaction=nonstopmode', '-file-line-error', '-synctex=1', "-outdir=$OutDir", "$Doc.tex")
    }
    else {
        Write-Host 'Không dùng được latexmk (thiếu latexmk hoặc Perl): chạy pdflatex/biber thủ công.' -ForegroundColor Yellow
        Invoke-Step $pdflatex $texArgs
        Invoke-Step $biber @("--input-directory=$OutDir", "--output-directory=$OutDir", $Doc)
        Invoke-Step $pdflatex $texArgs
        Invoke-Step $pdflatex $texArgs
    }
    return $true
}

function Test-Docker {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { return $false }
    # Gọi qua cmd để stderr của docker không bị PowerShell 5.1 biến thành lỗi.
    cmd /c "docker info >nul 2>&1"
    return ($LASTEXITCODE -eq 0)
}

function Test-WslDocker {
    if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) { return $false }
    $wslArgs = @()
    if ($WslDistro) { $wslArgs += @('-d', $WslDistro) }
    cmd /c "wsl $($wslArgs -join ' ') -u root -e sh -c `"command -v docker`" >nul 2>&1"
    if ($LASTEXITCODE -ne 0) { return $false }
    # Daemon chưa chạy thì khởi động (WSL không có systemd thường không tự bật docker).
    cmd /c "wsl $($wslArgs -join ' ') -u root -e docker info >nul 2>&1"
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Khởi động Docker daemon trong WSL...' -ForegroundColor Yellow
        cmd /c "wsl $($wslArgs -join ' ') -u root -e /usr/sbin/service docker start >nul 2>&1"
        Start-Sleep -Seconds 3
        cmd /c "wsl $($wslArgs -join ' ') -u root -e docker info >nul 2>&1"
    }
    return ($LASTEXITCODE -eq 0)
}

function Build-WslDocker {
    if (-not (Test-WslDocker)) { return $false }
    $wslArgs = @()
    if ($WslDistro) { $wslArgs += @('-d', $WslDistro) }
    $linuxRoot = (& wsl @wslArgs -e wslpath -a ($Root -replace '\\', '/')).Trim()
    Write-Host "Dùng Docker trong WSL, image $DockerImage, thư mục $linuxRoot (lần đầu sẽ tải image, vài GB)." -ForegroundColor Yellow
    Invoke-Step 'wsl' ($wslArgs + @('-u', 'root', '-e', 'docker', 'run', '--rm', '-v', "${linuxRoot}:/work", '-w', '/work', $DockerImage,
        'latexmk', '-pdf', '-interaction=nonstopmode', '-file-line-error', '-synctex=1', '-outdir=build', "$Doc.tex"))
    return $true
}

function Build-Docker {
    if (-not (Test-Docker)) { return $false }
    Write-Host "Dùng Docker image $DockerImage (lần đầu sẽ tải về, vài GB)." -ForegroundColor Yellow
    $mount = "${Root}:/work"
    Invoke-Step 'docker' @('run', '--rm', '-v', $mount, '-w', '/work', $DockerImage,
        'latexmk', '-pdf', '-interaction=nonstopmode', '-file-line-error', '-synctex=1', '-outdir=build', "$Doc.tex")
    return $true
}

Push-Location $Root
try {
    if ($Clean -and (Test-Path $OutDir)) { Remove-Item $OutDir -Recurse -Force }
    New-Item -ItemType Directory -Force $OutDir | Out-Null

    $ok = switch ($Mode) {
        'local'  { Build-Local }
        'docker' { Build-Docker }
        'wsl'    { Build-WslDocker }
        default  { if (Build-Local) { $true } elseif (Build-Docker) { $true } else { Build-WslDocker } }
    }

    if (-not $ok) {
        Write-Host @'
Không tìm thấy công cụ biên dịch. Chọn một trong các cách:
  1. Cài MiKTeX:   winget install MiKTeX.MiKTeX   (lần build đầu MiKTeX sẽ hỏi cài thêm gói; bật "install missing packages on-the-fly")
     và Perl cho latexmk (không bắt buộc): winget install StrawberryPerl.StrawberryPerl
  2. Cài TeX Live: https://tug.org/texlive/windows.html
  3. Mở Docker Desktop rồi chạy lại:  .\build.ps1 -Mode docker
     hoặc cài Docker trong WSL rồi chạy:  .\build.ps1 -Mode wsl
  4. Đẩy lên GitHub: workflow .github/workflows tự build và đính kèm PDF.
'@ -ForegroundColor Red
        exit 1
    }

    $pdf = Join-Path $OutDir "$Doc.pdf"
    if (-not (Test-Path $pdf)) { throw "Không thấy $pdf. Xem build\$Doc.log" }
    Copy-Item $pdf (Join-Path $Root "$Doc.pdf") -Force

    $log = Join-Path $OutDir "$Doc.log"
    if (Test-Path $log) {
        $undef = Select-String -Path $log -Pattern 'undefined (references|citations)|Citation .* undefined|Reference .* undefined' |
            Select-Object -First 10
        if ($undef) {
            Write-Host 'Cảnh báo tham chiếu/trích dẫn chưa xác định:' -ForegroundColor Yellow
            $undef | ForEach-Object { Write-Host "  $($_.Line)" }
        }
    }
    Write-Host "Xong: $Root\$Doc.pdf" -ForegroundColor Green
    if ($Open) { Invoke-Item (Join-Path $Root "$Doc.pdf") }
}
finally {
    Pop-Location
}
