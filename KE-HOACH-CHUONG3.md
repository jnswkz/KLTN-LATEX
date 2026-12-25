# Kế hoạch viết Chương 3 — Phương pháp đề xuất (chưa gồm phần AI)

*Lập ngày 24/12/2026, sau khi đối chiếu với mã nguồn hiện có trong `D:\tem`.*

## 1. Hiện trạng và phạm vi

- `chapters/chapter3.tex` hiện chỉ có khung mẫu của UIT gồm 4 mục: Phát biểu bài toán, Kiến trúc tổng quan, Chi tiết phương pháp (Thành phần 1, 2), Độ phức tạp. Chưa có nội dung.
- Nhãn `chap:phuongphap` đã được Chương 2 tham chiếu, nên giữ nguyên.
- **Phần AI để trống:** gồm mục Động cơ học máy (đặc trưng, LightGBM, ONNX, suy diễn theo cửa sổ). Chỉ giữ một khung mục, ghi chú `% TODO`, và một đoạn ngắn nêu **giao diện** của thành phần này với phần còn lại. Lý do: Hợp nhất quyết định và đường ống bất đồng bộ đều dùng điểm $S_{ml}$, nên cần biết thành phần AI nhận gì và trả gì, nhưng không cần biết bên trong.
  - Ghi chú: mã của tác tử đã chuyển sang mô hình chấm theo cửa sổ 30 giây với `FeatureVector16` (thư mục mô hình `fd1`, `models/Fusion`), khác với mô tả 14 đặc trưng trong kế hoạch cũ. Đây là việc của phần AI, sẽ chốt sau.
- **Hợp nhất quyết định (3.7) vẫn viết ở đợt này.** Mục này là các phép tính tất định trên điểm luật, điểm đồ thị và $S_{ml}$; $S_{ml}$ được coi như một đầu vào trong $[0,1]$.

## 2. Cấu trúc đề xuất (thay khung mẫu)

Bỏ "Thành phần 1/2". Chia theo đường đi của một sự kiện qua tác tử, mỗi mục tương ứng một khối trên hình kiến trúc.

| Mục | Tiêu đề | Nhãn | Ước lượng |
|---|---|---|---|
| 3.1 | Phát biểu bài toán | `sec:baitoan` | 1 trang |
| 3.2 | Kiến trúc tổng quan của tác tử | `sec:kientruc` | 2 trang, 2 hình |
| 3.3 | Thu thập và chuẩn hóa sự kiện ETW | `sec:thuthap` | 2 trang |
| 3.4 | Đồ thị hành vi và cắt tỉa | `sec:dothi` | 2,5 trang |
| 3.5 | Động cơ luật Sigma biên dịch trước | `sec:dongcoluat` | 3 trang |
| 3.6 | Động cơ học máy — **CHỪA** | `sec:dongcoai` | khung + 1 đoạn giao diện |
| 3.7 | Hợp nhất quyết định | `sec:hopnhat` | 2 trang |
| 3.8 | Phản ứng cục bộ | `sec:phanung` | 1,5 trang |
| 3.9 | Triển khai dạng dịch vụ Windows | `sec:trienkhai` | 0,5 trang |
| 3.10 | Phân tích chi phí xử lý | `sec:chiphi` | 1 trang |

Tổng khoảng 15–16 trang, chưa kể phần AI.

## 3. Nội dung từng mục và nguồn trong mã

### 3.1 Phát biểu bài toán
- **Đầu vào:** luồng sự kiện chuẩn hóa $e = (\text{kind}, t, pid, ppid, \text{process\_name}, \text{process\_path}, \text{parent\_name}, \text{command\_line}, \text{start\_time}, \text{target}, \text{is\_system}, \text{token\_elevated}, \ldots)$.
  - Nguồn: `etw-telemetry-collector-master/include/etwc/normalizer/normalized_event.hpp`.
- **Đơn vị đánh giá:** tiến trình, định danh bằng cặp $(pid, start\_time)$ để không nhầm khi PID bị tái dụng (theo chú thích trong cùng tệp).
- **Đầu ra cho mỗi sự kiện:**
  - điểm $S_{final} \in [0,1]$;
  - mức cảnh báo thuộc 5 mức (đặt tên theo `AlertLevel` trong mã);
  - hành động phản ứng.
