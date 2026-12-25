# Kế hoạch viết tiếp Khóa luận

> Lập ngày 23/12/2026, sau khi đọc toàn bộ `KLTN-LATEX-main` và 4 repo mã nguồn
> (`etw-telemetry-collector`, `rule-engine`, `ai-engine`, `edr-agent`).
> File này bổ sung cho `SUON-THESIS.md`. Chỗ nào hai file khác nhau thì **mã nguồn và số liệu đo là chuẩn**.

---

## 1. Hiện trạng bản thảo

| Phần | Trạng thái | Ghi chú |
|---|---|---|
| Chương 1 – Tổng quan | ✅ Xong (~90 dòng) | Cần sửa vài chi tiết cho khớp mã nguồn (mục 3) |
| 2.1.1 Khái niệm | ✅ Xong | EDR, APT/fileless/LOLBins, ETW + bảng 4 nhóm sự kiện, provenance graph, ATT&CK, Sigma |
| 2.1.2 Kỹ thuật nền tảng | 🟡 ~50% | Đã có: kỹ thuật tấn công (T1055.x, T1547.001). **Thiếu:** LightGBM, ONNX/INT8/ONNX Runtime (đang là TODO) |
| 2.2 Nghiên cứu liên quan | ❌ Trống | |
| 2.3 Nhận xét | ❌ Trống | |
| Chương 3 – Phương pháp | ❌ Chỉ có tiêu đề mẫu | Phần lõi, nhiều tư liệu nhất trong mã nguồn |
| Chương 4 – Thực nghiệm | ❌ Chỉ có tiêu đề mẫu | Số liệu có trong `edr-agent/eval/results.md` và `rule-engine/docs/replay-harness.md` |
| Chương 5 – Kết luận | ❌ Trống | |
| Tóm tắt, Từ viết tắt, Phụ lục A/B | ❌ Trống / còn mẫu | `abbreviation.tex` vẫn là từ viết tắt mẫu của UIT |
| `references.bib` | 24 mục | Còn mục mẫu `devlin-etal-2019-bert` không dùng; chưa có LightGBM, ONNX, DARPA TC, Atomic Red Team, krabsetw, RE2, Aho–Corasick |

---

## 2. Những gì mã nguồn thực sự làm (tư liệu cho Chương 3–4)

**Kiến trúc** (`edr-agent`, superproject):
`ETW sensor → Normalizer → RingBuffer → BehaviorGraph (+SQLite, Pruner) → [Rule Engine ∥ AI Engine] → DecisionFusion → LocalResponse → AlertStore`

| Thành phần | Sự thật trong mã | File tham chiếu |
|---|---|---|
| Sensor | krabsetw, 4 provider theo GUID (Kernel-Process/File/Registry/Network), đọc PEB để bù CommandLine, chuẩn hóa đường dẫn NT→DOS | `etw-telemetry-collector/src/sensor/*` |
| Normalizer | `EventKind`: ProcessCreate/Terminate, FileRead/Write/Delete/Rename, RegSetValue/CreateKey/DeleteKey, NetConnect, DnsQuery; cache phả hệ pid→ProcessInfo; nhãn `token_elevated`, `is_system` | `src/normalizer/normalizer.cpp`, `include/etwc/common/types.hpp` |
| Lưu trữ | SQLite WAL, batch 512 / 1 s, `INSERT OR IGNORE` theo UUID | `src/storage/sqlite_store.cpp` |
| BehaviorGraph | dedup cạnh `(src,dst,kind)` + `count`, nút tiến trình mới mỗi ProcessCreate (chống PID tái dụng), xuất DOT/JSON | `src/graph/behavior_graph.cpp` |
| Pruner | xóa nút chết (trừ khi còn con sống), xóa tài nguyên mồ côi, thu gọn subgraph sạch (allowlist, cap 64) | `src/graph/pruner.cpp` |
| Rule Engine | Sigma YAML → AST → **sinh mã C++20 tĩnh (AOT)**; 2842 luật SigmaHQ → chọn `medium` + blocklist 7 luật (1129 luật); whitelist kép; regex RE2; index theo `process_name`; Aho–Corasick lọc ứng viên; 3 trạng thái Clean/Critical/Unknown; p50 ≈ 4 µs/sự kiện | `rule-engine/compiler/sigma_aotc`, `docs/replay-harness.md` |
| AI Engine | **14 đặc trưng giá trị thô** (không chuẩn hóa), LightGBM (100 cây, depth 5, lr 0.03), xuất ONNX (192 KB), ONNX Runtime C++, parity test với notebook | `ai-engine/docs/ai-engine.md`, `reference/edr-project-training.ipynb` |
| Fusion | `S_base = Critical ? 1 : S_ml`; `+P_graph = 0.2` nếu khớp mẫu đồ thị; `×1.3` nếu `C_susp ≥ 2`; clamp [0,1]; ngưỡng .3/.5/.7/.9 → 5 mức | `edr-agent/include/edr/fusion/decision_fusion.hpp` |
| Mẫu đồ thị | 4 mẫu tĩnh: office→script, script→LOLBin, explorer→temp, mshta/rundll32→mạng | `include/edr/fusion/graph_pattern.hpp` |
| Phản ứng | bậc thang 5 mức; ghi alert trước; kill nhánh lá→gốc; allowlist cứng; `dry_run` mặc định; WOULD_ISOLATE | `include/edr/response/local_response.hpp` |
| Bất đồng bộ | consumer ∥ ml_worker qua `MlQueue` (SPSC, drop-oldest, 2048); token-bucket rescore 1/s/pid | `include/edr/ml/ml_queue.hpp`, `rescore_limiter.hpp` |
| Kiểm thử | 73 TEST_CASE (collector 27, edr-agent 93 assert…) | `*/tests` |

