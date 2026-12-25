# Kế hoạch gộp bản của chúng ta vào bản của cộng sự

- Bản của chúng ta (gọi tắt là **A**): `D:\tem\KLTN-LATEX-main`
- Bản cộng sự (gọi tắt là **B**): `D:\tem\KLTN-LATEX-main-minnduc commit`, không có lịch sử git.
- Ngày khảo sát: 25/12/2026. Bản B chưa bị sửa gì.

## 1. Hiện trạng: hai bản tách từ cùng một gốc

B được phát triển từ bản gốc *trước* đợt rà soát văn phong của chúng ta. Một số đoạn trong B còn giữ đúng câu chữ cũ mà A đã sửa, ví dụ "hơn 75% thị phần", "hàng chục nghìn sự kiện mỗi giây", "chứng minh tính hiệu quả", hay ngày ở lời cảm ơn còn là `<tháng / năm>`. Vì vậy cách gộp an toàn là **lấy A làm nền rồi chép phần mới của B vào**, không làm ngược lại.

| Tệp | A | B | Gộp thế nào |
|---|---|---|---|
| `chapters/chapter1.tex` | đã rà soát, dùng hình TikZ | bản gốc cũ, dùng ảnh `edr_centralized_model.png` lấy nguồn vietnetco | **giữ A** |
| `chapters/chapter2.tex` mục 2.1 đến hết 2.1.2 (dòng 1–316) | đã rà soát | bản gốc cũ (78 dòng khác) | **giữ A** |
| `chapter2.tex` mục ML (`subsubsec:ml-process`) | chỉ có TODO | **mới, cộng sự viết** | chép từ B, sửa theo §3 |
| `chapter2.tex` mục 2.2 và 2.3 | 4 tiểu mục, bảng `tab:related-work` | **mới, nội dung khác**: PROVSHOT, MAGIC, Arp, Saito, phần nhận xét về ML | trộn vào cấu trúc của A (xem §4) |
| `chapters/chapter3.tex` | 3.1–3.4 xong, 3.5–3.10 còn TODO | **mới**: toàn bộ chương chỉ nói về học máy trên FiveDirections-1 | đưa vào `sec:dongcoai` và Chương 4 (xem §4) |
| `chapter4.tex`, `chapter5.tex`, `cover.tex`, `uit-thesis.sty` | giống nhau | giống nhau | không đổi |
| `main.tex` | đã bỏ `arydshln` | còn `arydshln` | **giữ A**: `arydshln` xung đột với `tabularx` trên TeX Live 2025, mà bảng `tab:fd1-dac-trung` của B dùng `tabularx` |
| `misc/abbreviation.tex` | macro `\blacro` 3 tham số, 18 mục | macro mẫu 2 tham số, 4 mục mẫu (UIT, KLTN, CBHD, CBPB) | **giữ A**, thêm AE, IF, AP, CDM nếu giữ các từ này |
| `misc/acknowledgements.tex` | đã bỏ "sâu sắc nhất", ngày là "tháng 1/2027" | bản cũ | **giữ A** |
| `references.bib` | 17 mục chỉ A có | 11 mục chỉ B có | lấy hợp của hai bên (xem §5) |
| `misc/fd1/04_quy_trinh.png`, `misc/fd1_do_loi_lightgbm.png` | không có | có | chép sang |
| `build.ps1`, các tệp `KE-HOACH-*.md`, `RA-SOAT-*.md` | có | không có | hỏi cộng sự có muốn đưa lên không; `build/` và `main.pdf` thì không đưa |

Nhãn LaTeX hai bên không trùng nhau. Các nhãn của B là `subsubsec:ml-process`, `eq:lightgbm`, `fig:fd1-do-loi`, `eq:fd1-quyet-dinh`, `fig:fd1-quy-trinh`, `tab:fd1-dac-trung`, `eq:fd1-fusion`.

## 2. Ba vấn đề cả nhóm cần thống nhất trước khi gộp

