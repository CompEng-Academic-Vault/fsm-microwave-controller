# Pembagian Peran PIC & Alur Kerja Mingguan (W11 – W14)

Dokumen ini menjadi panduan pembagian tanggung jawab utama (**Person in Charge / PIC**) dan rotasi fokus kerja tim pada proyek **Digital Microwave Oven Controller Berbasis FSM** (`fsm-microwave-controller`).

---

## 1. Detail Tugas Tiap PIC

### PIC RTL Designer
* Merancang arsitektur *core* portabel (`src/`), partisi *datapath*–*control* (FSM `enum`), diagram blok, dan tabel *interface*.
* Menulis kode RTL yang bersih (`always_ff`, `always_comb`, konsisten `=` vs `<=`, bebas *latch* tak disengaja, serta tanpa PLL, *pin mapping*, maupun *vendor primitive* di dalam *core*).
* Membantu penyesuaian logika *core* apabila ditemukan kendala saat verifikasi fungsional, sintesis FPGA, atau analisis *timing*.

### PIC Verification Engineer
* Menyusun *golden model* (Python/C) untuk membandingkan perilaku yang diharapkan dengan keluaran RTL.
* Menulis *self-checking testbench* (`tb/`) yang otomatis mencetak `PASS/FAIL`, menjalankan pengecekan *lint*, memastikan *coverage* *state* dan transisi FSM, serta menyimpan *waveform* (`.vcd`).
* Membantu memverifikasi kesesuaian perilaku sistem pada tahap pengujian FPGA.

### PIC Physical Designer
* Menangani jalur implementasi fisik: *vendor wrapper* (`fpga/`), *timing/pin constraints*, kompilasi *bitstream*, serta pencatatan *resource* dan $F_{\max}$ pada perangkat lunak FPGA (Quartus/Vivado).
* Menjalankan *flow* **LibreLane** (`librelane/`) pada *open PDK* hingga tercapai **DRC = 0**, **LVS *clean***, dan *timing* terpenuhi, lalu memvisualisasikan hasil GDSII pada **KLayout**.
* Memimpin ekstraksi dan pembacaan *log* (**Yosys**, **OpenSTA**, **OpenROAD**) serta menyusun bagian perbandingan **FPGA vs. ASIC**.

---

## 2. Kaitan PIC dengan Progres Mingguan (22 Nov – 19 Des 2026)

| Minggu | Fokus Utama | PIC Utama | Dukungan Anggota Tim Lainnya |
| :--- | :--- | :--- | :--- |
| **W11 (22–28 Nov)** | Kunci spek, diagram blok & FSM, *golden model*, RTL `src/`, *testbench* `tb/` | **RTL Designer** *(bersama **Verification Engineer**)* | **Physical Designer** ikut mengunci pin & spek agar siap ke *wrapper* dan *flow* fisik |
| **W12 (29 Nov – 5 Des)** | Simulasi `PASS`, *lint* bersih, `.vcd`, *wrapper* `fpga/`, kompilasi *bitstream* & laporan *resource*/$F_{\max}$ | **Verification Engineer** & **Physical Designer** | **RTL Designer** membantu perbaikan logika RTL bila ditemukan *bug* atau kendala *timing* |
| **W13 (6–12 Des)** | Eksekusi LibreLane (DRC = 0, LVS *clean*, *timing met*), visualisasi KLayout, & analisis *log* | **Physical Designer** | **RTL Designer** & **Verification Engineer** membantu menelusuri jalur logika/sinyal dari laporan *timing* |
| **W14 (13–19 Des)** | Perbandingan FPGA vs. ASIC, penyusunan laporan ($\ge 30$ halaman) + *AI-use statement*, *slide* & demo | **Seluruh Tim (Berimbang)** | Masing-masing menulis bab/bagian teknis yang dipimpin dan saling melakukan *cross-check* |

---

## 3. Prinsip Kolaborasi Tim

* **Fleksibilitas & Saling Melapis:** Pembagian PIC tidak bersifat kaku—anggota tim dapat saling bertukar atau melapis bagian tertentu (misalnya *RTL + testbench*, *FPGA + dokumentasi awal*, atau *LibreLane + bedah log*), selama penanggung jawab setiap *issue* tercatat jelas di GitHub Projects.
* **Penguasaan Materi Saat Evaluasi:** Setiap anggota memastikan pemahaman penuh atas bagian teknis yang dipimpin agar siap menjawab pertanyaan maupun melakukan demo alur kerja saat presentasi akhir.
