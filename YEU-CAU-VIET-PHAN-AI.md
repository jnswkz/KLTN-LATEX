# Yêu cầu: hoàn thiện phần AI của khóa luận

**Người nhận:** người phụ trách mô hình học máy (Đức).

**Tình trạng hiện tại:**
- Phần cộng sự viết đã được gộp vào `KLTN-LATEX-main` và sửa ngôn ngữ, cụ thể ở các vị trí sau:
  - Chương 2: mục 2.1.2.2 (`subsubsec:ml-process`).
  - Chương 3: mục 3.6 (`sec:dongcoai`) và đoạn chi phí trong 3.10.
  - Chương 4: mục 4.1.1.1 (`subsubsec:fd1`) và mục 4.3.1 (`subsec:kq-ml`).
- Bản này kiểm tra trên mã ngày 25/12/2026, gồm `ai-engine-master`, `edr-agent-master/models/*` và `kltn-model/`.

**Cách làm:** viết thẳng vào các tệp `.tex` nói trên và giữ nguyên các nhãn `\label`. Biên dịch bằng `.\build.ps1 -Mode wsl`. Sau mỗi phần, kiểm tra log không có lỗi và không có Overfull.

---

## Quy ước viết (đã áp dụng cho toàn khóa luận)

- **Không dùng chủ ngữ "nhóm".** Viết câu bị động hoặc dùng "khóa luận". Chỉ lời cảm ơn mới dùng "nhóm".
- **Thuật ngữ đã chốt:**
  - đồ thị phả hệ (không viết đồ thị nguồn gốc / truy vết nguồn gốc);
  - cha -- con (viết trong LaTeX là `cha -- con`);
  - báo động giả (không viết cảnh báo sai);
  - điểm cuối, tác tử;
  - vectơ (không viết véc-tơ);
  - mô hình xếp chồng (không viết "Fusion" trong văn bản, để không trùng với mục 3.7 Hợp nhất quyết định; tên tệp `Fusion.onnx` thì giữ nguyên).
- **Từ tiếng Anh** chỉ giải thích một lần, ở lần dùng đầu tiên trong cả khóa luận. Từ viết tắt mới thì thêm vào `misc/abbreviation.tex`.
- **Số liệu và trích dẫn:**
  - mọi con số phải có nguồn (tệp `model.json`, kết quả chạy, hoặc tài liệu);
  - không dùng tính từ đánh giá nếu không có số liệu đi kèm;
  - không đưa tài liệu tham khảo nào chưa kiểm chứng được (có DOI hoặc trang gốc).
- **Phân chương:**
  - Chương 2 viết lý thuyết chung;
  - Chương 3 mô tả cơ chế của hệ thống;
  - con số đo đạc (độ trễ, recall, FPR…) đặt ở Chương 4.

---

## A. Phân công

Phần **nạp mô hình và ai-engine do Giang viết**, gồm:
- Chương 2: tiểu mục lý thuyết về ONNX và ONNX Runtime (thay TODO "Triển khai mô hình trên điểm cuối"; bỏ "lượng tử hóa INT8" khỏi tiêu đề);
- Chương 3: tiểu mục 3.6.6 "Suy diễn trên tác tử" (hợp đồng fd1, nạp và kiểm tra mô hình, tùy chọn ONNX Runtime, hai chế độ chấm điểm, hiệu chỉnh điểm, đối chiếu bằng `parity.tsv`);
- sửa đoạn "Khả năng tính trên tác tử" ở 3.6.3 (đoạn cũ ghi ai-engine còn dùng mô hình 14 đặc trưng, đã sai so với mã).

**Đức không cần viết các phần trên**, nhưng cần cung cấp thông tin đầu vào ở mục B (Q2, Q3, Q4). Các chỗ phụ thuộc vào câu trả lời sẽ được để `% TODO` trong LaTeX cho tới khi có thông tin.

### Việc Đức viết: Chương 4, số liệu về triển khai mô hình

Thêm vào mục 4.3.1 hoặc một mục mới về hiệu năng:
- bảng các mô hình ONNX: kích thước tệp, opset, sai số đối chiếu, số vectơ cho quyết định khác, p50/p95 độ trễ (lấy từ các tệp `kltn-model/*.json`);
- **ghi rõ điều kiện đo** (xem Q4).

## B. Câu hỏi phải trả lời trước khi viết

