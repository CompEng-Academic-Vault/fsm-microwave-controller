# Panduan Verifikasi (`tb/`) — Digital Microwave Oven Controller

Folder ini berisi **golden model** (`tb/golden_model.py`), **self-checking testbench** (`tb/tb_microwave_controller.sv`), dan artefak *waveform* (`tb/dump.vcd`) untuk memverifikasi kebenaran fungsional modul inti `src/microwave_controller_core.sv` sebelum lanjut ke sintesis FPGA dan alur **LibreLane (ASIC)**.

---

## 1. Struktur File Terkait

* `tb/golden_model.py` — Model referensi perilaku sistem (transisi 5 *state*, *timer*, PWM `heat_pwm`, `turntable_en`, `done_led`, dan *door safety interlock*).
* `tb/tb_microwave_controller.sv` — *Testbench* otomatis yang membangkitkan `clk` (`25 MHz` / periode `40 ns`) dan `rst`, menguji 11 skenario (`TC1`–`TC11`), mencetak `[PASS]` / `[FAIL]`, dan merekam *waveform* ke `dump.vcd`.
* `tb/dump.vcd` — File *waveform* hasil simulasi yang sudah lolos seluruh pengujian.
* `src/microwave_controller_core.sv` — Kode RTL *core* portabel yang diuji.

*(Catatan: Di dalam `tb/tb_microwave_controller.sv`, parameter `TICK_CYCLES` di-override menjadi `4` dan `DEFAULT_DURATION` menjadi `20` agar simulasi hitung mundur berjalan cepat tanpa harus menunggu `25_000_000` siklus clock per detik.)*

---

## 2. Status Verifikasi Terakhir

* **Simulator:** Icarus Verilog (`-Wall -g2012`) via EDA Playground
* **Hasil:** `SUMMARY: PASS=11 | FAIL=0`
* **Tautan EDA Playground:** `https://edaplayground.com/x/KUh_` *(ganti jika ada tautan terbaru)*

---

## 3. Langkah Menjalankan Simulasi

### A. Via EDA Playground (Utama)
1. Tempel isi `tb/tb_microwave_controller.sv` ke panel kiri (**testbench.sv**) dan `src/microwave_controller_core.sv` ke panel kanan (**design.sv**).
2. Di panel kiri **Tools & Simulators**, pilih **Icarus Verilog** dengan opsi kompilasi `-Wall -g2012`.
3. Centang **Open EPWave after run** (untuk melihat gelombang) dan **Download files after run** (untuk mengunduh `dump.vcd`).
4. Klik **Run** dan pastikan log menampilkan `SUMMARY: PASS=11 | FAIL=0`.

### B. Via Linux / WSL (Lokal)

1. **Jalankan Golden Model (Python):**
   ```bash
   python3 tb/golden_model.py
   ```
2. **Jalankan Pengecekan Lint (Verilator):**
   ```bash
   verilator --lint-only -Wall src/microwave_controller_core.sv
   ```
3. **Kompilasi & Jalankan Testbench (`iverilog` + `vvp`):**
   ```bash
   iverilog -g2012 -o tb/sim.vvp src/microwave_controller_core.sv tb/tb_microwave_controller.sv
   vvp tb/sim.vvp
   ```
4. **Lihat Waveform di GTKWave:**
   ```bash
   gtkwave dump.vcd &
   ```
   *(Atau buka `tb/dump.vcd` untuk melihat hasil rekaman yang tersimpan di repositori.)*

---

## 4. Catatan Kerapian Git
* File `tb/dump.vcd` disimpan di repositori sebagai bukti verifikasi gelombang (Milestone W12).
* File *build* sementara seperti `tb/sim.vvp` atau `a.out` tidak perlu di-*commit* dan sebaiknya diabaikan di `.gitignore`.
