# Rà soát văn phong và tính khoa học: Chương 1, Chương 2, Lời cảm ơn

> Rà ngày 23/12/2026 trên `chapters/chapter1.tex` (91 dòng), `chapters/chapter2.tex` (324 dòng) và `misc/acknowledgements.tex`.
> Các chương 3–5, Tóm tắt và Phụ lục chưa có nội dung nên chưa rà.
> Số dòng ghi theo file `.tex`. Các mục dưới đây là gợi ý để cân nhắc, không phải danh sách từ cấm. Từ nào đúng nghĩa và cần thiết thì giữ.

## Nhận xét chung

- **Chương 2 viết tốt hơn Chương 1 khá nhiều.** Nội dung kỹ thuật cụ thể, có mã sự kiện và tên API, có dẫn nguồn, có bảng tổng hợp. Lỗi chủ yếu là vài câu tuyệt đối hóa, các câu chốt đoạn lặp một khuôn, và dùng quá nhiều dấu `--`.
- **Chương 1 là phần mang "giọng AI" rõ nhất.** Nhiều tính từ đánh giá nhưng không có số đo hay nguồn ("tối ưu", "mạnh mẽ", "toàn diện", "lập tức"). Cùng một câu định vị đề tài bị lặp 3 lần. Một số khẳng định không có trích dẫn, có chỗ còn sai.
- **Vấn đề nghiêm trọng nhất là khoa học, không phải từ ngữ.** Có các khẳng định không có nguồn, có trích dẫn mô tả sai công trình được dẫn, và có cam kết vượt quá kết quả mà mã nguồn đạt được (xem Nhóm 1 và Nhóm 2).

---

## Nhóm 1 — Khẳng định thiếu nguồn hoặc sai so với nguồn (ưu tiên cao nhất)

| # | Vị trí | Trích | Vấn đề | Đề xuất |
|---|---|---|---|---|
| 1.1 | Ch1 d.6 | "hơn 75\% thị phần máy trạm trên toàn cầu" | Không có nguồn; con số thay đổi theo thời điểm | Dẫn StatCounter kèm tháng/năm, hoặc bỏ con số |
| 1.2 | Ch1 d.6 | "mục tiêu trọng điểm của phần lớn các chiến dịch tấn công mạng nâng cao" | Không có nguồn | Dẫn báo cáo ngành (ví dụ Mandiant M-Trends, CrowdStrike Threat Report) hoặc viết nhẹ hơn |
| 1.3 | Ch1 d.8 | "Nhiều nghiên cứu đã chứng minh … mà không cần định nghĩa trước mẫu tấn công, tiêu biểu là UNICORN và ATLAS" | **Mô tả sai ATLAS.** ATLAS dùng mô hình chuỗi học từ dữ liệu tấn công đã gán nhãn và chủ yếu phục vụ điều tra sau sự cố. Chỉ UNICORN là phát hiện bất thường không cần mẫu. "Đã chứng minh" là quá mạnh | Tách riêng: UNICORN (phát hiện bất thường, không cần mẫu tấn công) và ATLAS (điều tra, học chuỗi có giám sát). Thay "đã chứng minh" bằng "cho thấy" |
| 1.4 | Ch1 d.8 | ETW "cung cấp khả năng thu thập dữ liệu giám sát toàn diện với hiệu năng cao" | Ch2 d.270–276 lại viết rằng ETW **không** quan sát được thread hijacking nếu thiếu PPL. Hai chỗ mâu thuẫn nhau | "…thu thập sự kiện mức nhân với chi phí thấp" và bỏ "toàn diện" |
| 1.5 | Ch1 d.8–13 | "phần lớn các giải pháp EDR thương mại hiện nay vẫn vận hành theo mô hình tập trung" và "hoàn toàn mất khả năng phân tích và phản ứng" khi mất mạng | Không có nguồn, và dễ bị hội đồng phản bác: nhiều EDR thương mại đã có phát hiện trên tác tử (học máy cục bộ, luật cục bộ). Đây là **tiền đề của cả đề tài** | Viết lại thành: các tác tử thương mại có phát hiện cục bộ, nhưng phần tương quan sâu (đồ thị, mô hình lớn) thường nằm ở đám mây. Dẫn tài liệu của hãng hoặc khảo sát. Đổi "hoàn toàn mất" thành "suy giảm" |
| 1.6 | Ch1 d.12 | "hàng chục nghìn sự kiện mỗi giây" | Không có nguồn. Nhóm có thể tự đo được con số này | Dùng số đo từ collector (events/s trên VM) và dẫn tới Chương 4 |
| 1.7 | Ch1 d.20–22, Hình 1.1 | Nguồn hình là `vietnetco.vn` | Trang giới thiệu sản phẩm của nhà cung cấp, nguồn yếu cho khóa luận | Tự vẽ sơ đồ (TikZ), hoặc lấy hình từ tài liệu học thuật/Gartner |
| 1.8 | Ch2 d.15 | Chuvakin "đưa ra" thuật ngữ EDR năm 2013 | Bài blog gốc (đúng như tiêu đề trong `references.bib`) đặt tên **ETDR** – Endpoint Threat Detection & Response. Sau này mới rút gọn thành EDR | "…đặt tên ETDR năm 2013, sau này được rút gọn thành EDR" |
| 1.9 | Ch2 d.42 | "LOLBAS đã thống kê hơn 200 tệp" | Con số thay đổi theo thời gian, và danh sách gồm cả script/thư viện chứ không chỉ binary | Ghi "tính đến tháng … năm 2026, … mục (gồm binary, script, thư viện)" |
| 1.10 | Ch2 d.57 | ETW "có chi phí rất thấp" | Định tính, không có nguồn | Dẫn tài liệu Microsoft hoặc đưa số overhead tự đo |

