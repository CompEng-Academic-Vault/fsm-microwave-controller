# Analisis Log LibreLane – Digital Microwave Oven Controller

**Nama desain:** `microwave_controller_core`  
**PDK:** Sky130A  
**Standard Cell Library:** `sky130_fd_sc_hd`  
**Target clock:** 25 MHz  
**Periode clock:** 40 ns  
**Sumber analisis:** `metrics.csv`, `drc.magic.rpt`, dan `lvs.netgen.rpt`

---

## 1. Ringkasan Hasil Implementasi

Berdasarkan ketiga file hasil LibreLane, implementasi fisik `microwave_controller_core` telah berhasil mencapai tahap akhir dengan hasil DRC dan LVS yang bersih. Timing setup dan hold juga memenuhi batas karena tidak ditemukan pelanggaran setup maupun hold. Namun, masih terdapat 11 pelanggaran max-slew pada satu corner, sehingga hasil implementasi belum sepenuhnya bebas dari seluruh pelanggaran desain.

| Parameter | Hasil | Keterangan |
|---|---:|---|
| Target frekuensi clock | 25 MHz | Target desain |
| Periode clock | 40 ns | Target desain |
| Setup slack terburuk | 20,2593 ns | Corner `max_ss_100C_1v60` |
| Hold slack terburuk | 0,1073 ns | Corner `min_ff_n40C_1v95` |
| Setup TNS | 0 ns | Tidak ada pelanggaran setup |
| Hold TNS | 0 ns | Tidak ada pelanggaran hold |
| Setup violation count | 0 | Memenuhi |
| Hold violation count | 0 | Memenuhi |
| Max-slew violation count | 11 | Hanya pada corner `max_ss_100C_1v60` |
| Max-fanout violation count | 0 | Memenuhi |
| Max-capacitance violation count | 0 | Memenuhi |
| Luas die | 5.914,14 µm² | 71,73 × 82,45 µm |
| Luas core | 3.605,96 µm² | 60,26 × 59,84 µm |
| Utilisasi | 69,7085% | Berdasarkan metrik utilisasi |
| Jumlah instance fisik | 616 | Termasuk sel fisik dan sel perbaikan timing |
| Jumlah standard cell | 269 | Termasuk tap cell |
| Jumlah flip-flop | 35 | `sky130_fd_sc_hd__dfxtp_2` |
| Panjang routing akhir | 3.458 µm | `route__wirelength` |
| Total daya | 0,000101909 W | Sekitar 0,1019 mW |
| Magic DRC | 0 error | Bersih |
| KLayout DRC | 0 error | Bersih |
| Routing DRC | 0 error | Bersih |
| LVS | Match uniquely | 225 devices dan 230 nets |
| Antenna violation | 0 | Tidak ditemukan |

**Catatan:** Nilai setup dan hold slack di atas menggunakan metrik `timing__setup__ws` dan `timing__hold__ws`. Sementara itu, metrik `timing__setup__wns` dan `timing__hold__wns` bernilai 0 karena tidak terdapat pelanggaran timing. Nilai worst slack positif menunjukkan jarak terhadap batas pelanggaran.

## 2. Yosys Synthesis

### 2.1 Jumlah sel dan flip-flop

File `metrics.csv` tidak menyediakan laporan rinci hasil Yosys synthesis, seperti jumlah sel sebelum implementasi fisik, daftar sel hasil teknologi pemetaan, maupun luas area sintesis sebelum proses placement dan timing repair.

Meskipun demikian, beberapa informasi mengenai sel yang digunakan dapat diperoleh dari metrik implementasi fisik dan bagian *Subcircuit summary* pada `lvs.netgen.rpt`.

Berdasarkan `metrics.csv`, diperoleh informasi berikut:

| Kategori sel | Jumlah | Luas sel (µm²) |
|---|---:|---:|
| Sequential cell | 35 | 744,464 |
| Multi-input combinational cell | 123 | 1.067,27 |
| Inverter | 8 | 30,0288 |
| Timing repair buffer | 49 | 479,21 |
| Clock buffer | 6 | 132,627 |
| Tap cell | 48 | 60,0576 |
| Fill cell | 347 | 1.092,30 |