**V1. Mô hình viết trong khóa luận không phải mô hình đang chạy trong tác tử.**
- B mô tả mô hình 13 đặc trưng: 9 đặc trưng tĩnh cộng 4 đặc trưng động, chấm điểm theo cửa sổ 30 giây. Mô hình "Fusion" xếp chồng hai nhánh LightGBM, đầu vào ONNX tên `features`, đầu ra `edr_score` và `edr_label`.
- Tác tử hiện nhúng `fivedirections_threat_detector.onnx`, một mô hình 14 đặc trưng, đầu vào `float_input[N,14]`, đầu ra `probabilities` (`ai-engine-master/include/ai/features/feature_vector.hpp`). Mô hình này có các đặc trưng `process_depth_in_tree`, `is_in_temp_path`, `is_in_system_path` và `event_type_encoded`, không có bốn đặc trưng động.
- Bốn đặc trưng động cần sự kiện tạo luồng và mở đối tượng (`EVENT_OPEN`). Bằng chứng nhãn còn dùng sự kiện nạp `dbgstat.dll`. Collector ETW không thu các loại sự kiện này, và mục 1.3.2 phạm vi đã ghi rõ sự kiện tạo luồng, nạp ảnh nằm ngoài phạm vi thu thập. Như vậy, trên tác tử thật chỉ nhánh tĩnh tính được.
- **Cần quyết định:** Chương 3 mô tả mô hình nào chạy trong tác tử? Hướng đề xuất:
  - nhánh tĩnh (9 đặc trưng) là mô hình nhúng vào tác tử;
  - nhánh động và Fusion là thí nghiệm ngoại tuyến trên DARPA, viết rõ là chưa triển khai được trên tác tử vì thiếu dữ liệu sự kiện;
  - cập nhật `ai-engine` cho khớp với mô hình đã chọn.

**V2. Đơn vị đánh giá khác nhau.**
- Mục 3.1 của A định nghĩa bài toán theo từng sự kiện, $f:(e_t, G_{t-1}) \mapsto (G_t, S_t, \ell_t, a_t)$. Tác tử thật gọi ML đồng bộ trên từng sự kiện.
- B định nghĩa theo cặp (tiến trình, cửa sổ 30 giây), lấy max qua các cửa sổ.
- **Cần quyết định:** giữ 3.1 của A làm bài toán cấp hệ thống, và đưa phần phát biểu của B thành tiểu mục "Bài toán phân loại của động cơ học máy" trong 3.6. Phải nói rõ khác biệt: trên tác tử, đặc trưng tĩnh được tính khi tiến trình được tạo, không chờ cửa sổ đóng.

**V3. Tên "Fusion" trùng với mục Hợp nhất quyết định.**
- Trong B, "Fusion" là hồi quy logistic gộp điểm hai nhánh LightGBM.
- Trong A, `sec:hopnhat` là hợp nhất điểm luật, điểm ML và mẫu đồ thị (`decision_fusion.hpp`).
- Đề xuất đổi tên trong phần của B thành "mô hình xếp chồng hai nhánh" (stacking). Từ "hợp nhất" chỉ dùng cho 3.7.

## 3. Rà soát ngôn ngữ phần cộng sự viết

Nhìn chung phần của B viết câu ngắn, ít từ sáo rỗng, và số liệu có nguồn. Các điểm cần sửa:

### 3.1 Lỗi lặp lại ở nhiều chỗ

| # | Vấn đề | Ví dụ trong B | Sửa |
|---|---|---|---|
| L1 | Chủ ngữ "nhóm" | "Nhóm chia thời gian…", "nhóm thử bốn cấu hình" (hơn 30 lần) | thống nhất với A: dùng câu bị động hoặc "khóa luận"; chỉ dùng "nhóm" ở lời cảm ơn |
| L2 | Thuật ngữ đồ thị | "đồ thị nguồn gốc", "đồ thị truy vết nguồn gốc" | "đồ thị phả hệ" (thuật ngữ đã chốt) |
| L3 | Quan hệ cha con | "cha con", "cặp cha con" | "cha -- con" như A |
| L4 | Báo động giả | "cảnh báo sai" | "báo động giả" (A, Chương 1); FPR = "tỷ lệ dương tính giả" đã có trong danh mục viết tắt |
| L5 | Thuật ngữ tiếng Anh chưa giải thích | Precision, Recall, AP, F1, Avro, Parquet, DuckDB, TA5.1, \texttt{tester.exe} | giải thích ở lần dùng đầu; Precision và Recall đặt ở 2.1, các tên công cụ đặt ở Chương 4 |
| L6 | Kết quả thực nghiệm nằm trong chương lý thuyết | 2.1: "entropy và độ dài dòng lệnh lần lượt chiếm khoảng 54,01\% và 39,81\%" cùng Hình `fig:fd1-do-loi` | chuyển sang Chương 4. "khoảng" đi với hai chữ số thập phân là mâu thuẫn |
| L7 | Ví dụ riêng của tập dữ liệu dùng làm câu mở đầu mục lý thuyết | "Hai tiến trình Firefox có thể có cùng dòng lệnh…" | mở bằng câu khái quát, đưa ví dụ Firefox về sau |

### 3.2 Chương 2 (mục ML, 2.2, 2.3 của B)