**Dữ liệu thực nghiệm:** 2 bộ tự thu bằng collector — `benign-01` (máy thật, 202 tiến trình có nhãn) và `art-03` (VM, Atomic Red Team: T1047, T1053.005, T1105, T1140, T1218.010, T1218.011, T1547.001; 126 tiến trình độc). Thư mục `etwc-datasets/` **không có trong D:\tem**.

**Dữ liệu huấn luyện mô hình:** DARPA TC **Engagement 5, FiveDirections** (Windows), 50 tệp; 3.785.085 benign / 2.846.450 malicious. Kết quả trên tập test E5: **ROC-AUC 0,629, Precision 58,9 %, Recall 37,0 %, FPR 19,4 %**.

---

## 3. Chỗ lệch giữa bản thảo / sườn và mã nguồn (cần quyết định trước khi viết)

| # | Bản thảo / sườn nói | Mã nguồn / số liệu thực | Đề xuất |
|---|---|---|---|
| L1 | Vector **16 chiều**, chuẩn hóa min–max/log, Optuna | **14 đặc trưng thô**, không chuẩn hóa, không Optuna | Viết theo 14 đặc trưng; bỏ min–max/Optuna khỏi 2.1.2 và 3.3.3 (hoặc làm thật) |
| L2 | Dữ liệu DARPA TC **THEIA**, tỷ lệ 80/20 | DARPA E5 **FiveDirections** | Sửa thành FiveDirections; kiểm tra tỷ lệ chia trong notebook (test 1.657.884 mẫu ≈ 25 %) |
| L3 | Mục tiêu F1 > 0,92, FPR < 0,5 % | Mô hình thật: ROC-AUC 0,63 trên E5; trên ETW `S_ml ≈ 0,5` cho hầu hết sự kiện (**lệch miền**); Fusion HIGH+ recall 34,9 %, FPR benign 0 % | **Quyết định lớn nhất** — xem mục 4 |
| L4 | Ablation F1 62 % (D > C > A > B) | Số đó đo bằng **ONNX mock trọng số đặt tay** | Không được trình bày như năng lực mô hình; chỉ dùng để chứng minh đường ống, hoặc chạy lại ablation với mô hình thật/mô hình mới |
| L5 | INT8 làm mô hình ~110 KB | INT8 chỉ làm trên mock; mô hình thật FP32 192 KB | Lượng tử hóa mô hình thật rồi đo, hoặc ghi rõ là chỉ kiểm chứng đường ống |
| L6 | So sánh baseline Sequence Autoencoder / Quantized GNN | Chưa hiện thực | Bỏ baseline ngoài; dùng ablation A/B/C/D làm baseline nội bộ (đề xuất), hoặc so sánh định tính với UNICORN/ATLAS ở Chương 2 |
| L7 | Ch.2 mục 2.1.2 nhấn mạnh T1055.x (DLL Injection, Hollowing, Thread Hijacking), dấu vết qua sự kiện tạo luồng (mã 3) và nạp ảnh (mã 5) | Collector **không thu** sự kiện tạo luồng / nạp ảnh; ART chạy T1047, T1053.005, T1105, T1140, T1218.x, T1547.001 — không có T1055 | Hoặc rút gọn phần T1055 thành bối cảnh và thêm LOLBins T1218/T1105 vào 2.1.2; hoặc ghi rõ T1055 là giới hạn ở Chương 5 |
| L8 | Ch.1 mục tiêu: "đóng gói hoàn chỉnh, sẵn sàng vận hành"; "đồng bộ bất tuần tự" | Có `edr_service`, WiX packaging; chưa chạy live trên VM; report server chưa làm | Viết đúng mức đã đạt; đưa phần chưa làm vào Hạn chế |
| L9 | CPU < 3 %, RAM < 150 MB, MTTD < 100 ms, ETW drop < 0,1 % | RAM 118 MB (replay); CPU idle 0 % và MTTD 0,2 ms chỉ trong `edr_live_demo` (không qua ETW); CPU xử lý 6,2 %; ETW lost = 0 trên VM (collector); MTTD theo dòng thời gian p50 0 ms / max 2082 ms | Trình bày kèm điều kiện đo; nếu kịp, chạy runbook `docs/live-demo-vm.md` trên VM để có số live |
| L10 | Rule engine README: "S_graph=1.0", "vector 16 chiều" | Mã fusion: P_graph = 0,2 | README cũ — theo mã |