- **Ràng buộc thiết kế**, nối với nhận xét ở Mục 2.3:
  - (i) xử lý hoàn toàn trên điểm cuối, không cần máy chủ;
  - (ii) luồng thu sự kiện không bao giờ bị chặn bởi bước phân tích chậm;
  - (iii) bộ nhớ đồ thị được giới hạn;
  - (iv) phản ứng không được kết thúc tiến trình hệ thống thiết yếu.
- Công thức: một phương trình định nghĩa ánh xạ $f: e_t, G_t \mapsto (S_{final}, \ell, a)$.

### 3.2 Kiến trúc tổng quan
- **Hình 3.1 — luồng dữ liệu** (TikZ, cùng phong cách với Hình 1.1): ETW sensor → Normalizer → RingBuffer → BehaviorGraph (+SQLite, Pruner) → [Rule Engine ∥ ML Engine] → DecisionFusion → LocalResponse → AlertStore. Khối ML vẽ nét đứt và ghi "Mục 3.6".
- **Hình 3.2 — mô hình luồng:**
  - luồng callback của ETW đẩy sự kiện vào RingBuffer;
  - luồng xử lý (consumer) cập nhật đồ thị, ghi SQLite, rồi chạy tuần tự luật → ML → mẫu đồ thị → hợp nhất → phản ứng ngay trong callback `event_sink` (đã viết trong 3.2, theo `edr-agent-master/src/service/main.cpp`);
  - **Đã sửa khi viết:** dịch vụ thật KHÔNG dùng `MlQueue` hay luồng ML worker. Hai thứ này chỉ có trong `edr_agent` (runner replay offline). Bộ đệm vòng chặn khi đầy, không bỏ sự kiện;
  - đồ thị chỉ được truy cập trên luồng consumer, nên không cần khóa.
  - Nguồn: chú thích đầu `edr-agent-master/src/agent/main.cpp`, `include/edr/ml/ml_queue.hpp`.
- **Bảng 3.1 — thành phần, repo, trách nhiệm.** Bốn repo: `etw-telemetry-collector`, `rule-engine`, `ai-engine`, `edr-agent` (superproject ghép các repo con bằng `add_subdirectory`).

### 3.3 Thu thập và chuẩn hóa
- **Bốn provider nhân**, bật trực tiếp theo GUID qua krabsetw: Kernel-Process `{22FB2CD6-…}`, Kernel-File `{EDD08927-…}`, Kernel-Registry `{70EB4F03-…}`, Kernel-Network `{7DD42A49-…}`.
  - Nguồn: `include/etwc/sensor/providers.hpp:14-25`.
  - Chỉ những mã sự kiện cần thiết được giữ lại (`is_wanted_event`). Bảng 2.1 đã liệt kê các mã này nên chỉ tham chiếu.
- **Dòng lệnh:**
  - lấy từ phiên NT Kernel Logger (`kernel_process_session.hpp`);
  - nếu thiếu thì đọc từ PEB của tiến trình (`peb_reader.hpp`);
  - có bộ đệm `command_line_cache.hpp` cho dòng lệnh đến muộn, và SQLite cập nhật bổ sung theo UUID (`sqlite_store.hpp:37`).
- **Chuẩn hóa đường dẫn** từ dạng NT sang DOS (`path_normalizer.hpp`). Lý do: luật Sigma viết theo đường dẫn DOS (trường `Image`).
- **Normalizer:**
  - các `EventKind` thực sự được sinh ra: ProcessCreate/Terminate, FileRead/Write/Delete/Rename, RegCreateKey/SetValue/DeleteKey, NetConnect;
  - bộ đệm phả hệ pid → thông tin tiến trình;
  - các nhãn `is_system` và `token_elevated`.
- **Cấu hình mặc định** (`config/collector.json`):
  - bộ đệm ETW 128 KB, từ 64 đến 512 bộ đệm;
  - `trace_file_read = false` (đọc tệp tắt mặc định vì khối lượng lớn — cần nói rõ).