Jumlah keseluruhan instance fisik adalah 616, sedangkan jumlah standard cell yang tercatat adalah 269. Fill cell dan tap cell merupakan sel fisik pendukung, sehingga tidak seluruh instance dapat dianggap sebagai gerbang logika fungsional.

Dari laporan LVS, jenis flip-flop yang teridentifikasi adalah:

`sky130_fd_sc_hd__dfxtp_2` sebanyak 35 buah.

Dengan demikian, desain menggunakan 35 elemen penyimpan data. Luas sequential cell yang tercatat pada metrik adalah 744,464 µm².

### 2.2 Inventaris tipe sel dari laporan LVS

Tabel berikut merupakan inventaris tipe sel pada netlist hasil implementasi fisik yang tercantum dalam `lvs.netgen.rpt`. Data ini bukan pengganti laporan Yosys synthesis karena sudah mencakup sel yang ditambahkan selama implementasi fisik.

| Tipe sel | Jumlah | Tipe sel | Jumlah |
|---|---:|---|---:|
| `dfxtp_2` | 35 | `nor2_2` | 16 |
| `inv_2` | 8 | `o21ai_2` | 13 |
| `and4_2` | 6 | `and3_2` | 10 |
| `a21oi_2` | 8 | `and3b_2` | 8 |
| `dlygate4sd3_1` | 33 | `clkdlybuf4s25_1` | 14 |
| `clkbuf_4` | 1 | `clkbuf_16` | 5 |
| `and2_2` | 6 | `o21a_2` | 5 |
| `a31o_2` | 3 | `nand2_2` | 5 |
| `nand3_2` | 2 | `o211a_2` | 4 |
| `a21o_2` | 6 | `or2_2` | 2 |
| `and2b_2` | 3 | `or4b_2` | 3 |
| `or3_2` | 4 | `or4_2` | 1 |
| `buf_1` | 1 | `buf_2` | 1 |
| `a21boi_2` | 1 | `a21bo_2` | 1 |
| `mux2_1` | 1 | `a211oi_2` | 1 |
| `o31ai_2` | 1 | `a211o_2` | 1 |
| `nor3_2` | 1 | `nand2b_2` | 1 |
| `or3b_2` | 2 | `a311o_2` | 1 |
| `o41a_2` | 1 | `and4bb_2` | 1 |
| `o31a_2` | 1 | `o221a_2` | 1 |
| `nand4b_2` | 1 | `or4bb_2` | 1 |
| `nor3b_2` | 1 | `fill_1` | 60 |
| `fill_2` | 48 | `decap_3` | 239 |
| `tapvpwrvgnd_1` | 48 | | |

**Catatan inventaris:** Angka pada tabel mengikuti jumlah yang ditampilkan dalam ringkasan Netgen. Sel fisik seperti `fill`, `decap`, dan `tap` tidak termasuk logika fungsional utama. Netgen juga melakukan penggabungan beberapa kelompok sel paralel saat menyusun ringkasan, sehingga jumlah *devices* pada hasil LVS tidak sama dengan jumlah seluruh instance fisik.

### 2.3 Analisis bagian RTL yang menghasilkan sel paling banyak

**Jumlah sel per bagian RTL: [tidak tercantum di file log/metrik].**

File yang dianalisis tidak memuat pemetaan langsung antara bagian RTL dan sel hasil sintesis. Oleh karena itu, belum dapat dipastikan secara kuantitatif apakah bagian FSM, penghitung waktu, PWM, atau logika keselamatan pintu menghasilkan sel paling banyak.

Berdasarkan jenis sel yang tersedia, desain memiliki 35 flip-flop dan 123 multi-input combinational cell. Hal ini menunjukkan bahwa implementasi membutuhkan elemen penyimpan serta logika kombinasi untuk pengendalian sistem.

