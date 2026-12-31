# Kế hoạch viết tiếp (cập nhật 29/12/2026)

Bản này thay phần "việc còn lại" của `KE-HOACH-VIET-TIEP.md`. Chi tiết nội dung từng mục của Chương 3 vẫn theo `KE-HOACH-CHUONG3.md`.

## 1. Hiện trạng

| Phần | Trạng thái | Ghi chú |
|---|---|---|
| Chương 1 | xong, cần rà lại cho khớp | xem việc V5 |
| Chương 2 | xong | còn 1 TODO chờ Đức trả lời (Q3: công cụ dựng `Autoencoder.onnx`, `Fusion.onnx`) |
| 3.1–3.4 | xong | |
| 3.5 Động cơ luật | **chưa viết, đang bị chặn** | chờ sửa 3 lỗi theo `D:\tem\YEU-CAU-SUA-RULE-ENGINE.md`. Kiểm tra ngày 29/12: **chưa sửa** (`ParentImage` vẫn ánh xạ sang `parent_name`, AC vẫn chỉ quét 3 trường, `kRuleCount` vẫn 1122, mã sinh từ 8/12) |
| 3.6 Động cơ học máy | xong | còn TODO Q2 (quy tắc cha -- con trong `spec.json`) |
| 3.7 Hợp nhất quyết định | chưa viết | không bị chặn |
| 3.8 Phản ứng cục bộ | chưa viết | không bị chặn; `local_response.hpp` sửa ngày 24/12, phải đọc lại |
| 3.9 Triển khai dạng dịch vụ | chưa viết | không bị chặn; nguồn: `src/service/main.cpp`, `D:\tem\KE-HOACH-BUILD-MSI.md` |
| 3.10 Chi phí | có đoạn về học máy | còn thiếu phần thu thập, đồ thị, luật, hợp nhất |
| Chương 4 | có khung, phần dữ liệu FD1 và tỷ trọng độ lợi | thiếu dữ liệu ETW, độ đo, gần hết kết quả |
| Chương 5 | trống | |
| Tóm tắt, phụ lục | trống | |

## 2. Những việc đang chặn

| # | Việc chặn | Ảnh hưởng | Ai xử lý |
|---|---|---|---|
| C1 | Sửa rule-engine (lỗi `ParentImage`, 21 luật không được định tuyến, chuỗi lọc AC), tải lại bộ luật SigmaHQ r2026-04-01, sinh lại mã | 3.5, toàn bộ số liệu về động cơ luật ở Chương 4 | agent khác theo `YEU-CAU-SUA-RULE-ENGINE.md` |
| C2 | **Dữ liệu thực nghiệm ETW.** `etwc-datasets/` (benign, Atomic Red Team) không có trong `D:\tem`. Phòng lab `docker-lab` cần KVM nhưng máy hiện tại không có `/dev/kvm` | Chương 4 phần động cơ luật và toàn tác tử (MTTD, CPU, RAM) | bạn: tìm lại bộ dữ liệu cũ hoặc dùng một máy có KVM / máy ảo Windows để thu lại |
| C3 | Đức trả lời Q1–Q5 trong `YEU-CAU-VIET-PHAN-AI.md`, gồm cả việc chọn mô hình chính trên tác tử (Q1) | câu kết của 3.6, Chương 4 phần học máy | Đức và cả nhóm |
| C4 | Chưa chạy thử trên ETW thật: IPv6 (đã sửa mã, chưa build, chưa chạy ctest) và DNS (mặc định tắt) | câu chữ ở 3.3 và phạm vi ở Chương 1 | chạy khi có máy thử (cùng C2) |

## 3. Thứ tự viết

### Giai đoạn 1: làm ngay, không bị chặn