## Nhóm 2 — Cam kết lệch với mã nguồn và kết quả thực tế

| # | Vị trí | Trích | Thực tế (từ mã / `eval/results.md`) | Đề xuất |
|---|---|---|---|---|
| 2.1 | Ch1 d.32 | "phát hiện và ngăn chặn **lập tức**… độ trễ phản ứng thấp, **tối ưu** mức tiêu thụ tài nguyên" | Chưa đo MTTD trên đường ETW thật. Chưa có phép tối ưu nào được chứng minh | Đổi thành mục tiêu đo được: "MTTD < 100 ms, CPU < 3 %, RAM < 150 MB" và để Chương 4 báo cáo đạt hay không |
| 2.2 | Ch1 d.40 | Rule engine "giảm thiểu **đáng kể** lượng sự kiện sạch… phát hiện… **một cách nhanh chóng**" | Đã có số thật: Clean 23 % (benign) đến 66 % (art), p50 ≈ 4 µs | Thay bằng số liệu hoặc mục tiêu định lượng |
| 2.3 | Ch1 d.42 | "phần mềm EDR Agent **hoàn chỉnh, sẵn sàng vận hành**" | Chưa chạy live trên VM; report server chưa làm | "…đóng gói thành Windows Service có thể cài đặt" |
| 2.4 | Ch1 d.66 | Phạm vi chỉ liệt kê 4 nhóm sự kiện | Mã còn thu `DnsQuery` | Bổ sung, hoặc ghi rõ là ngoài phạm vi đánh giá |
| 2.5 | Ch2 d.227 | Dấu vết DLL injection "quan sát được qua `Kernel-Process` với sự kiện tạo luồng (mã 3) và nạp ảnh (mã 5)" | Collector **không thu** hai loại sự kiện này (`EventKind` không có ThreadCreate/ImageLoad). Kịch bản ART cũng không có T1055 | Viết rõ: đây là dấu vết lý thuyết; tác tử hiện tại chưa thu. Đưa vào phần Hạn chế (L7 trong kế hoạch) |
| 2.6 | Ch2 d.271, 314 | "Đây chính là loại bất thường mà đồ thị phả hệ và các đặc trưng ngữ cảnh ở Chương 3 hướng tới"; "mô hình học máy kết hợp với đồ thị phả hệ đảm nhận các dấu hiệu gián tiếp" | Mô hình hiện tại bị lệch miền (S_ml ≈ 0,5). Mẫu đồ thị chỉ có 4 luật tĩnh | Giữ ý định thiết kế nhưng đổi động từ: "được thiết kế để…" thay vì khẳng định là đã đảm nhận |