- Mục `subsubsec:ml-process` đoạn c) "Điểm theo cửa sổ và cảnh báo theo tiến trình" mô tả thiết kế của khóa luận, không phải lý thuyết, nên chuyển sang 3.6.
- Đoạn b) AE/IF câu "Nhóm dùng nhãn của tập xác thực để chọn cấu hình…" cũng là phương pháp, chuyển sang 3.6.
- Ở 2.2, câu "Từ cách đánh giá này, nhóm đối chiếu nhánh chỉ dùng đặc trưng tĩnh…" gắn công trình MAGIC với thiết kế thí nghiệm. Nên tách: phần MAGIC đưa vào 2.2; phần thiết kế thí nghiệm đưa vào 2.3 hoặc Chương 4.
- Arp và cộng sự, Saito và Rehmsmeier là tài liệu về phương pháp đánh giá, không phải công trình phát hiện. Đề xuất đưa vào cuối 2.1 (một đoạn "Đánh giá khi lớp dương hiếm") hoặc Chương 4 mục độ đo.
- Mục 2.3 của B chỉ bàn lựa chọn mô hình ML, hai đoạn mô tả phép kiểm tra. Nội dung đúng nhưng là phương pháp đánh giá; đưa sang Chương 4 mục 4.1 hoặc 4.3. Ở 2.3 của A chỉ thêm một câu định vị: "dùng LightGBM trên đặc trưng dạng bảng thay cho học biểu diễn đồ thị".

### 3.3 Chương 3 của B

| Vị trí | Vấn đề | Sửa |
|---|---|---|
| Tiêu đề "Mô hình/Kiến trúc tổng quan", "Chi tiết phương pháp", "Độ phức tạp và phân tích" | tiêu đề mẫu của template | thay bằng tiêu đề nội dung khi đưa vào 3.6 |
| 3.1 "nhận diện những tiến trình có dấu hiệu liên quan đến cơ chế duy trì hiện diện qua Firefox" | phát biểu bài toán bằng một kịch bản cụ thể | phát biểu chung (phân loại cặp tiến trình–cửa sổ); FiveDirections-1 là dữ liệu thực nghiệm, đặt ở Chương 4 |
| "Tổ chức nhật ký và ghép sự kiện" (Avro, Parquet, DuckDB, "tiếp tục từ những tệp đã hoàn tất") | chi tiết xử lý dữ liệu DARPA, không phải phương pháp của tác tử | chuyển sang Chương 4 mục dữ liệu |
| "Xây dựng nhãn tham chiếu" (mốc 16/05/2019, "giờ New York", loại ngày 09–10/05) | thủ tục gán nhãn cho một tập dữ liệu | Chương 4; viết "giờ miền Đông Hoa Kỳ (UTC−4)" |
| "Điểm cha con … bằng 0,95 đối với ba cặp đã chỉ định" | không nói ba cặp nào | liệt kê ba cặp, hoặc dẫn tới bảng |
| "chia mỗi thuộc tính cho phân vị 99,5\% … (mẫu số ít nhất bằng 1)" | câu khó hiểu | "nếu phân vị nhỏ hơn 1 thì chia cho 1" |
| Công thức `eq:fd1-fusion` với hệ số 6 chữ số thập phân, câu "đã được làm tròn" | độ chính xác thừa | 3 chữ số; hệ số đầy đủ để ở phụ lục |
| "Trong tập dữ liệu này, bộ đếm mở đối tượng gắn trực tiếp với tiến trình luôn bằng 0" | quan sát dữ liệu | Chương 4 |
| "Cấu hình đứng đầu sử dụng bốn thuộc tính động" | kết quả lựa chọn mô hình | Chương 4, hoặc giữ ở 3.6 nhưng dẫn tới bảng kết quả |
| "Độ phức tạp và phân tích" | trùng chủ đề với `sec:chiphi` của A | gộp vào 3.10 |
| `\cite{kudu2019ta5}` | chưa kiểm chứng được (§5) | cộng sự xác nhận nguồn |

## 4. Bố cục sau khi gộp

**Chương 2**
- 2.1.1–2.1.2: giữ A.
- 2.1.x "Học máy trong phân loại hành vi tiến trình": lấy từ B, giữ đoạn a) LightGBM và đoạn b) AE/IF (bỏ các câu về phương pháp), thêm đoạn "Đánh giá khi lớp dương hiếm" (Saito, Arp).
- TODO ONNX: giữ nguyên.
- 2.2.1 Trong nước: giữ A, thêm một đoạn về PROVSHOT (`dat2025provshot`).
- 2.2.2 Ngoài nước: giữ bốn tiểu mục của A; thêm MAGIC (`jia2024magic`) vào `subsubsec:rw-anomaly`, không nhắc lại UNICORN vì A đã có.
- 2.3: giữ A; thêm một dòng PROVSHOT và MAGIC vào bảng `tab:related-work`, và một câu định vị lựa chọn LightGBM.

