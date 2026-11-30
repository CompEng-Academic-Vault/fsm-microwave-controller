# Digital Microwave Oven Controller Berbasis FSM dengan Timer Hitung Mundur, PWM Power Control, dan Door Safety Interlock

Repositori ini berisi perancangan, verifikasi fungsional, dan implementasi alur **FPGA hingga ASIC (LibreLane)** untuk tugas besar mata kuliah **Aplikasi Sistem Digital (ACK3DAB3)** — **Theme 06: Control & Actuation**.

---

## Ringkasan Spesifikasi Awal

| Parameter | Nilai / Keterangan |
| :--- | :--- |
| **Top RTL Core** | `src/microwave_controller_core.sv` (Portabel, tanpa vendor primitive/PLL/pin mapping) |
| **FPGA Wrapper** | `fpga/microwave_fpga_top.sv` |
| **Target Clock** | `25 MHz` *(periode 40 ns; dijadwalkan evaluasi pada transisi W12–W13)* |
| **Prioritas PPA Awal** | **Area** dan kemudahan *timing closure* (DRC = 0, LVS clean, setup/hold met) |
| **Arsitektur Kontrol** | Finite State Machine (FSM) dengan 5 *state* (`enum`) |

---

## Antarmuka I/O Inti (`microwave_controller_core`)

### Input
* `clk` — Sinyal *clock* utama sistem (`25 MHz`).
* `rst` — Sinyal *reset* sinkron/asinkron untuk mengembalikan sistem ke kondisi awal (`IDLE`).
* `start_btn` — Tombol untuk memulai atau melanjutkan proses pemanasan (`COOKING`).
* `pause_btn` — Tombol untuk menjeda (`PAUSED`) atau membatalkan operasi.
* `door_open` — Sensor pengaman pintu (*door safety interlock*: `1` = pintu terbuka, `0` = pintu tertutup).
* `pwr_level[1:0]` — Pemilihan tingkat daya pemanas berbasis PWM (`00`: Off/Standby, `01`: Low, `10`: Medium, `11`: High).

### Output
* `heat_pwm` — Sinyal modulasi lebar pulsa (PWM) untuk mengendalikan daya pemanas.
* `turntable_en` — Sinyal kendali motor pemutar piringan (*active* saat `COOKING`).
* `done_led` — Sinyal indikator bahwa proses pemanasan telah selesai (`DONE`).
* `state_out[2:0]` — Keluaran status *state* FSM saat ini untuk kebutuhan observasi/verifikasi.

---

## Struktur Direktori

```text
fsm-microwave-controller/
├── src/            # Kode RTL core portabel (SystemVerilog/Verilog)
├── tb/             # Golden model & self-checking testbench (.vcd waveform)
├── fpga/           # Wrapper khusus FPGA, timing/pin constraints, laporan Fmax & resource
├── librelane/      # Konfigurasi flow RTL-to-GDSII (Open PDK) & hasil log Yosys/OpenSTA/OpenROAD
└── docs/           # Spesifikasi sistem, diagram blok, state diagram FSM, dan laporan akhir
