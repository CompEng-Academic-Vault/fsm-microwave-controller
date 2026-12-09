# Perbandingan Implementasi FPGA vs. ASIC (`microwave_controller_core`)

Dokumen ini merupakan kerangka evaluasi perbandingan hasil implementasi desain *Digital Microwave Oven Controller* pada target **FPGA (Xilinx Basys 3 / Vivado)** dan **ASIC (LibreLane / Open PDK)**.

---

## 1. Tabel Perbandingan Metrik Utama

| Parameter / Metrik | Implementasi FPGA (Basys 3 / Vivado) | Implementasi ASIC (LibreLane / Open PDK) | Catatan / Faktor Pembeda |
| :--- | :--- | :--- | :--- |
| **Target Clock / Periode** | `25 MHz` (`40.000 ns`) | `25 MHz` (`40.000 ns`) | Sama-sama menggunakan RTL `src/microwave_controller_core.sv` tanpa modifikasi logika. |
| **Frekuensi Maksimum ($F_{\max}$)** | `[Isi dari Timing Summary Vivado]` | `[Isi dari OpenSTA post-route]` | Dipengaruhi arsitektur *routing* tetap pada FPGA vs. *custom routing* & *standard cell* pada ASIC. |
| **Setup / Hold Slack (WNS)** | `[Isi WNS setup/hold FPGA]` | `[Isi WNS setup/hold OpenSTA]` | Pastikan keduanya bernilai $\ge 0\text{ ns}$ agar bebas pelanggaran *timing*. |
| **Penggunaan Logika & Register** | `[Isi jumlah LUT & Flip-Flop]` | `[Isi total cell count & Flip-Flop Yosys]` | FPGA memetakan logika ke LUT berbasis SRAM; ASIC memetakan langsung ke *standard cell* gerbang logika. |
| **Luas Area / Utilisasi** | `[Isi % utilisasi slice/LUT/FF]` | `[Isi Die/Core Area ($\mu\text{m}^2$) & % utilization]` | ASIC mengukur luas fisik silikon aktual, sedangkan FPGA mengukur persentase blok yang terpakai di *chip*. |
| **Konsumsi Daya (Power)** | `[Isi Total On-Chip Power Vivado]` | `[Isi Internal + Switching + Leakage OpenROAD]` | ASIC umumnya memiliki daya dinamis/statis jauh lebih rendah karena tidak membawa *overhead* konfigurasi FPGA. |
| **Critical Path** | `[Isi jalur kritis dari Timing Report]` | `[Isi jalur sel standar dari OpenSTA]` | Telusuri register awal ke register tujuan (umumnya pada *counter* `TICK_CYCLES` atau logika transisi FSM). |
| **Waktu Pengembangan & Fleksibilitas** | Cepat (sintesis hingga *bitstream* hitungan menit; dapat diprogram ulang) | Lebih panjang (sintesis, *floorplan*, *placement*, *routing*, DRC/LVS signoff; permanen) | FPGA unggul untuk *prototyping* cepat, sedangkan ASIC unggul untuk efisiensi area, daya, dan produksi massal. |

---

## 2. Poin Analisis Trade-Off (Bahan Bab VI Laporan & Issue #11)

1. **Trade-Off Area & Resource:**
   - *[Jelaskan perbandingan antara pemakaian LUT/FF di FPGA dengan jumlah standard cell serta luas core di ASIC.]*
2. **Trade-Off Kecepatan ($F_{\max}$) & Critical Path:**
   - *[Jelaskan sel standar yang membentuk critical path di OpenSTA (misalnya adder/comparator pada counter timer) dan mengapa $F_{\max}$ ASIC berbeda dari FPGA.]*
3. **Trade-Off Daya & Biaya Implementasi:**
   - *[Jelaskan komponen daya dominan dari laporan OpenROAD dan mengapa desain ASIC lebih hemat daya namun membutuhkan tahap verifikasi fisik DRC/LVS yang ketat.]*