## Nhóm 3 — Từ ngữ sáo rỗng, tuyệt đối hóa, "giọng AI"

Số lần xuất hiện (Ch1 / Ch2): **tự hành** 6/0; **tối ưu** 4/1; **hiệu năng cao** 3/2; **cốt lõi** 3/2; **nền tảng** 5/6; **hoàn toàn** 2/1; **gần như** 1/3; **mọi** 0/4; **phổ biến nhất** 0/2.

| # | Vị trí | Trích | Vì sao không ổn | Gợi ý |
|---|---|---|---|---|
| 3.1 | Ch1 d.6 | "dịch chuyển **mạnh mẽ**" | Tính từ cảm xúc, không có số liệu | "đang chuyển sang…" kèm nguồn |
| 3.2 | Ch1 d.6 | "**gần như bị vô hiệu hóa** trước các cuộc tấn công zero-day" | Tuyệt đối hóa | "kém hiệu quả trước…" kèm nguồn |
| 3.3 | Ch1 d.24 | "xu hướng nghiên cứu an toàn thông tin **hiện đại** tập trung vào…" | Khẳng định về cả một lĩnh vực mà không dẫn nguồn | Dẫn 2–3 công trình (ví dụ Kairos, Flash, các nghiên cứu edge ML) hoặc bỏ |
| 3.4 | Ch1 d.24, 26, 32 | Cùng một câu "tác tử tự hành… thời gian thực… độ trễ thấp… tài nguyên… cô lập mạng" lặp lại **3 lần** liên tiếp (cuối 1.1, kết 1.1, mục tiêu tổng quát) | Văn đệm, đúng khuôn mẫu AI | Giữ một lần ở Mục tiêu tổng quát; ở 1.1 chỉ nêu khoảng trống |
| 3.5 | Ch1 nhiều chỗ | "tác tử tự hành", "trí tuệ nhân tạo biên" | Lặp nhiều lần mà không định nghĩa. "Tự hành" (autonomous) dễ bị hỏi lại | Định nghĩa một lần ("tác tử ra quyết định cục bộ, không cần máy chủ"), sau đó dùng nhất quán |
| 3.6 | Ch1 d.64 | "tập trung **chuyên sâu**" | Thừa chữ | "giới hạn ở…" |
| 3.7 | Ch2 d.13 | "**mọi** hành vi độc hại, **dù tinh vi đến đâu**, cuối cùng **đều phải** để lại dấu vết…" | Sai trong trường hợp tổng quát (bootkit, firmware, mã chỉ nằm trong bộ nhớ không gây tác động ra ngoài) và mâu thuẫn với d.276 | "phần lớn chuỗi tấn công cần tác động lên tiến trình, tệp, Registry hoặc mạng…" |
| 3.8 | Ch2 d.39 | "các giải pháp quét tệp **gần như bất lực**" | Tuyệt đối hóa | "không có đối tượng để so khớp chữ ký" (đúng bản chất, không cần cường điệu) |
| 3.9 | Ch2 d.51 | LOLBins "**không thể** chặn hay đưa vào danh sách đen" | Sai: WDAC/AppLocker và danh sách chặn khuyến nghị của Microsoft chặn được một phần | "khó chặn hàng loạt mà không ảnh hưởng vận hành" |
| 3.10 | Ch2 d.77 | "giá trị phát hiện **cao nhất**… mà chuỗi tấn công **nào cũng phải** thực hiện" | Khẳng định so sánh nhất, không có cơ sở | "…gắn trực tiếp với các bước phổ biến của chuỗi tấn công [dẫn ATT&CK data sources]" |
| 3.11 | Ch2 d.166 | ATT&CK là "**ngôn ngữ chung**" | Hình ảnh sáo | "bộ thuật ngữ và mã định danh dùng chung" |
| 3.12 | Ch2 d.198 | "**đã được cộng đồng kiểm chứng**" | Không đo được; luật Sigma có trạng thái `experimental`/`test`/`stable` | Nêu đúng: "được cộng đồng duy trì; mỗi luật có trường `status`" |
| 3.13 | Ch2 d.271 | "**Mọi** phương pháp… **đều bị qua mặt**"; "dấu hiệu **rất mạnh**" | Tuyệt đối hóa, định tính | "Các phương pháp chỉ dựa vào định danh tệp không phát hiện được…"; "dấu hiệu bất thường rõ" |
| 3.14 | Ch2 d.274 | "người dùng **không nhận ra điều gì**" | Văn nói | "không có biểu hiện bất thường ở giao diện" |
| 3.15 | Ch2 d.276 | "lời gọi **bị giám sát nhiều nhất**"; "minh chứng **rõ nhất**" | So sánh nhất không có nguồn | "một lời gọi thường được giám sát"; bỏ "rõ nhất" |
| 3.16 | Ch2 d.279, 286 | "phổ biến nhất" (2 lần) | Cần nguồn thống kê | Dẫn báo cáo (ví dụ Red Canary Threat Detection Report) hoặc dùng "phổ biến" |

