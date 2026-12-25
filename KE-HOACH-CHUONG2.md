# Kế hoạch viết tiếp Chương 2 (phần không thuộc AI)

> Lập ngày 24/12/2026, dựa trên `chapters/chapter2.tex` hiện tại (324 dòng).
> Không gồm hai mục AI còn TODO (LightGBM; ONNX/INT8/ONNX Runtime), sẽ lên kế hoạch riêng.
> Áp dụng các quy tắc trong `RA-SOAT-VAN-PHONG.md`: không dùng tính từ đánh giá nếu không có số liệu, mọi con số phải có nguồn, hạn chế dấu `--` chèn ngang câu.

## 1. Hiện trạng

| Mục | Trạng thái |
|---|---|
| 2.1.1 Khái niệm liên quan (EDR, mối đe dọa, ETW, đồ thị phả hệ, ATT&CK, Sigma) | ✅ Xong |
| 2.1.2 Kỹ thuật nền tảng: kỹ thuật tấn công (T1055.x, T1547.001) | ✅ Xong |
| 2.1.2 Kỹ thuật nền tảng: LightGBM, ONNX | ⏸ Phần AI, ngoài kế hoạch này |
| **2.1.2 Kỹ thuật nền tảng cho các thành phần không thuộc AI** | ❌ Chưa có (mục 2.A) |
| **2.2 Các nghiên cứu liên quan** | ❌ Trống |
| **2.3 Nhận xét** | ❌ Trống |

**Vì sao cần mục 2.A:** Chương 3 sẽ mô tả động cơ luật (Aho–Corasick, RE2, biên dịch trước) và Pruner (cắt tỉa đồ thị), nhưng Chương 2 chưa giới thiệu nền tảng của các kỹ thuật này. Nếu bỏ qua, Chương 3 sẽ phải vừa giải thích lý thuyết vừa mô tả thiết kế.

---

## 2. Nội dung cần viết

### 2.A Bổ sung vào 2.1.1 / 2.1.2 — nền tảng cho động cơ luật, Pruner và phản ứng

**A1. Rút gọn đồ thị phả hệ** — thêm thành `\paragraph{d)}` cuối mục 2.1.1.4 "Đồ thị phả hệ tiến trình" (khoảng 0,5–1 trang)
- Vấn đề: đồ thị tăng theo số sự kiện, nhiều cạnh lặp (đọc/ghi cùng tệp hàng nghìn lần).
- Các hướng giảm kích thước:
  - gộp cạnh lặp giữ nguyên quan hệ nhân quả (CPR, Xu và cộng sự, CCS 2016);
  - thu gom nút không còn ảnh hưởng tới tương lai (LogGC, Lee và cộng sự, CCS 2013);
  - tóm tắt đồ thị bằng phác thảo (HistoSketch trong UNICORN).
- Nêu đánh đổi giữa mất thông tin điều tra và bộ nhớ. Đây là cơ sở cho hai quy tắc của Pruner (gộp cạnh `(src,dst,kind)` + bộ đếm; xóa nút chết không còn con sống), sẽ trình bày ở Chương 3.

**A2. So khớp mẫu chuỗi hiệu năng cao** — `\subsubsection` mới trong 2.1.2, sau kỹ thuật tấn công (khoảng 1–1,5 trang)
- Bài toán: mỗi sự kiện phải được so với hàng trăm đến hàng nghìn điều kiện chuỗi (`contains`, `endswith`, regex) của luật Sigma.
- **Aho–Corasick** (Aho & Corasick, 1975): automaton đa mẫu, tìm mọi mẫu trong một lần quét, độ phức tạp O(n + m + z). Có hình minh họa trie + liên kết thất bại cho 3–4 chuỗi ví dụ lấy từ luật thật (ví dụ `urlcache`, `-enc`, `downloadstring`).
- **Biểu thức chính quy dựa trên automaton (RE2)** so với engine quay lui: thời gian tuyến tính theo độ dài đầu vào, không bị ReDoS (Cox, 2007/2010). Nêu giới hạn: RE2 không hỗ trợ backreference/lookaround, nên một số luật Sigma có `|re` không biên dịch được.
- **Thông dịch và biên dịch trước luật:** công cụ chuyển đổi Sigma (pySigma) sinh truy vấn cho SIEM; công cụ chạy Sigma trực tiếp trên nhật ký (Hayabusa, Chainsaw, Zircolite) thông dịch luật lúc chạy. Biên dịch luật thành mã gốc loại bỏ chi phí diễn giải trên mỗi sự kiện. Chỉ trình bày ý tưởng, phần hiện thực để ở Chương 3.