---

## 4. Quyết định cần chốt với nhóm / GVHD

**Q1 — Câu chuyện của phần AI (ảnh hưởng Ch.3.3.3, toàn bộ Ch.4, Ch.5):**

- **Phương án A (đề xuất nếu còn ≥ 3 tuần):** huấn luyện lại LightGBM trên dữ liệu ETW tự thu (benign + ART, nhiều mẻ hơn), giữ chữ ký 14 đặc trưng → chỉ cần đổi file ONNX, chạy lại `eval-ablation.ps1`. Chương 4 có số ablation thật và có thể kể thêm kết quả lệch miền E5→ETW như một phát hiện.
- **Phương án B (nếu hết thời gian):** giữ mô hình E5, viết lệch miền thành **kết quả thực nghiệm chính**: ML đơn lẻ không dùng được trên ETW, nhưng thiết kế Fusion cách ly nhiễu vào MEDIUM nên quyết định HIGH+ vẫn an toàn (FPR benign 0 %). Mục tiêu F1 > 0,92 phải ghi là không đạt.

**Q2 — Mục tiêu định lượng ở Ch.1/Bảng B8:** giữ nguyên và báo cáo đạt/không đạt, hay hạ xuống mức thực tế? (Đề xuất: giữ và báo cáo trung thực.)

**Q3 — Phần T1055 ở Ch.2 (L7):** rút gọn hay giữ nguyên rồi nêu giới hạn?

**Q4 — Có chạy live trên VM trước khi nộp không?** Quyết định có thể có số MTTD/CPU live (L9).

---

## 5. Kế hoạch viết theo thứ tự

Thứ tự đề xuất: **Ch.3 → Ch.4 → hoàn thiện Ch.2 → Ch.5 → Ch.1 (sửa) → phần phụ.** Viết Ch.3 trước vì mọi chi tiết đã có trong mã; Ch.2 phần còn thiếu (LightGBM, ONNX, related work) chỉ cần dẫn những gì Ch.3 dùng.

### Bước 1 — Chương 3: Phương pháp đề xuất (ưu tiên cao nhất)
- **3.1 Phát biểu bài toán:** input là luồng `NormalizedEvent` (trường thực tế trong `normalized_event.hpp`), đơn vị đánh giá là tiến trình `(pid, start_time)`; output `(S_final, level ∈ 5 mức, hành động)`.
- **3.2 Kiến trúc tổng quan:** H7 (data-flow end-to-end) + H8 (3 tầng), vẽ bằng TikZ cho đồng bộ với hình process hollowing ở Ch.2. Nêu mô hình luồng producer/consumer/ml_worker.
- **3.3.1 Tầng nền tảng:** sensor (GUID, PEB, NT→DOS), normalizer, ring buffer + SQLite WAL, BehaviorGraph (dedup, PID tái dụng, partial ordering kế thừa UNICORN), Pruner (thay HistoSketch). Bảng B2 đã có ở Ch.2 → chỉ tham chiếu.
- **3.3.2 Rule Engine:** pipeline AOT Sigma→AST→C++ (H10), chọn luật (2842 → 1129, `medium` + blocklist; lý do từ bảng tiến trình chỉ số), whitelist kép + 3 trạng thái (H11), tối ưu: index cấp 2, hàm so khớp chuyên biệt, Aho–Corasick, RE2. Bảng B5 (luật trúng theo kỹ thuật — lấy từ output `re_replay` mục LUẬT TRÚNG).
- **3.3.3 AI Engine:** bảng B3 với **14 đặc trưng** (tên, ý nghĩa, cách tính), pipeline huấn luyện → ONNX → ONNX Runtime (H13), kiểm chứng parity (golden vector + MD5), suy diễn bất đồng bộ qua MlQueue.
- **3.3.4 Decision Fusion:** công thức (đánh số phương trình), 4 mẫu đồ thị, C_susp, bảng B4 (ngưỡng 5 mức), lưu đồ H14.
- **3.3.5 LocalResponse:** bậc thang phản ứng theo mức, kill lá→gốc, allowlist cứng, dry_run/enforce, AlertStore idempotent (H15).
- **3.4 Độ phức tạp:** chi phí ingest đồ thị O(1) trung bình/sự kiện (hash index), Rule p50 4 µs, bộ nhớ chặn bởi Pruner + soft_vertex_limit; kiểm tra lại biểu thức O(R×|E|) trong sườn có còn đúng với mã không.

