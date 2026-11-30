# Panduan Verifikasi (`tb/`) — Digital Microwave Oven Controller

Folder ini berisi **golden model** (`tb/golden_model.py`) dan **self-checking testbench** (`tb/tb_microwave_controller.sv`) untuk menguji kebenaran fungsional modul inti `src/microwave_controller_core.sv` sebelum lanjut ke sintesis FPGA dan alur **LibreLane (ASIC)**.

---

## 1. Struktur File Terkait

* `tb/golden_model.py` — Model referensi perilaku sistem (transisi 5 *state*, *timer*, PWM `heat_pwm`, `turntable_en`, `done_led`, dan *door safety interlock*).
* `tb/tb_microwave_controller.sv` — *Testbench* otomatis yang membangkitkan `clk` (`25 MHz` / periode `40 ns`) dan `rst`, menguji skenario utama, mencetak `[PASS]` / `[FAIL]`, dan merekam *waveform* ke `tb/microwave_controller.vcd`.
* `src/microwave_controller_core.sv` — Kode RTL *core* portabel yang diuji.

*(Catatan: Di dalam `tb/tb_microwave_controller.sv`, parameter `TICK_CYCLES` di-override ke nilai kecil—misalnya `4`—agar simulasi hitung mundur berjalan cepat tanpa harus menunggu `25_000_000` siklus clock per detik.)*

---

## 2. Langkah Menjalankan di Linux / WSL

### A. Jalankan Golden Model (Python)
Pastikan berada di direktori root repositori `fsm-microwave-controller`, lalu jalankan:

```bash
python3 tb/golden_model.py
```

### B. Jalankan Pengecekan Lint (Verilator)
Periksa potensi *warning* sintaksis/RTL (seperti *latch* tak disengaja, lebar bit terpotong, atau sinyal tak terhubung) pada `src/microwave_controller_core.sv`:

```bash
verilator --lint-only -Wall src/microwave_controller_core.sv
```

### C. Kompilasi & Jalankan Self-Checking Testbench (`iverilog` + `vvp`)
Kompilasi RTL dan *testbench* dengan standar SystemVerilog (`-g2012`), lalu jalankan simulasinya:

```bash
iverilog -g2012 -o tb/sim.vvp src/microwave_controller_core.sv tb/tb_microwave_controller.sv
vvp tb/sim.vvp
```

* Periksa keluaran terminal untuk memastikan setiap skenario mencetak `[PASS]` dan ringkasan akhir menunjukkan `FAIL=0`.
* Perintah `vvp` juga akan menghasilkan file *waveform* **`tb/microwave_controller.vcd`**.

### D. Lihat Waveform di GTKWave
Buka file `.vcd` untuk memeriksa perubahan sinyal `clk`, `rst`, `door_open`, `start_btn`, `pause_btn`, `pwr_level`, `heat_pwm`, `turntable_en`, `done_led`, dan `state_out` dari waktu ke waktu:

```bash
gtkwave tb/microwave_controller.vcd &
```

---

## 3. Catatan Kerapian Git
Jika menjalankan simulasi menghasilkan file *build* sementara seperti `tb/sim.vvp` atau `tb/microwave_controller.vcd`, pastikan file sementara tersebut diabaikan di `.gitignore` (atau dibersihkan sebelum *commit* akhir) agar repositori tetap rapi.