| # | Việc | Nguồn | Sản phẩm |
|---|---|---|---|
| V1 | **3.7 Hợp nhất quyết định** | `edr-agent/include/edr/fusion/decision_fusion.hpp`, `graph_pattern.hpp`, `contracts/fusion.hpp` | công thức $S_{\text{base}}$, $s_{\text{graph}}=0{,}2$, $C_{\text{susp}}$, hệ số khuếch đại 1,3, ánh xạ 5 mức; Bảng ngưỡng 5 mức; Bảng 4 mẫu đồ thị kèm kỹ thuật ATT&CK. Nối với $S_{\text{ml}}$ đã hiệu chỉnh ở 3.6.6 |
| V2 | **3.8 Phản ứng cục bộ** | `local_response.hpp` (bản 24/12), `win32_killer.hpp` | bậc thang phản ứng theo mức và chế độ (dry-run/enforce), danh sách tiến trình được bảo vệ, kết thúc cây tiến trình; lưu đồ TikZ. Mức High chỉ ghi `WOULD_ISOLATE`, không có cô lập mạng thật (M6) |
| V3 | **3.9 Triển khai dạng dịch vụ** | `src/service/main.cpp`, `scripts/build-msi-all.ps1`, `KE-HOACH-BUILD-MSI.md` | vòng đời Windows Service, cấu hình mặc định (dry-run, đường dẫn mô hình), mỗi mô hình một MSI, kho cảnh báo SQLite |
| V4 | **3.10 phần còn lại** | 3.3–3.4, 3.7 | độ phức tạp mỗi sự kiện của từng bước; bộ nhớ đồ thị theo ngưỡng cắt tỉa. Chỉ phân tích, không có số đo |
| V5 | **Rà Chương 1 cho khớp với Chương 3** | | DNS: giữ trong phạm vi nhưng ghi "tùy chọn, mặc định tắt"; mục tiêu cụ thể về học máy: nêu các mô hình thật (LightGBM, xếp chồng, AE/IF đối chứng); mục phương pháp: thêm dữ liệu DARPA FiveDirections-1 |

### Giai đoạn 2: sau khi gỡ C1

| # | Việc | Ghi chú |
|---|---|---|
| V6 | **3.5 Động cơ luật** | viết theo mã đã sửa; dàn ý ở `KE-HOACH-CHUONG3.md` §3.5 và các ghi chú ngày 25/12 (danh sách trắng chỉ xét chủ thể, ràng buộc `explorer.exe` quá rộng, 4 mẫu RE2 viết tay không sinh từ Sigma, mức luật chỉ giữ làm độ nghiêm trọng). Hình đường ống AOT và lưu đồ ba trạng thái. Dùng `aho1975efficient`, `google_re2` (đã có trong bib) |

### Giai đoạn 3: Chương 4 (sau C1, C2, C3)

| # | Mục | Nội dung |
|---|---|---|
| V7 | 4.1 Dữ liệu và môi trường | bộ dữ liệu ETW thu trên máy ảo (lành tính, Atomic Red Team): số sự kiện, thời lượng, kịch bản; cấu hình máy; phiên bản các thành phần. FD1 đã có |
| V8 | 4.2 Độ đo | gom định nghĩa precision, recall, F1, AP, FPR, MTTD, CPU, RAM, độ trễ mỗi sự kiện về một chỗ |
| V9 | 4.3 Kết quả | (a) động cơ luật: tỷ lệ Clean, độ phủ, FPR, độ trễ p50/p99, trước và sau khi sửa rule-engine; (b) học máy: bảng của Đức và bảng thông số các mô hình ONNX; (c) toàn tác tử: MTTD, CPU, RAM; (d) so sánh từng thành phần riêng lẻ: chỉ luật, chỉ học máy, hợp nhất, bật/tắt danh sách trắng, regex, Sigma (`RuleEngine` đã có cờ cho việc này) |
| V10 | 4.4 Thảo luận | phải nêu rõ: danh sách loại 7 luật được suy ra từ chính tập lành tính dùng để đo (rò rỉ dữ liệu, cần tập kiểm thử riêng hoặc ghi là giới hạn); đặc trưng luồng xấp xỉ của mô hình xếp chồng; mô hình huấn luyện trên DARPA nhưng chạy trên ETW |

### Giai đoạn 4: hoàn thiện