Pada desain microwave controller, bagian penghitung waktu dan pembanding nilai counter merupakan kandidat bagian yang membutuhkan cukup banyak logika kombinasi karena melibatkan operasi pencacahan, pembandingan, dan pengendalian kondisi. Akan tetapi, untuk memastikan bagian RTL yang paling dominan, diperlukan laporan Yosys seperti `stat` atau laporan pemetaan sel yang menampilkan hubungan antara proses sintesis dan modul RTL.

## 3. OpenSTA – Analisis Timing Pre-Route dan Post-Route

### 3.1 Setup dan hold timing

Berdasarkan `metrics.csv`, nilai slack terburuk pada hasil implementasi adalah sebagai berikut:

| Parameter | Nilai | Corner |
|---|---:|---|
| Setup slack | 20,259318 ns | `max_ss_100C_1v60` |
| Hold slack | 0,107341 ns | `min_ff_n40C_1v95` |
| Setup TNS | 0 ns | Hasil akhir |
| Hold TNS | 0 ns | Hasil akhir |
| Setup violation | 0 | Hasil akhir |
| Hold violation | 0 | Hasil akhir |

Setup slack menunjukkan selisih waktu yang masih tersedia sebelum data harus memenuhi kebutuhan waktu setup. Nilai setup slack sebesar 20,259318 ns menunjukkan bahwa desain masih memiliki margin timing yang positif terhadap target periode clock 40 ns.

Sementara itu, hold slack sebesar 0,107341 ns juga masih positif. Nilainya lebih kecil dibandingkan setup slack, sehingga margin hold merupakan bagian timing yang lebih dekat dengan batas pelanggaran.

Nilai TNS setup dan hold sama-sama 0 ns. Hal ini menunjukkan tidak terdapat akumulasi pelanggaran setup maupun hold pada hasil akhir.

### 3.2 Perbandingan kondisi timing antar-corner

Metrik menunjukkan bahwa nilai slack berbeda bergantung pada kondisi proses, tegangan, dan temperatur atau *process-voltage-temperature (PVT) corner*.

| Corner | Setup slack (ns) | Hold slack (ns) | Max-slew violation |
|---|---:|---:|---:|
| `nom_tt_025C_1v80` | 22,049662 | 0,319277 | 0 |
| `nom_ss_100C_1v60` | 20,281249 | 0,858389 | 0 |
| `nom_ff_n40C_1v95` | 22,695880 | 0,109009 | 0 |
| `min_tt_025C_1v80` | 22,060338 | 0,315639 | 0 |
| `min_ss_100C_1v60` | 20,301999 | 0,851954 | 0 |
| `min_ff_n40C_1v95` | 22,703461 | 0,107341 | 0 |
| `max_tt_025C_1v80` | 22,037822 | 0,323676 | 0 |
| `max_ss_100C_1v60` | 20,259318 | 0,866243 | 11 |
| `max_ff_n40C_1v95` | 22,687538 | 0,110397 | 0 |

Nilai slack pada tabel merupakan nilai *worst slack* yang tersedia pada setiap corner. Pelanggaran max-slew hanya muncul pada corner `max_ss_100C_1v60`, sedangkan corner lainnya tidak menunjukkan pelanggaran tersebut.

### 3.3 Karakteristik critical path dan estimasi frekuensi maksimum

Nama sel standar, nama net, titik awal, dan titik akhir *critical path*: **[tidak tercantum di file log/metrik]**.

File `metrics.csv` hanya menyediakan nilai slack agregat. Tidak tersedia laporan detail jalur timing yang memperlihatkan urutan sel dan net pada jalur kritis. Karena itu, sel dan net pembentuk critical path tidak dapat disebutkan secara pasti berdasarkan ketiga lampiran.

Sebagai pendekatan sederhana, apabila setup slack dikurangkan langsung dari periode clock, diperoleh:

\[
T_{perkiraan}=40-20{,}259318
\]

\[
T_{perkiraan}\approx19{,}740682\text{ ns}
\]

Estimasi frekuensi berdasarkan pendekatan tersebut:

\[
f_{perkiraan}=\frac{1}{19{,}740682\times10^{-9}}
\]

\[
f_{perkiraan}\approx50{,}66\text{ MHz}
\]