**Chương 3** (khung A giữ nguyên)
- 3.1–3.4: A.
- 3.5 Động cơ luật: viết sau khi có bản sửa rule-engine.
- 3.6 Động cơ học máy (`sec:dongcoai`), từ chương 3 của B:
  - 3.6.1 Bài toán phân loại và đơn vị chấm điểm (`eq:fd1-quyet-dinh`), nói rõ khác biệt với cách tác tử chấm theo sự kiện (V2);
  - 3.6.2 Quy trình huấn luyện và triển khai (`fig:fd1-quy-trinh`);
  - 3.6.3 Đặc trưng (`tab:fd1-dac-trung`, công thức entropy, tuổi tiến trình); ghi rõ đặc trưng nào tính được trên tác tử (V1);
  - 3.6.4 Huấn luyện mô hình: LightGBM tĩnh, AE/IF, LightGBM động, mô hình xếp chồng (`eq:fd1-fusion`, đổi tên theo V3);
  - 3.6.5 Hiệu chỉnh ngưỡng và xuất ONNX;
  - 3.6.6 Suy diễn trên tác tử: ONNX Runtime, hợp đồng đầu vào và đầu ra thực tế (viết theo kết quả quyết định V1).
- 3.7–3.9: A (viết sau).
- 3.10 Chi phí: gộp đoạn độ phức tạp của B (O(L) duyệt dòng lệnh, T·h nút cây).

**Chương 4** (nhận từ B)
- 4.1 Dữ liệu: FiveDirections-1 (`darpa_e5`, `kudu2019ta5`), ghép sự kiện (Avro, Parquet, DuckDB), gán nhãn, mẫu nền, phân hoạch theo UUID, kiểm tra loại bỏ theo nhánh phả hệ.
- Kết quả: tỷ trọng độ lợi (`fig:fd1-do-loi`), lựa chọn cấu hình.

## 5. Tài liệu tham khảo

Gộp: lấy hợp của hai tệp. 17 mục chỉ A có, 11 mục chỉ B có, các mục chung giống hệt nhau.

| Mục của B | Kiểm chứng | Ghi chú |
|---|---|---|
| `arp2022dos`, `jia2024magic` (USENIX Security 2022, 2024) | đúng tác giả, hội nghị | |
| `ke2017lightgbm` (NeurIPS 30), `liu2008isolationforest` (ICDM 2008, tr. 413–422), `saito2015precisionrecall` (PLOS ONE 10(3)), `wolpert1992stacked` (Neural Networks 5(2):241–259), `sakurada2014autoencoder` (MLSDA 2014) | đúng theo thông tin thư mục quen thuộc | nên thêm DOI cho Liu, Wolpert, Sakurada |
| `dat2025provshot` | tìm thấy bài PROVSHOT tại SOICT 2024 (trang InSecLab UIT); **chưa mở được trang DOI Springer** | nhờ cộng sự xác nhận DOI và số tập 2351 |
| `kudu2019ta5` | **không tìm thấy công khai**; chỉ xác nhận được TA5.1 là nhóm Adversarial Challenge Team của DARPA TC | cộng sự xác nhận tài liệu có trong bộ phát hành E5 và ghi đường dẫn tới tệp |
| `darpa_e5` | kho GitHub của DARPA | **chưa được trích dẫn**; trích dẫn ở Chương 4 mục dữ liệu |
| `cuong2026edr` | báo cáo nội bộ, không kiểm chứng được | **chưa được trích dẫn**; bỏ, hoặc hỏi cộng sự định dùng ở đâu |

## 6. Các bước thực hiện

1. Thống nhất V1–V3 với cộng sự.
2. Tạo nhánh hoặc thư mục gộp: sao chép A. Chép từ B hai ảnh, các mục bib mới, mục ML của Chương 2, chương 3 và các đoạn 2.2/2.3.
3. Sửa ngôn ngữ phần của B theo §3. Nên làm trên tệp gộp để cộng sự xem được bằng diff.
4. Sắp xếp lại theo §4: đoạn nào chuyển sang Chương 4 thì để dưới một tiêu đề tạm, chờ viết Chương 4.
5. Biên dịch bằng `build.ps1 -Mode wsl`, kiểm tra không lỗi, không overfull, không có tham chiếu hoặc trích dẫn chưa định nghĩa. Xem lại các trang có hình của B.
6. Cộng sự đọc lại phần của mình sau khi sửa, rồi mới đẩy lên.
