# Arsitektur Sistem & State Machine — Digital Microwave Oven Controller

Dokumen ini memuat perancangan arsitektur pemisahan *core* dan *wrapper*, diagram status FSM (`enum` 5 *state*), tabel transisi, serta tabel *interface* modul untuk proyek **Digital Microwave Oven Controller Berbasis FSM dengan Timer Hitung Mundur, PWM Power Control, dan Door Safety Interlock** (`fsm-microwave-controller`).

---

## 1. Block Diagram — Pemisahan *Core* vs. *Wrapper*

Arsitektur dipisah tegas antara **`microwave_fpga_top`** (`fpga/`) yang mengurus adaptasi perangkat keras papan (pembagi frekuensi/*clock enable*, sinkronisasi tombol, dan pemetaan pin) serta **`microwave_controller_core`** (`src/`) yang 100% portabel (murni logika RTL tanpa *vendor primitive*, PLL, maupun *pin mapping*) agar siap masuk ke alur **LibreLane (ASIC)** maupun **FPGA**.

```mermaid
flowchart LR
    subgraph FPGA_WRAPPER ["fpga/microwave_fpga_top (Vendor / Board Wrapper)"]
        direction LR
        BOARD_CLK["Board Oscillator / Clock"] --> CLK_DIV["Clock Divider / Enable<br/>(Adaptasi ke 25 MHz / Tick)"]
        BOARD_BTN["Board Switches & Buttons"] --> SYNC["Input Synchronizer / Debouncer"]

        subgraph CORE ["src/microwave_controller_core (Portable RTL Core)"]
            direction TB
            FSM["FSM Control Unit<br/>(5 States: enum)"]
            TIMER["Countdown Timer<br/>(Datapath)"]
            PWM["PWM Generator<br/>(Power Control)"]

            FSM -->|"load_en, count_en, clr_en"| TIMER
            TIMER -->|"timer_zero"| FSM
            FSM -->|"heat_en"| PWM
        end

        CLK_DIV -->|"clk (25 MHz)"| CORE
        SYNC -->|"rst, start_btn, pause_btn,<br/>door_open, pwr_level[1:0]"| CORE
        CORE -->|"heat_pwm, turntable_en,<br/>done_led, state_out[2:0]"| PIN_MAP["FPGA Pin Mapping<br/>(LEDs / 7-Segment / IO)"]
    end
```

### Partisi *Datapath*–*Control* di dalam `microwave_controller_core`
* **FSM Control Unit:** Mengatur transisi antar-5 *state* (`IDLE`, `READY_SET`, `COOKING`, `PAUSED`, `DONE`) dan menghasilkan sinyal kendali ke *datapath* serta keluaran status.
* **Countdown Timer:** Menyimpan nilai durasi pemanasan dan menghitung mundur saat menerima sinyal `count_en` dari FSM; mengirim sinyal `timer_zero` saat waktu habis.
* **PWM Generator:** Menghasilkan sinyal `heat_pwm` dengan *duty cycle* sesuai `pwr_level[1:0]` hanya ketika menerima izin aktif (`heat_en`) dari FSM dan pintu dalam kondisi tertutup (`door_open == 0`).

---

## 2. State Diagram FSM — 5 *State*

Menggunakan tipe `enum` dengan 5 *state* (`IDLE`, `READY_SET`, `COOKING`, `PAUSED`, `DONE`) serta aturan keselamatan pintu (*door safety interlock*) yang memprioritaskan jeda dan pemutusan daya pemanas seketika ketika `door_open == 1`.

```mermaid
stateDiagram-v2
    [*] --> IDLE : rst = 1

    IDLE --> READY_SET : pwr_level != 2'b00\n(Daya/waktu disetel)
    IDLE --> IDLE : pwr_level == 2'b00

    READY_SET --> COOKING : start_btn = 1 && door_open = 0
    READY_SET --> IDLE : pause_btn = 1\n(Batal / Reset pengaturan)
    READY_SET --> READY_SET : Lainnya (atau door_open = 1)

    COOKING --> PAUSED : door_open = 1 || pause_btn = 1\n(Safety interlock / Jeda)
    COOKING --> DONE : timer_zero = 1 && door_open = 0
    COOKING --> COOKING : timer_zero = 0 && door_open = 0 && pause_btn = 0

    PAUSED --> COOKING : start_btn = 1 && door_open = 0
    PAUSED --> IDLE : pause_btn = 1\n(Batalkan masak)
    PAUSED --> PAUSED : Lainnya (atau door_open = 1)

    DONE --> IDLE : pause_btn = 1 || door_open = 1 || done_ack\n(Selesai / kembali siap)
    DONE --> DONE : Lainnya
```

---

## 3. Tabel Transisi *State* & Keluaran

| Current State (`state_out`) | Kondisi Input / Internal | Next State | `heat_en` (`heat_pwm`) | `turntable_en` | `done_led` | Aksi *Datapath* (`Timer`) |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| **`IDLE`** (`3'b000`) | `pwr_level == 2'b00` | **`IDLE`** | `0` | `0` | `0` | Reset / tahan timer di 0 |
| **`IDLE`** (`3'b000`) | `pwr_level != 2'b00` | **`READY_SET`** | `0` | `0` | `0` | Muat (*load*) durasi awal |
| **`READY_SET`** (`3'b001`) | `pause_btn == 1` | **`IDLE`** | `0` | `0` | `0` | Bersihkan timer (`clr_en`) |
| **`READY_SET`** (`3'b001`) | `start_btn == 1 && door_open == 0` | **`COOKING`** | `0` | `0` | `0` | Mulai hitung mundur |
| **`READY_SET`** (`3'b001`) | Kondisi lainnya (termasuk `door_open == 1`) | **`READY_SET`** | `0` | `0` | `0` | Tahan durasi siap masak |
| **`COOKING`** (`3'b010`) | `door_open == 1 \|\| pause_btn == 1` | **`PAUSED`** | `0` *(Langsung mati)* | `0` | `0` | Tahan sisa waktu timer |
| **`COOKING`** (`3'b010`) | `timer_zero == 1 && door_open == 0` | **`DONE`** | `0` | `0` | `0` | Timer berhenti di 0 |
| **`COOKING`** (`3'b010`) | `timer_zero == 0 && door_open == 0 && pause_btn == 0` | **`COOKING`** | `1` *(PWM aktif)* | `1` | `0` | Decrement timer (`count_en`) |
| **`PAUSED`** (`3'b011`) | `pause_btn == 1` | **`IDLE`** | `0` | `0` | `0` | Bersihkan sisa waktu (`clr_en`) |
| **`PAUSED`** (`3'b011`) | `start_btn == 1 && door_open == 0` | **`COOKING`** | `0` | `0` | `0` | Lanjutkan hitung mundur |
| **`PAUSED`** (`3'b011`) | Kondisi lainnya (termasuk `door_open == 1`) | **`PAUSED`** | `0` | `0` | `0` | Tahan sisa waktu timer |
| **`DONE`** (`3'b100`) | `pause_btn == 1 \|\| door_open == 1 \|\| done_ack` | **`IDLE`** | `0` | `0` | `1` | Reset timer ke 0 |
| **`DONE`** (`3'b100`) | Kondisi lainnya | **`DONE`** | `0` | `0` | `1` | Timer tetap 0, indikator aktif |

> **Catatan:** Sinyal `rst = 1` dari *state* mana pun akan langsung mengembalikan *state* ke `IDLE` (`3'b000`) dan mematikan seluruh aktuator.

---

## 4. Tabel *Interface* Modul

### 4.1 Modul Inti: `microwave_controller_core` (`src/microwave_controller_core.sv`)

| Nama Sinyal | Arah | Lebar Bit | Tipe / Encoding | Deskripsi Fungsi |
| :--- | :---: | :---: | :--- | :--- |
| `clk` | `input` | 1 | `logic` | *Clock* utama sistem (`25 MHz`). |
| `rst` | `input` | 1 | `logic` | *Reset* aktif tinggi untuk menginisialisasi FSM dan *datapath* ke `IDLE`. |
| `start_btn` | `input` | 1 | `logic` | Pemicu mulai (`READY_SET` -> `COOKING`) atau lanjut (`PAUSED` -> `COOKING`). |
| `pause_btn` | `input` | 1 | `logic` | Pemicu jeda (`COOKING` -> `PAUSED`) atau batal (`READY_SET`/`PAUSED`/`DONE` -> `IDLE`). |
| `door_open` | `input` | 1 | `logic` | Sensor keselamatan pintu (`1` = terbuka, `0` = tertutup). Mencegah start dan memaksa jeda saat masak. |
| `pwr_level` | `input` | 2 | `logic [1:0]` | Level daya PWM: `00` = Off (0%), `01` = Low (25%), `10` = Med (50%), `11` = High (100%). |
| `heat_pwm` | `output` | 1 | `logic` | Keluaran sinyal PWM pemanas; hanya aktif pada *state* `COOKING` saat `door_open == 0`. |
| `turntable_en` | `output` | 1 | `logic` | Kendali motor pemutar piringan; bernilai `1` hanya saat *state* `COOKING`. |
| `done_led` | `output` | 1 | `logic` | Indikator selesai memasak; bernilai `1` saat berada pada *state* `DONE`. |
| `state_out` | `output` | 3 | `logic [2:0]` | Representasi biner *state* aktif (`000`: IDLE, `001`: READY_SET, `010`: COOKING, `011`: PAUSED, `100`: DONE). |

### 4.2 Modul Pembungkus: `microwave_fpga_top` (`fpga/microwave_fpga_top.sv`)

| Nama Sinyal | Arah | Lebar Bit | Deskripsi Fungsi |
| :--- | :---: | :---: | :--- |
| `board_clk` | `input` | 1 | *Clock* bawaan papan FPGA (disesuaikan ke *domain* `25 MHz` / *clock enable* di dalam *wrapper*). |
| `board_rst` | `input` | 1 | Tombol/sakelar *reset* fisik pada papan FPGA. |
| `sw_door` | `input` | 1 | Sakelar geser (*slide switch*) FPGA untuk mensimulasikan status pintu terbuka/tertutup. |
| `sw_pwr` | `input` | 2 | Dua sakelar geser FPGA untuk memilih level daya pemanas (`pwr_level[1:0]`). |
| `btn_start` | `input` | 1 | *Push button* fisik untuk memulai/melanjutkan pemanasan. |
| `btn_pause` | `input` | 1 | *Push button* fisik untuk menjeda/membatalkan proses. |
| `led_heat` | `output` | 1 | LED indikator keluaran `heat_pwm`. |
| `led_turntable` | `output` | 1 | LED indikator putaran piringan (`turntable_en`). |
| `led_done` | `output` | 1 | LED indikator proses selesai (`done_led`). |
| `led_state` | `output` | 3 | Tiga buah LED untuk menampilkan kode `state_out[2:0]`. |