## Nhóm 4 — Cấu trúc câu/đoạn theo khuôn mẫu

1. **Câu chốt đoạn cùng một khuôn.** "Đây là lý do…" (d.34), "Đây chính là…" (d.271), "Đây là minh chứng rõ nhất…" (d.276), "Ví dụ này cho thấy giá trị…" (d.146), "Có thể thấy…" (d.314), "Nhờ đó…" (d.166). Mỗi mục kỹ thuật đều kết bằng một câu "giá trị của X" quay về đề tài. Nên giữ 1–2 câu nối thật sự cần, còn lại bỏ hoặc gộp xuống mục 2.3 Nhận xét.
2. **Dấu `--` dùng 47 lần ở Ch2.** Dùng trong cặp như "cha -- con", "đọc -- ghi -- thực thi" thì không sao. Dùng làm chèn ngang câu thì nên đổi sang dấu phẩy, ngoặc đơn hoặc tách câu, ví dụ d.24, 42, 131, 146, 158 ("``sống nhờ tài nguyên sẵn có'' -- chiến thuật…", "-- dù xảy ra trước hay sau, …").
3. **Danh sách gạch đầu dòng dày đặc.** Ch1 có 4 khối gạch đầu dòng trong 5 mục, Ch2 có 10 khối. Danh sách liệt kê ngang hàng (4 năng lực EDR, các khóa Run) thì giữ. Những khối mà mỗi ý là một câu lập luận (ví dụ 3 hạn chế ở Ch1 d.10–14, Phương pháp nghiên cứu d.73–79) nên viết thành đoạn văn để lộ quan hệ nhân quả giữa các ý.
4. **Câu dẫn mục kiểu "Mục này trình bày…"** (Ch2 d.8, 203). Trong khóa luận thì chấp nhận được, nhưng nên rút còn một câu ngắn hoặc bỏ, vì nó liệt kê lại đúng các tiêu đề con ngay bên dưới.
5. **Ch1 Mục 1.1 có 2 khối "từ thực trạng đó… / xuất phát từ những phân tích trên…"** nói lại cùng một ý. Gộp lại thành một đoạn nêu khoảng trống.

## Nhóm 5 — Thuật ngữ không nhất quán

| Khái niệm | Các cách gọi đang dùng | Đề xuất chọn một |
|---|---|---|
| provenance graph | "đồ thị nhân quả nguồn gốc" (Ch1 d.8), "đồ thị phả hệ tiến trình", "đồ thị phả hệ", "đồ thị quan hệ nhân quả" (Ch1 d.38) | **đồ thị phả hệ** (provenance graph), định nghĩa ở 2.1.1 |
| endpoint | "điểm cuối", "thiết bị đầu cuối", "máy trạm" | **điểm cuối**. "Máy trạm" chỉ dùng khi nói riêng máy người dùng |
| agent | "tác tử", "tác nhân" (tên đề tài), "EDR Agent" | Chọn một ("tác tử") và sửa cả tên đề tài nếu được phép, hoặc ghi chú tương đương |
| telemetry | "dữ liệu giám sát", "telemetry", "luồng dữ liệu giám sát thô" | "dữ liệu giám sát (telemetry)" ở lần đầu, sau đó dùng một từ |
| rule engine | "động cơ tương quan hành vi dựa trên luật", "động cơ luật", "bộ luật" | **động cơ luật (rule engine)** |

