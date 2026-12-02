# Digital Microwave Oven Controller Berbasis FSM dengan Timer Hitung Mundur, PWM Power Control, dan Door Safety Interlock

Repositori ini berisi perancangan, verifikasi fungsional, dan implementasi alur **FPGA hingga ASIC (LibreLane)** untuk tugas besar mata kuliah **Aplikasi Sistem Digital (ACK3DAB3)** — **Theme 06: Control & Actuation**.

---

## Ringkasan Spesifikasi Awal

| Parameter | Nilai / Keterangan |
| :--- | :--- |
| **Top RTL Core** | `src/microwave_controller_core.sv` (Portabel, tanpa vendor primitive/PLL/pin mapping) |
| **FPGA Wrapper** | `fpga/microwave_fpga_top.sv` (Acuan baseline: Xilinx Basys 3 / Vivado `LVCMOS33`) |
| **Target Clock** | `25 MHz` *(periode 40.000 ns; evaluasi lanjutan pada transisi W12–W13)* |
| **Prioritas PPA Awal** | **Area** dan kemudahan *timing closure* (`DRC = 0`, `LVS clean`, *setup/hold* terpenuhi) |
| **Arsitektur Kontrol** | Finite State Machine (FSM) dengan 5 *state* (`enum`) |

---

## Antarmuka I/O Inti (`microwave_controller_core`)

### Input
* `clk` — Sinyal *clock* utama sistem (`25 MHz`).
* `rst` — Sinyal *reset* untuk mengembalikan sistem ke kondisi awal (`IDLE`).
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

## Struktur Direktori & Fungsi Tiap Bagian

```text
fsm-microwave-controller/
├── src/
│   └── microwave_controller_core.sv   # Logika inti FSM, timer, PWM, dan door safety interlock (portabel)
├── tb/
│   ├── golden_model.py                # Model acuan perilaku sistem di Python
│   ├── tb_microwave_controller.sv     # Self-checking testbench (11 skenario uji: PASS=11 | FAIL=0)
│   ├── dump.vcd                       # Rekaman gelombang sinyal (waveform) hasil simulasi
│   └── README.md                      # Catatan verifikasi & hasil pengujian simulasi
├── fpga/
│   ├── microwave_fpga_top.sv          # Wrapper top-level khusus FPGA (sinkronisasi port & clock divider)
│   ├── constraints_template.xdc       # Template timing constraint (25 MHz / 40 ns) & kerangka pin
│   ├── basys3.xdc                     # Pemetaan pin & timing constraint baseline untuk Basys 3
│   ├── README.md                      # Panduan/catatan implementasi FPGA
│   └── reports/                       # [Kosong/siap diisi] Laporan resource (LUT/FF/I/O), Fmax & bukti demo
├── librelane/
│   ├── config.json                    # [Kosong/siap diisi] Konfigurasi flow RTL-to-GDSII (Open PDK)
│   └── logs/                          # [Kosong/siap diisi] Log & ringkasan Yosys, OpenSTA, OpenROAD, DRC/LVS
└── docs/
    ├── diagrams/                      # [Kosong/siap diisi] Diagram blok, state diagram FSM & tabel antarmuka
    └── report/                        # [Kosong/siap diisi] Draf/laporan akhir (min. 30 hal) & perbandingan FPGA vs ASIC