### 3.4 Đồ thị hành vi và cắt tỉa
- **Định nghĩa** kế thừa phương trình `eq:provenance-graph` ở Chương 2:
  - nút là tiến trình, tệp, khóa Registry hoặc điểm cuối mạng;
  - mỗi ProcessCreate sinh một nút tiến trình mới (chống tái dụng PID);
  - cạnh được gộp theo bộ ba $(src, dst, kind)$, kèm bộ đếm `count`.
  - Nguồn: `behavior_graph.hpp`, `behavior_graph.cpp`.
- **Cắt tỉa** (`pruner.hpp`), chạy theo chu kỳ `prune_interval_ms = 5000`:
  - (a) `purge_dead_nodes`: giải phóng nhánh đã kết thúc và không còn con sống;
  - (b) `collapse_clean_subgraphs`: thu gọn cây con của 7 tiến trình hệ thống chạy lâu dài (explorer, services, svchost, lsass, csrss, wininit, winlogon);
  - giới hạn mềm `soft_vertex_limit = 200000`.
  - Đặt cạnh khái niệm "bùng nổ phụ thuộc" ở 2.1.4 và cách UNICORN dùng bản phác thảo. Khóa luận chọn cắt tỉa theo vòng đời thay vì phác thảo; nêu được và mất của lựa chọn này.
- **Lưu trữ:**
  - SQLite chế độ WAL, ghi theo lô (`kFlushThreshold = 512`, `sqlite_store.cpp:78`, cộng hẹn giờ 1 giây — cần kiểm lại hằng số hẹn giờ trước khi viết);
  - `INSERT OR IGNORE` theo UUID.
- **Thuật toán 3.1** (giả mã): cập nhật đồ thị cho một sự kiện. Cần thêm gói `algorithm2e` hoặc `algorithmicx` vào `main.tex` (hiện chưa có), hoặc viết dạng danh sách đánh số.

### 3.5 Động cơ luật Sigma biên dịch trước
- **Đường ống AOT** (Hình 3.3): YAML Sigma → AST → sinh mã C++20 → biên dịch cùng tác tử.
  - Nguồn: `rule-engine/compiler/sigma_aotc`, `include/re/generated/generated_rules.hpp`.
  - Lý do: không phải thông dịch luật lúc chạy, không cấp phát động trên đường nóng (README).
- **Chọn tập luật:**
  - kho SigmaHQ có 2842 luật;
  - lọc mức `medium` trở lên được 1129 luật;
  - loại 7 luật trong `data/rule_exclude.txt`;
  - còn **1122 luật được biên dịch** (`kRuleCount = 1122`).
  - Lý do chọn (đánh đổi độ phủ và FPR) chỉ nêu tóm tắt và trỏ sang Chương 4; số đo nằm ở `docs/replay-harness.md`.
- **Danh sách trắng kép và ba trạng thái** Clean / Critical / Unknown (Hình 3.4, lưu đồ). Nguồn whitelist: `data/whitelist/microsoft_signed.json`.
  - Nêu nguyên tắc: whitelist chỉ gồm tiến trình hệ thống Microsoft, không bỏ qua trình duyệt.
- **Tối ưu độ trễ:**
  - (1) chỉ mục cấp 2 theo `process_name`;
  - (2) các hàm so khớp chuyên biệt `iequals/istarts/iends/icontains` thay cho glob;
  - (3) Aho–Corasick lọc luật ứng viên;
  - (4) RE2 cho biểu thức chính quy.
  - Cần thêm hai mục tài liệu: `aho1975efficient` và `cox2010re2` (đã đề xuất trong KE-HOACH-CHUONG2.md, cần kiểm chứng trước khi thêm).
- Chỉ nêu cơ chế; số đo độ trễ (p50 khoảng 4 µs) để ở Chương 4.

### 3.6 Động cơ học máy — CHỪA
Chỉ viết đoạn giao diện, khoảng 5 dòng:
- **đầu vào:** vector đặc trưng trích từ đồ thị hành vi quanh tiến trình;
- **đầu ra:** $S_{ml} \in [0,1]$;
- trong dịch vụ thật, chạy đồng bộ trên luồng xử lý; biến thể `MlQueue` drop-oldest chỉ có ở runner replay `edr_agent`;
- khi hàng đợi đầy, công việc cũ nhất bị bỏ (drop-oldest) để không bao giờ chặn luồng consumer (`ml_queue.hpp:22`);
- chi tiết mô hình để lại `% TODO`.