**A3. Cơ chế phản ứng trên Windows** — `\subsubsection` ngắn trong 2.1.2 (khoảng 0,5 trang, có thể gộp vào A2 nếu thiếu chỗ)
- `TerminateProcess` và quyền cần có (`PROCESS_TERMINATE`, `SeDebugPrivilege`); tiến trình mồ côi không tự kết thúc khi cha bị giết, nên phải kết thúc cả cây tiến trình.
- Tiến trình hệ thống thiết yếu (`csrss.exe`, `wininit.exe`, `smss.exe`, …): kết thúc chúng gây lỗi hệ thống, từ đó cần danh sách cho phép.
- Cô lập mạng bằng Windows Filtering Platform (chỉ nêu khái niệm). Mã nguồn hiện mới có `WOULD_ISOLATE`, nên viết đúng mức.
- Nguồn: Russinovich (đã có), tài liệu Microsoft Learn.

### 2.B Mục 2.2 — Các nghiên cứu liên quan

**2.2.1 Nghiên cứu trong nước** (khoảng 0,5 trang)
- Kết quả tìm kiếm sơ bộ (24/12/2026): không tìm thấy bài báo khoa học trong nước về phát hiện tấn công trên Windows bằng đồ thị phả hệ hoặc tác tử EDR. Chỉ có sản phẩm thương mại (ví dụ CyRadar EDR, tài liệu không công bố thuật toán) và các báo cáo môn học về phát hiện mã độc bằng học máy trên nhật ký sự kiện.
- **Việc cần làm:**
  - tra Google Scholar;
  - tra Tạp chí Khoa học và Kỹ thuật (Học viện Kỹ thuật Mật mã) và Tạp chí An toàn thông tin;
  - tra kỷ yếu các hội nghị trong nước có chủ đề an toàn thông tin (ví dụ RIVF, SoICT, KSE);
  - tra kho KLTN/luận văn UIT, Bách khoa, Học viện Kỹ thuật Mật mã.
  - Từ khóa: "phát hiện mã độc dựa trên hành vi", "EDR", "provenance graph", "Sysmon", "Windows event log".
- Nếu vẫn không có công trình phù hợp: viết 1 đoạn ngắn nêu những gì đã tìm và kết luận "chưa ghi nhận công trình…", không viết dài để lấp chỗ.

**2.2.2 Nghiên cứu ngoài nước** — nhóm theo hướng tiếp cận, khoảng 3–4 trang. Mỗi công trình viết theo cùng bốn ý: ý tưởng → dữ liệu/nền tảng → kết quả chính (số liệu từ bài gốc) → hạn chế khi đưa lên tác tử Windows.

| Nhóm | Công trình | Điểm cần nêu |
|---|---|---|
| a) Lần vết và rút gọn dữ liệu phả hệ | BackTracker (đã có bib); LogGC; CPR | Nền tảng lần ngược; vấn đề bùng nổ phụ thuộc và kích thước dữ liệu |
| b) Phát hiện theo luật/TTP trên đồ thị | **SLEUTH** (USENIX Security 2017); **HOLMES** (IEEE S&P 2019); **POIROT** (CCS 2019) | Gần với đề tài nhất: luật ánh xạ sự kiện sang TTP rồi tương quan theo luồng thông tin. HOLMES có dùng dữ liệu ETW của Windows. Phân tích tập trung, đánh giá chủ yếu hồi tố trên DARPA TC |
| c) Phát hiện bất thường/học trên đồ thị | UNICORN (đã có); NoDoze (NDSS 2019); ShadeWatcher (đã có); ATLAS (đã có) | Chỉ trình bày ở mức hệ thống (dữ liệu, nơi chạy, tài nguyên); phần thuật toán học để ở mục AI. Hầu hết chạy trên Linux audit hoặc DARPA TC, mô hình nặng |
| d) Luật Sigma và EDR trong thực tế | Hayabusa / Chainsaw / Zircolite (công cụ); Karantzas & Patsakis (2021), đánh giá EDR thương mại trước các vectơ APT | Sigma được dùng chủ yếu ngoại tuyến trên EVTX. EDR thương mại vẫn bị vượt qua bởi một số kỹ thuật, củng cố lý do cần nhiều tầng phát hiện |

Gợi ý hình: một hình dòng thời gian 2003–2023 xếp các công trình theo 3 nhóm. Hình này không bắt buộc, có thể thay bằng bảng ở 2.3.

### 2.C Mục 2.3 — Nhận xét (khoảng 1–1,5 trang)

**Bảng B1** so sánh các công trình ở 2.2.2 và khóa luận. Các cột:
- Nền tảng / nguồn dữ liệu (Linux audit, DARPA TC, ETW, EVTX);
- Vị trí phân tích (máy chủ / tác tử);
- Thời gian thực hay hồi tố;
- Cơ chế phát hiện (luật, TTP trên đồ thị, bất thường, học có giám sát);
- Có phản ứng tự động không;
- Yêu cầu tài nguyên (nếu bài gốc có số liệu).