Nilai 50,66 MHz merupakan **estimasi matematis berdasarkan slack**, bukan hasil pengukuran atau laporan resmi frekuensi maksimum dari OpenSTA. Nilai tersebut tidak boleh dianggap sebagai jaminan bahwa desain telah lolos seluruh pemeriksaan timing pada frekuensi tersebut karena perhitungan ini tidak menggantikan analisis ulang dengan constraint clock yang sesuai.

Dengan target clock 25 MHz, hasil setup slack positif menunjukkan bahwa desain memenuhi target periode clock berdasarkan metrik yang tersedia.

### 3.4 Catatan max-slew

Metrik menunjukkan:

- Jumlah max-slew violation keseluruhan: 11.
- Corner yang mengalami pelanggaran: `max_ss_100C_1v60`.
- Corner lainnya: 0 pelanggaran.
- Max-fanout violation: 0.
- Max-capacitance violation: 0.

Hal tersebut menunjukkan bahwa meskipun setup dan hold memenuhi batas, masih terdapat masalah pada transisi sinyal atau *slew* di kondisi slow-slow dengan temperatur 100°C dan tegangan 1,60 V.

Nilai slew setiap pin dan nama net yang mengalami pelanggaran: **[tidak tercantum di tiga file yang dianalisis]**. Untuk mengetahui penyebab secara spesifik, diperlukan laporan pemeriksaan timing seperti `checks.rpt` dan laporan detail max-slew dari corner terkait.

## 4. OpenROAD – Floorplan dan Placement

### 4.1 Dimensi die dan core

Berdasarkan `metrics.csv`, ukuran die dan core diperoleh dari bounding box desain.

| Parameter | Koordinat bounding box (µm) | Dimensi (µm) | Luas (µm²) |
|---|---|---|---:|
| Die | 0,00; 0,00 sampai 71,73; 82,45 | 71,73 × 82,45 | 5.914,14 |
| Core | 5,52; 10,88 sampai 65,78; 70,72 | 60,26 × 59,84 | 3.605,96 |

Luas core lebih kecil daripada luas die karena area die juga mencakup ruang di luar core. Area tersebut diperlukan untuk kebutuhan fisik desain, termasuk batas desain dan ruang pendukung implementasi.

### 4.2 Utilisasi dan kepadatan sel

Nilai utilisasi yang tercatat pada `metrics.csv` adalah:

\[
Utilisasi=0{,}697085\times100\%
\]

\[
Utilisasi=69{,}7085\%
\]

Dengan demikian, sekitar 69,71% area core digunakan oleh sel berdasarkan definisi utilisasi yang diterapkan pada flow.

Nilai *cell density* sebagai metrik tersendiri: **[tidak tercantum di file log/metrik]**.

Namun, utilisasi sebesar 69,71% dapat digunakan sebagai indikator kepadatan penempatan sel. Nilai ini menunjukkan bahwa area core cukup banyak terisi oleh sel, tetapi masih terdapat ruang untuk kebutuhan fisik dan routing.

### 4.3 Analisis penentu ukuran area

Berdasarkan metrik, desain memiliki:

- Luas standard cell: 2.513,66 µm².
- Luas fill cell: 1.092,30 µm².
- Jumlah macro: 0.
- Jumlah pad cell: 0.
- Jumlah I/O: 13.
- Luas core: 3.605,96 µm².

Tidak adanya macro menunjukkan bahwa ukuran area tidak didominasi oleh blok memori atau komponen makro berukuran besar. Desain lebih banyak tersusun atas standard cell, buffer, serta sel pendukung fisik.

Dengan demikian, ukuran area core terutama dipengaruhi oleh kebutuhan penempatan sel logika dan sel pendukung implementasi. Routing juga membutuhkan ruang fisik, tetapi kontribusi routing terhadap luas core secara terpisah **[tidak tercantum di file log/metrik]**.

## 5. OpenROAD – Analisis Power

### 5.1 Rincian konsumsi daya

Metrik daya pada `metrics.csv` adalah sebagai berikut:

| Komponen daya | Nilai (W) | Nilai (mW) |
|---|---:|---:|
| Internal power | 0,00007642335 | 0,07642335 |
| Switching power | 0,00002548102 | 0,02548102 |
| Leakage power | 0,00000000429315 | 0,00000429315 |
| **Total power** | **0,00010190866** | **0,10190866** |

Total daya dihitung sebagai penjumlahan internal, switching, dan leakage power:

\[
P_{total}=P_{internal}+P_{switching}+P_{leakage}
\]

\[
P_{total}=0{,}00007642335+
0{,}00002548102+
0{,}00000000429315
\]

\[
P_{total}\approx0{,}00010190866\text{ W}
\]

Dengan demikian, total daya desain sekitar **0,1019 mW**.

### 5.2 Persentase kontribusi daya

Berdasarkan total daya, persentase kontribusi masing-masing komponen adalah:

| Komponen | Persentase |
|---|---:|
| Internal power | 74,99% |
| Switching power | 25,00% |
| Leakage power | 0,0042% |

Internal power menjadi komponen konsumsi daya terbesar, yaitu sekitar 74,99% dari total daya. Switching power menyumbang sekitar 25,00%, sedangkan leakage power sangat kecil.

### 5.3 Analisis komponen yang mendominasi daya

Internal power yang dominan menunjukkan bahwa konsumsi daya yang berasal dari aktivitas internal sel merupakan bagian terbesar dari estimasi daya desain. Switching power berasal dari perubahan logika dan pengisian atau pengosongan kapasitansi pada jaringan sinyal.

Sementara itu, leakage power sangat kecil dibandingkan kedua komponen lainnya. Hal tersebut menunjukkan bahwa kontribusi kebocoran daya statis relatif rendah pada hasil estimasi ini.

Blok RTL atau kelompok sel yang paling banyak mengonsumsi daya: **[tidak tercantum di file log/metrik]**.

Metrik hanya memberikan total daya berdasarkan kategori internal, switching, dan leakage. Tidak terdapat rincian konsumsi daya per modul, per jenis sel, atau per net. Oleh karena itu, belum dapat dipastikan apakah FSM, counter, PWM, atau blok lainnya merupakan penyumbang daya terbesar.

## 6. Routing dan Signoff

### 6.1 Hasil routing dan panjang kabel

Berdasarkan `metrics.csv`, hasil routing menunjukkan nilai berikut:

| Parameter routing | Nilai |
|---|---:|
| Estimated wirelength | 3.218,45 µm |
| Global-route wirelength | 6.168 µm |
| Detailed-route wirelength | 3.458 µm |
| Jumlah net | 227 |
| Jumlah net khusus (*special net*) | 2 |
| Jumlah via hasil global routing | 1.463 |
| Jumlah via hasil routing akhir | 1.415 |
| Jumlah routing DRC akhir | 0 |
| Disconnected pin | 0 |
| Critical disconnected pin | 0 |

Panjang kabel hasil detailed routing yang tercatat adalah 3.458 µm. Nilai ini merupakan hasil routing akhir dan berbeda dari nilai estimated wirelength maupun global-route wirelength karena ketiganya berasal dari tahapan routing yang berbeda.

Pada proses detailed routing, jumlah pelanggaran DRC berubah selama iterasi:

| Iterasi | Routing DRC |
|---|---:|
| Iterasi 0 | 23 |
| Iterasi 1 | 4 |
| Iterasi 2 | 5 |
| Iterasi 3 | 0 |

Pada iterasi akhir, routing DRC berhasil mencapai 0. Hal ini menunjukkan bahwa proses detailed routing berhasil memperbaiki pelanggaran yang terdeteksi selama iterasi.

### 6.2 Hasil Magic DRC

Berdasarkan file `drc.magic.rpt`, hasil pemeriksaan DRC adalah:

```text
microwave_controller_core
----------------------------------------
[INFO] COUNT: 0
[INFO] Should be divided by 3 or 4
```

Nilai `COUNT: 0` menunjukkan tidak ditemukan pelanggaran DRC pada hasil pemeriksaan Magic.

