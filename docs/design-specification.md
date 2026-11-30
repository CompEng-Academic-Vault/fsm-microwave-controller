# Spesifikasi Desain Awal — Digital Microwave Oven Controller

Dokumen ini mencatat spesifikasi teknis awal untuk modul inti (**`microwave_controller_core`**) pada proyek **Digital Microwave Oven Controller Berbasis FSM dengan Timer Hitung Mundur, PWM Power Control, dan Door Safety Interlock**.

> **Status Dokumen:** Draft Awal (W11) — Dijadwalkan untuk evaluasi dan finalisasi pada transisi **W12 ke W13 (4–6 Desember 2026)** sebelum proses *signoff* ASIC di LibreLane.

---

## 1. Parameter Utama Sistem

| Parameter | Nilai / Ketentuan | Catatan Teknis |
| :--- | :--- | :--- |
| **Target Clock** | `25 MHz` (Periode `40 ns`) | Dipilih untuk memberikan margin waktu (*slack*) yang aman pada tahap awal perancangan; dievaluasi kembali pada W12/W13. |
| **Prioritas PPA Awal** | **Area** & kemudahan *timing closure* | Menjaga ukuran desain tetap ringkas serta memastikan pemenuhan *setup/hold timing*, `DRC = 0`, dan `LVS clean` pada *open PDK*. |
| **Portabilitas Core** | Pure RTL (`src/`) | Bebas dari PLL, *pin mapping*, maupun *vendor primitive* agar portabel antara alur FPGA dan LibreLane. |
| **Arsitektur Kontrol** | FSM (`enum` $\ge 4$ *state*) + *Datapath* | Terdiri dari 5 *state*: `IDLE`, `READY_SET`, `COOKING`, `PAUSED`, dan `DONE`. |

---

## 2. Daftar Antarmuka I/O Inti (`microwave_controller_core`)

### 2.1 Sinyal Input

| Nama Sinyal | Lebar Bit | Keterangan Fungsi |
| :--- | :---: | :--- |
| `clk` | 1 bit | Sinyal detak (*clock*) utama sistem pada frekuensi `25 MHz`. |
| `rst` | 1 bit | Sinyal *reset* untuk mengembalikan seluruh *state* dan *counter* ke kondisi awal (`IDLE`). |
| `start_btn` | 1 bit | Tombol perintah untuk memulai proses pemanasan (`COOKING`) atau melanjutkan dari kondisi jeda (`PAUSED`). |
| `pause_btn` | 1 bit | Tombol perintah untuk menjeda operasi (`PAUSED`) atau membatalkan proses pemanasan. |
| `door_open` | 1 bit | Sinyal sensor pengaman pintu (*door safety interlock*: `1` = pintu terbuka, `0` = pintu tertutup). |
| `pwr_level` | 2 bit (`[1:0]`) | Pemilihan tingkat daya pemanas PWM: `00` = Off/Standby, `01` = Low, `10` = Medium, `11` = High. |

### 2.2 Sinyal Output

| Nama Sinyal | Lebar Bit | Keterangan Fungsi |
| :--- | :---: | :--- |
| `heat_pwm` | 1 bit | Keluaran sinyal modulasi lebar pulsa (PWM) untuk mengendalikan daya pemanas sesuai `pwr_level[1:0]`. |
| `turntable_en` | 1 bit | Sinyal kendali motor pemutar piringan (aktif tinggi saat *state* `COOKING`). |
| `done_led` | 1 bit | Sinyal indikator (LED/*buzzer*) yang aktif ketika waktu pemanasan selesai (`DONE`). |
| `state_out` | 3 bit (`[2:0]`) | Keluaran kode *state* FSM saat ini untuk kebutuhan pemantauan di *testbench* maupun indikator LED pada *wrapper* FPGA. |

---

## 3. Catatan Evaluasi Lanjutan (Transisi W12 – W13)

* **Evaluasi Frekuensi Clock:** Meninjau apakah target *clock* tetap dipertahankan pada `25 MHz` atau disesuaikan ke `50 MHz` berdasarkan hasil sintesis FPGA dan laporan *timing* awal.
* **Verifikasi Kecukupan Pin I/O:** Memastikan seluruh sinyal input/output di atas sudah mencakup kebutuhan antarmuka pada *wrapper* FPGA (`fpga/`) tanpa ada pin yang kurang maupun tidak terpakai.
* **Finalisasi Prioritas PPA:** Mengunci sudut pandang analisis *Power, Performance, Area* untuk digunakan sebagai acuan konsisten dalam pembacaan *log* LibreLane (Yosys, OpenSTA, OpenROAD) serta laporan akhir.