### 3.7 Hợp nhất quyết định
- **Phương trình** (theo `include/edr/fusion/decision_fusion.hpp:11-60`):
  - $s_{rule} = 1$ nếu luật kết luận Critical, ngược lại $0$;
  - $s_{graph} = P_{graph} = 0{,}2$ nếu khớp mẫu đồ thị;
  - $C_{susp}$ = số tín hiệu nghi ngờ trong ba tín hiệu: luật Critical, $S_{ml} \ge 0{,}7$, khớp mẫu đồ thị;
  - $S_{base} = 1$ nếu luật kết luận Critical, ngược lại $S_{base} = S_{ml}$ (`decision_fusion.hpp:50`);
  - $s = S_{base} + s_{graph}$; nếu $C_{susp} \ge 2$ thì $s \leftarrow 1{,}3\,s$; cuối cùng $S_{final} = \mathrm{clamp}(s, 0, 1)$ (dòng 58–60).
  - Khi ML chưa chấm (`ml_scored = false`), $S_{ml}$ được tính là 0. Hệ quả: tầng luật và đồ thị vẫn hoạt động khi ML vắng mặt — nên nêu như một tính chất của thiết kế.
- **Bảng 3.2 — ngưỡng 5 mức:** 0,3 / 0,5 / 0,7 / 0,9.
- **Bảng 3.3 — 4 mẫu đồ thị** (`graph_pattern.hpp`): Office sinh trình thông dịch kịch bản hoặc LOLBin; trình thông dịch kịch bản sinh LOLBin; explorer chạy tệp trong thư mục tạm; mshta/rundll32 kết nối mạng.
  - Liên hệ với các kỹ thuật ở Bảng 2.2 và các kỹ thuật T1218 trong tập ART.
- Lưu ý: mọi hằng số nằm trong `Config` để chạy ablation (Chương 4).

### 3.8 Phản ứng cục bộ
- **Bảng 3.4 — bậc thang phản ứng** (`local_response.hpp:66-120`):
  - dưới Medium: không làm gì;
  - Medium: ghi cảnh báo;
  - High: `ALERTED`, hoặc `WOULD_ISOLATE` ở chế độ enforce. **Cô lập mạng chưa hiện thực**, chỉ ghi nhận — phải viết đúng như vậy;
  - Critical: `WOULD_TERMINATE` (dry_run) hoặc kết thúc thật cây tiến trình theo thứ tự từ lá lên gốc (enforce).
- Chỉ phản ứng khi mức của tiến trình **tăng bậc** so với lần trước, để tránh bão cảnh báo.
- **Danh sách cho phép cứng:** csrss, wininit, services, lsass, winlogon, smss, System, MemCompression, Registry, và chính tác tử. Tiến trình trong danh sách bị bỏ qua với trạng thái `SKIPPED_ALLOWLIST`.
- **Mặc định `dry_run`:** an toàn khi thử nghiệm trên máy thật.
- **AlertStore:** ghi cảnh báo trước khi hành động; mã cảnh báo được sinh từ $(pid, timestamp)$.
- **Hình 3.5:** lưu đồ phản ứng.

### 3.9 Triển khai dạng dịch vụ
- `edr_service` chạy dưới LocalSystem qua SCM, có chế độ `--console` để gỡ lỗi.
- Đường dẫn mặc định: `%ProgramData%\EdrAgent\alerts.db` và tệp nhật ký.
- Đóng gói MSI bằng WiX (`packaging/wix`).
- Nguồn: đầu tệp `src/service/main.cpp`.
- Viết đúng mức đã đạt: chỉ nói những gì đã chạy được.

### 3.10 Phân tích chi phí xử lý
- Mỗi sự kiện:
  - cập nhật đồ thị: tra bảng băm, trung bình $O(1)$;
  - luật: nhờ chỉ mục và Aho–Corasick, chỉ đánh giá tập luật ứng viên chứ không phải cả $R = 1122$ luật;
  - hợp nhất: $O(1)$.
- Bộ nhớ bị chặn bởi Pruner và `soft_vertex_limit`.
- Số đo thực tế để ở Chương 4, chương này chỉ phân tích.
- Không dùng biểu thức $O(R \times |E|)$ trong sườn cũ, vì không khớp với mã.