Ô nào bài gốc không nêu thì ghi "không nêu", không suy đoán.

**Khoảng trống** (chỉ nêu những gì bảng chứng minh được):
1. Phần lớn công trình phân tích tập trung hoặc ngoại tuyến, đánh giá trên dữ liệu Linux/DARPA TC.
2. Các công cụ chạy Sigma trên Windows phần lớn là ngoại tuyến (EVTX), không gắn với phản ứng tức thời.
3. Các hướng luật và học máy thường tách rời; ít công trình hợp nhất cả hai cùng ngữ cảnh đồ thị trên điểm cuối.

**Định vị khóa luận:** một đoạn nối từng khoảng trống với thành phần tương ứng ở Chương 3. Lưu ý: chỉ hứa những gì mã nguồn đã làm (xem `KE-HOACH-VIET-TIEP.md` mục 3, L1–L10). Ví dụ không viết "vượt trội về độ chính xác" khi chưa có số liệu.

---

## 3. Tài liệu tham khảo cần thêm vào `references.bib`

Kiểm tra DOI/URL từng mục trước khi thêm. Không thêm mục nào chưa mở được bản gốc.

| Khóa đề xuất | Công trình | Dùng ở |
|---|---|---|
| `aho1975efficient` | Aho, Corasick. *Efficient string matching: an aid to bibliographic search*. CACM 18(6), 1975 | A2 |
| `cox2010re2` | Cox. *Regular Expression Matching in the Wild* (RE2), 2010; có thể thêm *Regular Expression Matching Can Be Simple And Fast*, 2007 | A2 |
| `lee2013loggc` | Lee, Zhang, Xu. *LogGC: Garbage Collecting Audit Log*. CCS 2013 | A1, 2.2a |
| `xu2016cpr` | Xu và cộng sự. *High Fidelity Data Reduction for Big Data Security Dependency Analyses*. CCS 2016 | A1, 2.2a |
| `hossain2017sleuth` | Hossain và cộng sự. *SLEUTH: Real-time Attack Scenario Reconstruction from COTS Audit Data*. USENIX Security 2017 | 2.2b |
| `milajerdi2019holmes` | Milajerdi và cộng sự. *HOLMES: Real-time APT Detection through Correlation of Suspicious Information Flows*. IEEE S&P 2019 | 2.2b |
| `milajerdi2019poirot` | Milajerdi và cộng sự. *POIROT: Aligning Attack Behavior with Kernel Audit Records for Cyber Threat Hunting*. CCS 2019 | 2.2b |
| `hassan2019nodoze` | Hassan và cộng sự. *NoDoze: Combatting Threat Alert Fatigue with Automated Provenance Triage*. NDSS 2019 | 2.2c |
| `karantzas2021edr` | Karantzas, Patsakis. *An Empirical Assessment of Endpoint Detection and Response Systems against Advanced Persistent Threats Attack Vectors*. J. Cybersecurity and Privacy, 2021 | 2.2d |
| `hayabusa`, `chainsaw`, `zircolite` | Kho GitHub của từng công cụ (@misc, ghi ngày truy cập) | A2, 2.2d |
| `ms_terminateprocess`, `ms_wfp` | Microsoft Learn: TerminateProcess; Windows Filtering Platform | A3 |

---

## 4. Thứ tự thực hiện và khối lượng

| Bước | Việc | Phụ thuộc | Khối lượng ước tính |
|---|---|---|---|
| 1 | Tìm và đọc nguồn: kiểm chứng bib mục 3; tra nghiên cứu trong nước | — | 1 buổi |
| 2 | Viết 2.2.2 (nhóm b trước vì gần đề tài nhất, sau đó a, c, d) | Bước 1 | ~3–4 trang |
| 3 | Viết 2.3 + Bảng B1 | Bước 2 | ~1,5 trang |
| 4 | Viết A2 (so khớp mẫu) + hình Aho–Corasick (TikZ) | Bước 1 | ~1,5 trang |
| 5 | Viết A1 (rút gọn đồ thị) và A3 (phản ứng) | Bước 1 | ~1–1,5 trang |
| 6 | Viết 2.2.1 trong nước | Kết quả tra cứu bước 1 | ~0,5 trang |
| 7 | Build `.\build.ps1 -Mode wsl`, rà văn phong theo `RA-SOAT-VAN-PHONG.md` | Tất cả | — |

Tổng cộng Chương 2 tăng thêm khoảng 8–10 trang (hiện khoảng 14 trang), chưa tính phần AI.

Thứ tự ưu tiên nếu thiếu thời gian: **2.2.2(b) → 2.3 → A2 → 2.2.2(a,c,d) → A1 → 2.2.1 → A3.**
