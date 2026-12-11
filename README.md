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
├── docs/
│   ├── diagrams/
│   │   ├── .gitkeep
│   │   └── microwave_controller_core.png     # Visualisasi layout fisik GDSII di KLayout
│   ├── report/
│   │   ├── .gitkeep
│   │   ├── fpga_vs_asic_table.md             # Tabel perbandingan FPGA vs. ASIC
│   │   └── librelane_log_analysis.md         # Analisis log PPA, timing, DRC, dan LVS
│   ├── Panduan Setup Environment & LibreLane...  # Panduan setup environment & alur LibreLane
│   ├── architecture-and-fsm.md               # Dokumentasi arsitektur & FSM
│   ├── design-specification.md               # Spesifikasi desain sistem
│   ├── spec_baseline.md                      # Baseline spesifikasi proyek
│   └── team-roles-and-workflow.md            # Pembagian peran tim & alur kerja
├── fpga/
│   ├── reports/
│   │   └── .gitkeep                          # Direktori laporan sintesis/implementasi Vivado
│   ├── README.md                             # Panduan implementasi FPGA
│   ├── basys3.xdc                            # Pemetaan pin I/O & constraint clock Basys 3
│   ├── constraints_template.xdc              # Template constraint clock 25 MHz (40 ns)
│   └── vendor_wrapper.sv                     # Wrapper top-level khusus FPGA Basys 3
├── librelane/
│   ├── logs/
│   │   ├── .gitkeep
│   │   ├── drc.magic.rpt                     # Laporan signoff Magic DRC (0 error)
│   │   ├── lvs.netgen.rpt                    # Laporan signoff Netgen LVS (match uniquely)
│   │   └── metrics.csv                       # Metrik akhir PPA, timing, routing, & signoff
│   └── config.json                           # Konfigurasi aliran RTL-to-GDSII LibreLane
├── src/
│   └── microwave_controller_core.sv          # Modul inti RTL portabel (FSM, timer, PWM, interlock)
├── tb/
│   ├── README.md                             # Panduan verifikasi dan catatan hasil simulasi
│   ├── golden_model.py                       # Model acuan perilaku (golden model) Python
│   ├── tb_microwave_controller.sv            # Self-checking testbench SystemVerilog (11 skenario)
│   └── waveforms.vcd                         # Berkas gelombang (waveform) hasil simulasi
├── .gitignore
└── README.md