Selain itu, `metrics.csv` juga mencatat:

- `magic__drc_error__count = 0`
- `klayout__drc_error__count = 0`
- `route__drc_errors = 0`

Dengan demikian, hasil pemeriksaan Magic DRC, KLayout DRC, dan routing DRC sama-sama menunjukkan 0 error.

Catatan `Should be divided by 3 or 4` merupakan teks tambahan yang tercantum dalam laporan. Nilai jumlah error tetap 0.

### 6.3 Hasil LVS

Berdasarkan `lvs.netgen.rpt`, bagian akhir laporan menunjukkan:

```text
Number of devices: 225
Number of nets: 230

Netlists match uniquely.

Final result: Circuits match uniquely.
```

Hasil tersebut menunjukkan bahwa netlist layout dan netlist pembanding berhasil dicocokkan secara unik oleh Netgen.

Ringkasan metrik LVS dari `metrics.csv`:

| Parameter | Nilai |
|---|---:|
| Device difference count | 0 |
| Net difference count | 0 |
| Property fail count | 0 |
| LVS error count | 0 |
| Unmatched device count | 0 |
| Unmatched net count | 0 |
| Unmatched pin count | 0 |
| Jumlah devices pada laporan Netgen | 225 |
| Jumlah nets pada laporan Netgen | 230 |

Dengan tidak adanya perbedaan device, net, property, maupun pin, hasil LVS dapat dinyatakan **lulus (clean)**.

Laporan Netgen juga menampilkan sejumlah pesan `disconnected node` saat membandingkan model sel standar, misalnya pada sel fill dan gerbang logika. Pesan tersebut muncul dalam bagian pemeriksaan kesetaraan model sel. Pesan tersebut tidak boleh langsung dianggap sebagai kegagalan LVS karena hasil akhir Netgen tetap menyatakan `Circuits match uniquely` dan metrik unmatched device, net, serta pin semuanya 0.

### 6.4 Hasil antenna check

Metrik antenna pada `metrics.csv` menunjukkan:

| Parameter | Nilai |
|---|---:|
| Antenna violating nets | 0 |
| Antenna violating pins | 0 |
| Antenna violation count | 0 |
| Antenna diodes count | 0 |

Dengan demikian, tidak ditemukan pelanggaran antenna pada hasil implementasi fisik.

### 6.5 Analisis kebersihan layout dan catatan pelanggaran

Secara umum, hasil layout telah memenuhi pemeriksaan fisik utama:

1. Magic DRC menunjukkan 0 error.
2. KLayout DRC menunjukkan 0 error.
3. Routing DRC menunjukkan 0 error.
4. LVS menunjukkan kedua netlist cocok secara unik.
5. Tidak terdapat unmatched device, net, maupun pin.
6. Tidak terdapat antenna violation.
7. Tidak terdapat disconnected pin maupun critical disconnected pin menurut metrik.

Namun, terdapat dua catatan yang perlu diperhatikan.

**Pertama, max-slew violation sebanyak 11.**

Pelanggaran ini hanya muncul pada corner `max_ss_100C_1v60`. Sementara itu, max-fanout dan max-capacitance violation bernilai 0. Dengan demikian, masalah yang masih tersisa berkaitan dengan batas transisi sinyal, bukan pelanggaran fanout atau kapasitansi menurut metrik akhir.

Nama net, nama pin, dan nilai slew masing-masing pelanggaran: **[tidak tercantum di tiga file yang dianalisis]**. Untuk menentukan asal pelanggaran secara lebih spesifik, diperlukan laporan `checks.rpt` atau laporan STA detail dari corner tersebut.

**Kedua, terdapat dua floating nets.**

`metrics.csv` mencatat:

- `timing__drv__floating__nets = 2`
- `timing__drv__floating__pins = 0`

Walaupun terdapat dua floating nets, jumlah disconnected pin dan critical disconnected pin pada metrik adalah 0, dan LVS tetap berhasil. Nama serta penyebab kedua floating nets tersebut **[tidak tercantum di file log/metrik]**, sehingga perlu pemeriksaan tambahan terhadap laporan OpenROAD terkait.

