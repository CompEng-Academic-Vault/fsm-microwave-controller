# Perbandingan Implementasi FPGA vs. ASIC (`microwave_controller_core`)

Dokumen ini memuat evaluasi perbandingan hasil implementasi desain *Digital Microwave Oven Controller* pada target **FPGA (Xilinx Basys 3 / Vivado)** dan **ASIC (LibreLane / Sky130A PDK)** menggunakan RTL `src/microwave_controller_core.sv` yang sama tanpa perubahan logika inti.

---

## 1. Tabel Perbandingan Metrik Utama

| Parameter / Metrik | Implementasi FPGA (Basys 3 / Vivado) | Implementasi ASIC (LibreLane / Sky130A) | Catatan / Faktor Pembeda |
| :--- | :--- | :--- | :--- |
| **Target Clock / Periode** | `25 MHz` (`40.000 ns`) | `25 MHz` (`40.000 ns`) | Target frekuensi disamakan agar perbandingan *timing* dan perilaku seimbang. |
| **Frekuensi Maksimum ($F_{\max}$)** | `[Lengkapi dari Timing Summary Vivado]` | `[Lengkapi dari laporan OpenSTA post-route]` | FPGA bergantung pada *routing* tetap dan *fabric* LUT; ASIC dioptimalkan pada *standard cell* & *custom routing*. |
| **Setup / Hold Slack (WNS)** | `[Lengkapi WNS setup & hold FPGA]` | `0` pelanggaran setup & hold (`[Lengkapi nilai WNS dari metrics.csv]`) | Terpenuhi di target `25 MHz` (`40 ns`); perhatikan pula catatan `22` *max slew violation* di corner `ss_100C_1v60`. |
| **Penggunaan Logika & Register** | `[Lengkapi jumlah LUT & FF Vivado]` | `[Lengkapi jumlah sel & FF dari metrics.csv]` (`225` devices / `230` nets pada verifikasi LVS) | FPGA memetakan logika ke LUT/FF *fabric*; ASIC memetakan langsung ke *standard cell* gerbang logika. |
| **Luas Area / Utilisasi** | `[Lengkapi % utilisasi LUT/FF/Slice]` | Core area: `4414.23 µm²`, Die area: `7070.18 µm²` (`[Lengkapi % utilisasi dari metrics.csv]`) | ASIC menunjukkan luas silikon fisik aktual; FPGA menunjukkan persentase blok yang terpakai pada *chip*. |
| **Konsumsi Daya (Power)** | `[Lengkapi Total On-Chip Power Vivado]` | Total power: `~0.1024 mW` (`[Rinci internal/switching/leakage dari metrics.csv]`) | ASIC umumnya jauh lebih hemat daya karena tidak memiliki *overhead* konfigurasi FPGA. |
| **Signoff / Verifikasi** | Bitstream & verifikasi pada target FPGA | `DRC = 0`, `LVS = match uniquely` (`225` devices, `230` nets) | ASIC mensyaratkan lolos aturan fisik (*DRC/LVS*) sebelum *signoff* GDSII. |
| **Waktu Pengembangan & Fleksibilitas** | Cepat (*reprogrammable*, iterasi singkat) | Lebih panjang (alur fisik penuh & *signoff*, sifat tetap) | FPGA ideal untuk *prototyping* & validasi cepat; ASIC ideal untuk efisiensi PPA & volume besar. |

---

## 2. Penelusuran Critical Path ke Sel Standar

- **Jalur Kritis pada ASIC (OpenSTA):** Telusuri jalur *timing* terpanjang dari *flip-flop* sumber ke *flip-flop* tujuan (umumnya melalui logika *counter* pewaktuan/*tick*, komparator nilai hitung mundur, atau logika transisi *state* FSM) beserta daftar *standard cell* dan *net* yang dilaluinya berdasarkan laporan STA pada `librelane/logs/`.
- **Catatan Transisi / Slew (`max slew`):** Pada *run* `sky130A` tercatat `22` *max slew violation* di corner `ss_100C_1v60` meskipun *setup* dan *hold* pada `25 MHz` terpenuhi—cantumkan evaluasi ini sebagai poin analisis lanjutan (misalnya terkait *buffer insertion* atau ukuran *driver* sel).
- **Perbandingan Jalur Kritis dengan FPGA:** Bandingkan *delay* logika dan *net* di ASIC dengan *logic delay* serta *net delay* pada laporan *timing* Vivado untuk melihat bagian mana yang paling membatasi $F_{\max}$.

---

## 3. Analisis Trade-Off Utama

1. **Area & Resource:**
   - Pada FPGA, logika direalisasikan menggunakan LUT dan *flip-flop* yang tersedia di *fabric*, sehingga efisiensi bergantung pada pemetaan blok yang ada. Pada ASIC, desain dipetakan langsung ke *standard cell* dengan luas *core* `4414.23 µm²` dan *die* `7070.18 µm²`, sehingga ukuran fisik dapat disesuaikan dengan kebutuhan blok logika.
2. **Kecepatan ($F_{\max}$) & Timing:**
   - Perbedaan $F_{\max}$ antara FPGA dan ASIC muncul karena perbedaan struktur *interconnect* (jalur *routing* tetap pada FPGA vs. *routing* logam khusus pada ASIC) serta karakteristik sel pada PDK `sky130A`. Pastikan nilai *slack* dan *critical path* merujuk langsung ke angka log terbaru.
3. **Daya & Biaya / Siklus Pengembangan:**
   - ASIC mencapai total daya sekitar `~0.1024 mW` tanpa *overhead* konfigurasi *fabric* FPGA, namun memerlukan waktu dan biaya *signoff* (DRC/LVS/STA) yang lebih ketat. Sebaliknya, FPGA lebih cepat diuji dan diubah desainnya selama tahap pengembangan.