| # | Câu hỏi | Vì sao cần |
|---|---|---|
| Q1 (cả nhóm) — **ĐÃ TRẢ LỜI 30/12** (Chương 4: LightGBM tĩnh `core9`, chốt trước kiểm thử) | Mô hình nào là **mô hình chính chạy trên tác tử**: LightGBM `core9` (chấm theo sự kiện) hay mô hình xếp chồng `full13` (chấm theo cửa sổ, đặc trưng luồng xấp xỉ)? | Quyết định cách viết 3.6.6, câu kết của 3.6.3 và Chương 4. Hướng đề xuất: LightGBM `core9` là mô hình chính; mô hình xếp chồng là thí nghiệm, nêu rõ hạn chế do đặc trưng xấp xỉ. |
| Q2 | **Quy tắc điểm cha -- con** đúng là gì? Mục 3.6.3 (theo bản của Đức) ghi: 0 khi thiếu tên hoặc cha thuộc nhóm khởi tạo thông dụng, 0,95 với "ba cặp đã chỉ định", 0,5 với các trường hợp còn lại. `spec.json` trên tác tử ghi quy tắc **phỏng đoán** (`verified: false`): 0,5 cho khoảng 12 tiến trình cha × 11 tiến trình con, còn lại là 0. | Hai bên mâu thuẫn. Cần featurizer gốc để (a) ghi đúng vào 3.6.3, gồm liệt kê ba cặp, và (b) cập nhật `spec.json` trong `edr-agent-master/models/*` rồi đặt `verified: true`. |
| Q3 | Trường producer trong tệp ONNX cho biết LightGBM được chuyển bằng **OnnxMLTools 1.17.0** và Isolation Forest bằng **skl2onnx 1.21.0**. `Autoencoder.onnx` và `Fusion.onnx` **không ghi producer**. Hai đồ thị này được dựng bằng công cụ gì (`onnx.helper` dựng tay, `torch.onnx`, hay ghép từ hai tệp LightGBM)? | Giang cần để viết đoạn chuyển đổi mô hình trong tiểu mục ONNX ở Chương 2 và trích dẫn công cụ. |
| Q4 — **ĐÃ TRẢ LỜI 30/12** (Mục 4.1.2: CPU Kaggle, Python `perf_counter_ns`, 50 lượt khởi động, 500 lượt đo, 1 luồng) | `p50_us` và `p95_us` trong `kltn-model/*.json` được đo **ở đâu**: máy nào (CPU), gọi qua Python hay C++, kích thước lô bao nhiêu, số lần lặp? | Đưa số đo vào Chương 4 phải kèm điều kiện đo. Nếu đo bằng Python thì cần đo lại trong C++ trên tác tử. |
| Q5 | Vì sao loại `tester.exe` và hai ngày 09–10/05 khi lấy mẫu nền? | Đang là TODO ở mục 4.1.1.1. |

---

## C. Các TODO còn lại trong mã nguồn LaTeX

| Tệp | TODO | Việc cần làm |
|---|---|---|
| `chapter3.tex` mục 3.6.3 | `TODO(cộng sự): liệt kê ba cặp cha -- con nhận điểm 0,95` | trả lời Q2 |
| `chapter3.tex` mục 3.6.3 | `TODO(nhóm): ai-engine hiện nhúng…` | Giang xóa và viết lại (mục A) |
| `chapter4.tex` mục 4.1.1.1 | `TODO(cộng sự): giải thích tester.exe…` | trả lời Q5 |
| `chapter4.tex` mục 4.3.1 | `TODO(cộng sự): bảng kết quả các mô hình` | bảng recall tại FPR 0,4%, AP, F1 cấp tiến trình, FPR trên các tiến trình Firefox lành tính, kết quả phép thử loại nhánh phả hệ |
| `chapter2.tex` | `TODO: \subsubsection{Triển khai mô hình…}` | Giang viết (mục A); Đức trả lời Q3 |

## D. Trích dẫn cần xác nhận

- `dat2025provshot`: xác nhận DOI `10.1007/978-981-96-4285-4_35` và số tập CCIS 2351. Xác nhận câu "đánh giá trên StreamSpot, Unicorn và DARPA E3" khớp với bài báo.
- `kudu2019ta5` và `cuong2026edr` **đã bị bỏ**. Chỗ trước đây trích dẫn báo cáo TA5.1 nay trích dẫn `darpa_e5` (kho phát hành DARPA có kèm báo cáo ground truth của E5). Nếu tìm được nguồn công khai, kiểm chứng được của báo cáo TA5.1 (có tác giả và đường dẫn) thì có thể thêm lại.