Dengan demikian, layout dapat dinyatakan bersih dari pelanggaran DRC, LVS, dan antenna, tetapi masih memiliki catatan max-slew dan floating nets yang perlu dievaluasi sebelum menyatakan seluruh pemeriksaan signoff bebas masalah.

## 7. Kesimpulan Analisis LibreLane

Berdasarkan hasil analisis `metrics.csv`, `drc.magic.rpt`, dan `lvs.netgen.rpt`, implementasi `microwave_controller_core` menggunakan PDK Sky130A berhasil melewati tahapan utama implementasi fisik hingga pemeriksaan akhir.

Dari sisi timing, desain memenuhi target clock 25 MHz dengan periode 40 ns. Setup slack terburuk sebesar 20,259318 ns dan hold slack terburuk sebesar 0,107341 ns. Nilai TNS setup dan hold sama-sama 0 ns, sehingga tidak terdapat pelanggaran setup maupun hold.

Dari sisi area, desain memiliki luas die 5.914,14 µm² dan luas core 3.605,96 µm², dengan utilisasi sebesar 69,7085%. Tidak terdapat macro maupun pad cell yang tercatat. Area implementasi lebih banyak digunakan oleh standard cell dan sel pendukung fisik seperti buffer, fill, dan tap cell.

Dari sisi konsumsi daya, total daya tercatat sebesar 0,1019 mW. Internal power menjadi komponen terbesar dengan kontribusi sekitar 74,99%, diikuti switching power sebesar 25,00%, sedangkan leakage power memiliki kontribusi yang sangat kecil.

Dari sisi routing dan signoff, detailed routing menghasilkan panjang kabel 3.458 µm dengan routing DRC akhir 0. Magic DRC juga menunjukkan 0 error, sedangkan LVS menyatakan `Circuits match uniquely` dengan 225 devices dan 230 nets. Tidak ditemukan antenna violation.

Walaupun demikian, masih terdapat 11 max-slew violation pada corner `max_ss_100C_1v60` dan dua floating nets yang tercatat pada metrik. Oleh sebab itu, hasil implementasi dapat dinyatakan berhasil dari sisi DRC, LVS, serta setup dan hold timing, tetapi belum sepenuhnya bebas dari seluruh catatan pemeriksaan desain.

Secara keseluruhan, hasil flow menunjukkan bahwa desain telah berhasil diimplementasikan hingga tahap signoff fisik utama dengan hasil yang baik. Pemeriksaan lanjutan terhadap max-slew dan floating nets tetap diperlukan agar kualitas implementasi dapat ditingkatkan sebelum hasil akhir dinyatakan sepenuhnya bersih.

---

## 8. Catatan Data Tambahan untuk Analisis yang Lebih Lengkap

Beberapa pertanyaan pada checklist membutuhkan laporan tambahan yang tidak termasuk dalam tiga lampiran saat ini.

| Kebutuhan | File atau laporan tambahan yang diperlukan |
|---|---|
| Jumlah sel asli hasil Yosys synthesis | Laporan Yosys `stat` atau synthesis summary |
| Luas area pada tahap sintesis | Laporan synthesis dan technology mapping |
| Perbandingan timing pre-route dan post-route | Laporan OpenSTA pada tahap sebelum dan sesudah routing |
| Urutan sel dan net critical path | `sta.rpt`, `setup.rpt`, atau laporan path detail OpenSTA |
| Nilai slew setiap pin | `checks.rpt` pada corner `max_ss_100C_1v60` |
| Nama dua floating nets | Laporan OpenROAD floating-net check |
| Konsumsi daya per blok RTL | Laporan power breakdown per instance atau modul |
| Kontribusi routing terhadap luas core | Laporan floorplan dan routing detail |

**Batas interpretasi:** Nilai yang tidak tersedia pada ketiga lampiran tidak digunakan sebagai hasil pengukuran. Estimasi frekuensi maksimum pada bagian timing hanya merupakan perhitungan pendekatan dari slack, bukan hasil resmi analisis frekuensi maksimum OpenSTA.