## Nhóm 6 — Lời cảm ơn và phần phụ

- Lời cảm ơn dùng các cụm quen thuộc ("lòng biết ơn sâu sắc", "chân thành và sâu sắc nhất", "nguồn động viên lớn lao", "không chỉ… mà còn…"). Với phần này văn mẫu là bình thường, **không bắt buộc sửa**. Chỉ cần điền `<tháng / năm>` và tránh lặp "sâu sắc" hai lần.
- `misc/abbreviation.tex` vẫn là bảng mẫu (UIT, KLTN, CBHD, CBPB). Chưa có EDR, ETW, APT, PEB, PPL, LOLBins, TDH và các từ viết tắt khác đang dùng.
- Từ viết tắt chưa định nghĩa ở lần dùng đầu: **PID** (Ch1 không có; Ch2 d.124 có), **PPL** (d.276 có), **TDH** (d.63 có), **GUID** (d.60 không có), **HTA** (d.47 không có), **PE** (d.218 không có), **C2** (Bảng 2.1). Nên dùng gói `acronym` (`\ac{}`) cho nhất quán, vì template đã sẵn.

---

## Kế hoạch chỉnh sửa

| Bước | Nội dung | Phạm vi | Ưu tiên |
|---|---|---|---|
| 1 | Sửa các khẳng định sai/thiếu nguồn (Nhóm 1): tìm và thêm nguồn cho 1.1, 1.2, 1.5, 1.6; sửa mô tả ATLAS (1.3) và Chuvakin (1.8); thay Hình 1.1 | Ch1 §1.1, Ch2 §2.1.1, `references.bib` | Cao — hội đồng dễ hỏi |
| 2 | Viết lại Mục tiêu (1.2) và Phạm vi (1.3) cho khớp mã nguồn (Nhóm 2), dùng mục tiêu định lượng | Ch1 §1.2–1.3 | Cao — liên quan trực tiếp tới cách viết Chương 4 |
| 3 | Viết lại §1.1 thành 4 đoạn: bối cảnh có số liệu → hạn chế của mô hình tập trung (có nguồn) → khoảng trống → câu định vị đề tài (một lần). Bỏ đoạn lặp | Ch1 §1.1 | Cao |
| 4 | Sửa phần dấu vết T1055 cho khớp thực tế thu thập (2.5) | Ch2 §2.1.2 | Trung bình (phụ thuộc quyết định Q3 trong kế hoạch viết tiếp) |
| 5 | Sửa 16 cụm tuyệt đối hóa/sáo rỗng ở Nhóm 3 | Ch1, Ch2 | Trung bình |
| 6 | Bỏ hoặc gộp các câu chốt đoạn lặp khuôn; đổi `--` chèn ngang câu; chuyển 2–3 khối gạch đầu dòng thành đoạn văn (Nhóm 4) | Ch1, Ch2 | Trung bình |
| 7 | Thống nhất thuật ngữ (Nhóm 5); cập nhật `abbreviation.tex` và chuyển sang `\ac{}` | Toàn bài | Thấp, nhưng nên làm trước khi viết Ch3–5 để các chương mới dùng đúng ngay |
| 8 | Áp các quy tắc trên khi viết Ch3–5: không tính từ đánh giá nếu không có số đo; mọi con số đều có nguồn hoặc tham chiếu bảng ở Chương 4 | Ch3–5 | Áp dụng liên tục |

Ước lượng: bước 1–3 khoảng một buổi (phần lớn thời gian là tìm nguồn), bước 4–7 khoảng một buổi.