## 4. Chỗ lệch mới phát hiện khi đối chiếu (cần xử lý)

| # | Bản thảo / tài liệu cũ | Mã nguồn | Đề xuất |
|---|---|---|---|
| M1 | Ch.1 mục Phạm vi (dòng 74) ghi Network gồm "truy vấn DNS" | `EventKind::DnsQuery` có khai báo và được đồ thị xử lý, nhưng **Normalizer không bao giờ sinh ra** (không có provider DNS) | Bỏ "truy vấn DNS" khỏi Ch.1, hoặc hiện thực provider DNS-Client |
| M2 | Kế hoạch cũ ghi 1129 luật | Biên dịch thực tế `kRuleCount = 1122` (1129 trừ 7 luật bị loại) | Dùng 1122 cho số luật chạy; 1129 là số trước khi loại |
| M3 | Kế hoạch cũ ghi `MlQueue` 2048 và coi là kiến trúc live | Mặc định 4096, và `MlQueue` chỉ dùng trong runner replay `edr_agent`; `edr_service` chạy ML đồng bộ | Không mô tả `MlQueue` như kiến trúc của tác tử; nếu nhắc thì ghi rõ là biến thể đo offline |
| M4 | README rule-engine: "vector 16 chiều", "~70% sự kiện sạch" | Clean đo được 23,45% (benign) và 66,36% (art-03) | Không trích README; dùng số trong `replay-harness.md` ở Chương 4 |
| M5 | Chú thích `pruner.hpp`: "RAM 20–40 MB" | Chưa có số đo riêng cho collector | Không trích; dùng RAM 118 MB đo toàn tác tử |
| M6 | Mức High "cô lập" | Chỉ ghi chuỗi `WOULD_ISOLATE`, không có mã cô lập mạng | Viết "ghi nhận đề xuất cô lập"; nêu ở Hạn chế (Ch.5) |

## 5. Danh sách hình, bảng, phương trình

| Loại | Số | Nội dung | Cách làm |
|---|---|---|---|
| Hình | 3.1 | Luồng dữ liệu toàn tác tử | TikZ |
| Hình | 3.2 | Mô hình luồng (callback / consumer / ML worker) | TikZ |
| Hình | 3.3 | Đường ống biên dịch luật AOT | TikZ |
| Hình | 3.4 | Lưu đồ phán quyết luật (whitelist → luật → 3 trạng thái) | TikZ |
| Hình | 3.5 | Lưu đồ phản ứng | TikZ |
| Bảng | 3.1 | Thành phần – repo – trách nhiệm | tabularx |
| Bảng | 3.2 | Ngưỡng 5 mức cảnh báo | tabularx |
| Bảng | 3.3 | 4 mẫu đồ thị và kỹ thuật ATT&CK liên quan | tabularx |
| Bảng | 3.4 | Bậc thang phản ứng theo mức và chế độ | tabularx |
| Phương trình | 3.1–3.5 | Bài toán, $s_{rule}$, $C_{susp}$, $S_{final}$, ánh xạ mức | equation |
| Thuật toán | 3.1 | Cập nhật đồ thị cho một sự kiện | cần quyết định gói |

## 6. Thứ tự viết

1. 3.1 và 3.2 trước: dựng khung lập luận và hai hình kiến trúc. Mọi mục sau đều trỏ về đây.
2. 3.3 và 3.4: lớp nền tảng, nhiều chi tiết nhất trong mã.
3. 3.5: động cơ luật. Kiểm chứng và thêm tài liệu Aho–Corasick, RE2.
4. 3.7 và 3.8: hợp nhất và phản ứng. Đọc lại `decision_fusion.hpp` trước khi viết công thức.
5. 3.9 và 3.10, rồi chèn khung 3.6.
6. Biên dịch, rà văn phong theo RA-SOAT-VAN-PHONG.md: không dùng tính từ đánh giá thiếu số liệu, mọi số phải có nguồn, dùng thuật ngữ thống nhất.

## 7. Cần chốt trước khi viết

1. Đồng ý thay khung mẫu bằng cấu trúc 10 mục ở Mục 2?
2. M1 (DNS): sửa Ch.1, hay hiện thực provider DNS?
3. Giả mã: thêm gói `algorithm2e` vào `main.tex`, hay viết dạng danh sách?