### Bước 2 — Chương 4: Thực nghiệm (phụ thuộc Q1)
- **4.1** Bộ dữ liệu: E5 FiveDirections (huấn luyện) + benign-01, art-03 (đánh giá) — bảng B7; cách gán nhãn từ `manifest.json` + nhánh con `runner_pid` (`tools/label.py`). Môi trường: bảng B6 (VM, Windows build, MSVC, ONNX Runtime 1.x, LightGBM 4.6.0).
- **4.2** Độ đo: P/R/F1/FPR theo tiến trình, latency/sự kiện, MTTD (hai định nghĩa: dòng thời gian và wall-clock), RAM/CPU, ETW lost, ml_jobs_dropped — bảng B8.
- **4.3** Kết quả: (a) Rule Engine qua các giai đoạn GĐ0→tối ưu; (b) ML đơn lẻ trên E5 và trên ETW; (c) ablation A–D (+D′ INT8); (d) phân bố 5 mức; (e) hiệu năng & tài nguyên; (f) hành động phản ứng dry_run/enforce.
- **4.4** Thảo luận: lệch miền E5→ETW, vai trò cách ly của Fusion, case study một chuỗi tấn công trên art-03 (H21, xuất DOT từ BehaviorGraph), FP/FN điển hình, đối chiếu mục tiêu.
- Hình: H18 (bar theo kỹ thuật ATT&CK), H19 (CPU/RAM) chỉ vẽ nếu có số; không vẽ ROC (H17) nếu không có điểm số thật trên ETW.

### Bước 3 — Hoàn thiện Chương 2
- 2.1.2: thêm **LightGBM** (GBDT, leaf-wise, GOSS, EFB; vì sao chọn cây thay vì GNN cho tác tử) và **ONNX / ONNX Runtime / lượng tử hóa INT8**; xử lý L7.
- 2.2.1 Trong nước: cần tìm (luận văn/bài báo VN về EDR, phát hiện mã độc hành vi). Nếu không tìm được công trình phù hợp, ghi ngắn gọn và lý giải.
- 2.2.2 Ngoài nước: UNICORN, ATLAS, ShadeWatcher (đã có bib), thêm HOLMES, POIROT, KAIROS/Flash nếu cần; mỗi công trình: ý tưởng, ưu điểm, hạn chế trên điểm cuối Windows.
- 2.3 Nhận xét: bảng B1 + khoảng trống → định vị đề tài.

### Bước 4 — Chương 5
Kết luận theo 4 mục tiêu cụ thể của Ch.1 (đạt / đạt một phần); Hạn chế (lệch miền, dữ liệu ít, không thu thread/image-load, chưa live VM, chưa report server, Pruner/whitelist suy từ ít dữ liệu); Hướng phát triển (huấn luyện trên ETW, thêm provider Threat-Intelligence/ImageLoad, mẫu đồ thị học được, đồng bộ SIEM).

### Bước 5 — Sửa Chương 1 và phần phụ
- Ch.1: chỉnh mục tiêu/phạm vi theo L7–L9 (ví dụ phạm vi sự kiện có cả DnsQuery).
- Tóm tắt (`abstraction.tex`), Từ viết tắt (thay mục mẫu bằng EDR, ETW, APT, LOLBins, PEB, AOT, AST, ONNX, GBDT, MTTD, FPR, ART…), Phụ lục A (danh sách 14 đặc trưng chi tiết / cấu hình luật), Phụ lục B (hướng dẫn build & chạy, kết quả test).
- `references.bib`: xóa mục BERT mẫu; thêm LightGBM (Ke et al., NeurIPS 2017), ONNX, ONNX Runtime, DARPA TC E5, Atomic Red Team, krabsetw, RE2, Aho–Corasick (1975), HOLMES (S&P 2019).

---

## 6. Việc kỹ thuật nên làm song song (để Ch.4 có số)
1. Chép `etwc-datasets/` (benign-01, art-03) vào máy viết để tái lập bảng.
2. Chạy `scripts/eval-ablation.ps1` với **mô hình thật** để thay bảng ablation mock.
3. Nếu chọn Phương án A: thu thêm benign + ART, huấn luyện lại, xuất ONNX, lượng tử hóa INT8.
4. Xuất đồ thị tấn công art-03 (`to_dot`) làm hình case study.
5. (Tùy Q4) chạy `edr_service` trên VM theo `docs/live-demo-vm.md`.
