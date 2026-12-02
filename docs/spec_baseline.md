# Spesifikasi Baseline Awal — Digital Microwave Oven Controller

Dokumen ini mencatat keputusan spesifikasi awal tim (Alya, Ichi, dan Shan) untuk tugas besar **ACK3DAB3 - Aplikasi Sistem Digital** (**Theme 06: Control & Actuation**). Keputusan ini bersifat **sementara sampai evaluasi akhir W12 / awal W13** (setelah hasil implementasi FPGA dan sebelum mengunci konfigurasi final LibreLane)[span_0](start_span)[span_0](end_span).

---

## 1. Target Clock
* **Frekuensi Target:** `25 MHz` (periode `40.000 ns`) sebagai *baseline* awal agar margin *timing* tetap terjaga[span_1](start_span)[span_1](end_span).
* **Evaluasi:** Akan ditinjau ulang setelah laporan *timing* FPGA keluar sebelum masuk ke *run* final LibreLane[span_2](start_span)[span_2](end_span).

---

## 2. Acuan Board, Software & Alasan Pemilihan
* **Baseline Board & Toolchain:** **Xilinx Basys 3** (Artix-7), **Vivado** (format *constraint* `.xdc`), dan standar I/O **`LVCMOS33`**.
* **Alasan Pemilihan:**
  * Repositori proyek sudah memiliki *template* *constraint* bergaya `.xdc` (`fpga/constraints_template.xdc`)[span_3](start_span)[span_3](end_span).
  * Basys 3 menyediakan sakelar geser (`sw`), tombol tekan (`btn`), dan LED (`led`) bawaan yang cocok untuk memetakan sinyal kontrol tanpa merakit rangkaian tambahan yang rumit.
  * Relevan dengan masalah proyek: fitur *door safety interlock* (sakelar pintu & tombol *start/pause*), pemilihan level daya PWM (2 sakelar `sw_pwr`), serta status sistem dan indikator pemanas/piringan dapat direpresentasikan secara jelas lewat LED.

---

## 3. Pin & Port I/O (14 Pin Acuan Baseline Basys 3)
Acuan pemetaan port dan pin merujuk pada `fpga/microwave_fpga_top.sv` dan `fpga/basys3.xdc` (`LVCMOS33`)[span_4](start_span)[span_4](end_span):

* **Clock & Reset (2 pin):** `board_clk` (terhubung ke `clk` inti), `board_rst` (terhubung ke `rst` inti)
* **Input Kontrol & Sensor (5 pin):**
  * `sw_door` (`door_open`)
  * `sw_pwr[1:0]` (`pwr_level[1:0]`: `00` off, `01` low, `10` medium, `11` high)
  * `btn_start` (`start_btn`)
  * `btn_pause` (`pause_btn`)
* **Output Indikator (7 pin):**
  * `led_heat` (`heat_pwm`)
  * `led_turntable` (`turntable_en`)
  * `led_done` (`done_led`)
  * `led_state[2:0]` (`state_out[2:0]`)

---

## 4. Prioritas PPA (Power, Performance, Area)
* **Prioritas Utama:** **Area** (efisiensi *resource*/sel) serta kemudahan *timing closure* pada target `25 MHz`[span_5](start_span)[span_5](end_span).
* **Kriteria Kelulusan Teknis:** `DRC = 0`, `LVS clean`, serta *setup/hold timing* terpenuhi pada target *clock*[span_6](start_span)[span_6](end_span).