| # | Việc |
|---|---|
| V11 | **Chương 5**: đối chiếu từng mục tiêu ở 1.2.2 với kết quả; hạn chế (không cô lập mạng, không thu sự kiện luồng và nạp ảnh nên không phát hiện trực tiếp T1055, danh sách trắng theo chủ thể, đặc trưng xấp xỉ, rò rỉ của danh sách loại luật); hướng phát triển |
| V12 | **Tóm tắt** (`misc/abstraction.tex`): viết cuối cùng, mọi con số lấy từ Chương 4 |
| V13 | **Phụ lục**: (A) danh sách 7 luật bị loại và lý do, ánh xạ trường Sigma sang trường sự kiện; (B) ví dụ `model.json`/`spec.json`, hệ số đầy đủ của mô hình xếp chồng, danh sách đặc trưng |
| V14 | **Rà soát toàn bộ**: văn phong theo `RA-SOAT-VAN-PHONG.md`; thuật ngữ; giải thích tiếng Anh chỉ ở lần đầu; mọi `\cite` có trong bib và đã kiểm chứng; danh mục viết tắt; xóa mọi `% TODO`; biên dịch sạch |

## 4. Đề xuất lịch

| Thời gian | Việc |
|---|---|
| 29/12 – 02/01 | V1–V5 (Giai đoạn 1). Song song: gửi `YEU-CAU-SUA-RULE-ENGINE.md` cho agent khác, gửi `YEU-CAU-VIET-PHAN-AI.md` cho Đức, tìm dữ liệu hoặc máy thử (C2) |
| 03/01 – 07/01 | V6 (3.5) khi C1 xong; chạy lại harness đo động cơ luật |
| 06/01 – 14/01 | thu dữ liệu và đo toàn tác tử; V7–V10 (Chương 4) |
| 15/01 – 20/01 | V11–V14, nộp bản hoàn chỉnh cho giảng viên hướng dẫn |

Lịch giả định C1 xong trước 05/01 và có máy thử trước 08/01. Nếu C2 không giải quyết được, Chương 4 chỉ còn số liệu replay ngoại tuyến (`replay-harness.md`) và FD1; khi đó phải ghi rõ trong Chương 4 và Chương 5 là chưa đo trên điểm cuối thật.

## 5. Cập nhật 30/12/2026 (sau khi ghép bản của Đức)

- Đã ghép từ `MD-docs-4-5`: Chương 4 (dữ liệu FD1, cấu hình, độ đo, kết quả 5 mô hình, đối chiếu ONNX, độ trễ, thảo luận), Chương 5 (bản đầu, chỉ phần học máy), viết tắt PR-AUC/ROC-AUC, 2 mục bib.
- C3 gỡ một phần: Q1 (LightGBM tĩnh là mô hình chính) và Q4 (điều kiện đo độ trễ) đã có câu trả lời. Còn Q2, Q3, Q5.
- Chương 1 có Bảng 1.1 các mốc định lượng lấy từ đề cương (F1 > 92%, FPR < 0,5%, MTTD < 100 ms, CPU < 3%, RAM < 150 MB, mất sự kiện < 0,1%).
- V11 (Chương 5) giờ là bổ sung: thêm kết luận và hạn chế cho động cơ luật, hợp nhất, phản ứng (danh sách được bảo vệ chỉ xét tiến trình kích hoạt; bảng mức theo PID không được xóa; ghi cảnh báo sau khi kết thúc tiến trình), và đối chiếu đủ sáu mốc của Bảng 1.1.
- 30/12: xong V1–V5 (3.7, 3.8, 3.9, 3.10, rà Chương 1). Chương 3 chỉ còn 3.5 (chờ sửa rule-engine) và cập nhật |A_c| ở 3.10 sau khi sinh lại luật.
- Đo tỷ lệ mất sự kiện ETW không cần sửa mã: chạy `edr_service.exe --console 2> stats.log`, đọc các dòng "Stats:" mỗi 60 s; số sự kiện/giây và phân bố theo loại lấy từ %ProgramData%\EtwCollector\data\telemetry.sqlite. Đã báo session EDR-agent.
