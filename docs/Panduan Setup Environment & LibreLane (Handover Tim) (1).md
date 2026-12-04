# Panduan Lengkap Setup Environment WSL & LibreLane (Handover Tim)

Dokumen ini disusun sebagai panduan serah terima (*handover*) agar anggota tim (Ichi / Shan) dapat melanjutkan progres tugas besar **Digital Microwave Oven Controller (`fsm-microwave-controller`)** pada laptop lain tanpa harus menebak langkah dari awal.

Panduan ini mencakup seluruh tahapan secara berurutan, **mulai tepat setelah WSL2 + Ubuntu berhasil terunduh/terpasang di Windows**, hingga masuk ke lingkungan *devshell* LibreLane dan menjalankan `librelane --smoke-test`.

---

## Prasyarat Sistem
* **OS:** Windows 10 (versi 2004 / Build 19041 ke atas) atau Windows 11.
* **WSL:** WSL2 dengan distribusi **Ubuntu** (misalnya Ubuntu 22.04 atau 24.04 LTS) sudah terpasang.
* **RAM & Storage:** Minimal RAM 8 GB (disarankan 16 GB) dan ruang penyimpanan kosong di WSL minimal 15–20 GB untuk mengunduh AppImage LibreLane dan PDK `sky130`.
* **Koneksi Internet:** Stabil (terutama saat mengunduh AppImage LibreLane dan paket PDK `sky130`).

---

## Tahap 1: Konfigurasi Awal Ubuntu di WSL & Instalasi Tools Dasar

1. Buka aplikasi **Ubuntu** dari Windows Start Menu. Jika baru pertama kali dibuka, buat *username* dan *password* Linux Anda (karakter password memang tidak terlihat saat diketik).
2. Perbarui daftar paket Ubuntu dan pasang *tools* dasar (`git`, `curl`, `file`, `verilator`, `python3`, `uidmap`):
   ```bash
   sudo apt update && sudo apt upgrade -y
   sudo apt install -y git curl file verilator python3 uidmap
   ```
3. Pastikan *namespace* tidak terblokir (penting untuk Ubuntu 24.04+ agar AppImage LibreLane dapat berjalan tanpa error `cannot write uid_map`):
   ```bash
   if [ "$(sysctl -n kernel.apparmor_restrict_unprivileged_userns 2>/dev/null)" = "1" ]; then
     echo "kernel.apparmor_restrict_unprivileged_userns = 0" | sudo tee /etc/sysctl.d/99-userns.conf
     sudo sysctl --system
   fi
   ```
4. Pastikan *locale* `en_US.UTF-8` tersedia (mencegah peringatan *locale* saat masuk ke environment Nix/LibreLane):
   ```bash
   sudo apt install -y locales
   sudo sed -i 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
   sudo locale-gen
   ```

---

## Tahap 2: Hubungkan VS Code ke WSL (Opsional, Sangat Disarankan)

1. Buka **VS Code** di Windows.
2. Buka menu **Extensions** (`Ctrl + Shift + X`), cari dan pasang ekstensi resmi **`WSL`** (dari Microsoft).
3. Klik ikon biru **`><`** di pojok kiri bawah jendela VS Code $\rightarrow$ pilih **`Connect to WSL`** (atau **`Connect to WSL using Distro...`** $\rightarrow$ **`Ubuntu`**).
4. Tunggu hingga pojok kiri bawah berubah menjadi **`WSL: Ubuntu`**. Anda bisa membuka terminal WSL langsung di dalam VS Code dengan menekan `` Ctrl + ` `` (atau `Ctrl + ~`).

---

## Tahap 3: Clone Repositori Proyek & Verifikasi Linting RTL

1. Masuk ke direktori *home* WSL dan *clone* repositori proyek tim dari GitHub (ganti `<URL_REPO_GITHUB_TIM>` dengan URL HTTPS repositori `fsm-microwave-controller` kalian):
   ```bash
   cd ~
   git clone <URL_REPO_GITHUB_TIM>
   cd ~/fsm-microwave-controller
   ```
   *(Catatan: Jika sudah pernah di-clone sebelumnya, cukup jalankan `cd ~/fsm-microwave-controller && git pull origin main`.)*

2. Konfigurasi identitas Git lokal Anda agar siap untuk `commit` & `push` nanti:
   ```bash
   git config user.name "Nama Anda"
   git config user.email "email_github_anda@example.com"
   ```

3. Cek status repo dan pastikan file RTL inti (`src/microwave_controller_core.sv`) lolos pemeriksaan ketat **Verilator** (perbaikan casting 3-bit pada `pwm_threshold` sudah di-push ke `main` pada sesi sebelumnya):
   ```bash
   git status
   verilator --lint-only -Wall src/microwave_controller_core.sv
   ```
   * **Verifikasi:** Perintah `verilator` tidak menghasilkan pesan *warning* maupun *error* apa pun (terminal langsung kembali ke *prompt*).

---

## Tahap 4: Instalasi Docker di WSL (Opsional / Pendukung)

Jika dibutuhkan untuk utilitas tambahan berbasis kontainer, pasang `docker.io` dan aktifkan *service*-nya:
```bash
sudo apt install -y docker.io
sudo usermod -aG docker $USER
sudo service docker start
```
*(Untuk menguji Docker, jalankan `sudo docker run --rm hello-world` dan pastikan muncul `Hello from Docker!`.)*

---

## Tahap 5: Unduh & Jalankan LibreLane AppImage

Kita menggunakan jalur **AppImage resmi LibreLane** karena paling ringan dan praktis di WSL tanpa perlu membangun *toolchain* EDA dari awal.

1. **Unduh file biner AppImage terbaru langsung dari GitHub Releases resmi LibreLane:**
   *(Gunakan `curl -L` agar mengikuti redirect GitHub dengan benar dan tidak terunduh sebagai file XML error)*
   ```bash
   cd ~
   URL=$(curl -s https://api.github.com/repos/librelane/librelane/releases/latest | grep -o "https://[^\"]*librelane-devshell-$(uname -m).AppImage" | head -n 1)
   echo "Downloading from: $URL"
   curl -L --progress-bar "$URL" -o ~/librelane-devshell-$(uname -m).AppImage
   ```

2. **Verifikasi tipe file & berikan izin eksekusi (`chmod`):**
   ```bash
   file ~/librelane-devshell-$(uname -m).AppImage
   chmod a+x ~/librelane-devshell-$(uname -m).AppImage
   ```
   * **Verifikasi:** Output perintah `file` harus bertuliskan `ELF 64-bit LSB executable...` (bukan `XML` atau `HTML`). Jika tertulis XML/HTML, hapus file tersebut (`rm -f ~/librelane-devshell-*.AppImage`) dan ulangi langkah 1.

3. **Masuk ke direktori proyek dan jalankan *devshell* LibreLane:**
   ```bash
   cd ~/fsm-microwave-controller
   ~/librelane-devshell-$(uname -m).AppImage
   ```
   * **Verifikasi:** *Prompt* terminal akan berubah menjadi seperti:
     `[nix-shell:~/fsm-microwave-controller]$`

---

## Tahap 6: Eksekusi Smoke Test & Unduh PDK Sky130 (Posisi Progres Terakhir)

Di dalam *prompt* `[nix-shell:~/fsm-microwave-controller]$`, jalankan *smoke test* untuk mengunduh PDK `sky130` secara otomatis dan memverifikasi bahwa seluruh *tool* LibreLane (Yosys, OpenROAD, OpenSTA, Magic, Netgen) berfungsi normal:

```bash
librelane --smoke-test
```

### Catatan Penting Saat Menjalankan `librelane --smoke-test`:
* **Jika muncul error `httpx.ReadTimeout: The read operation timed out`:**
  Ini terjadi karena unduhan paket PDK (seperti `sky130_fd_io.tar.zst`) terputus akibat fluktuasi koneksi internet. **Jangan panik**—cukup jalankan ulang perintah yang sama:
  ```bash
  librelane --smoke-test
  ```
  Manajer PDK (`ciel`) akan melanjutkan proses unduhan dan pengujian hingga selesai.
* **Jika muncul peringatan *locale* (`warning: setlocale: cannot change locale`):**
  Keluar sebentar dari `nix-shell` dengan mengetik `exit`, jalankan `export LOCALE_ARCHIVE=/usr/lib/locale/locale-archive`, lalu masuk kembali ke AppImage LibreLane.

---

## Tahap 7: Langkah Selanjutnya Setelah `librelane --smoke-test` Lulus

Begitu `librelane --smoke-test` selesai tanpa *error*:
1. **Siapkan/validasi `librelane/config.json`** untuk modul inti `microwave_controller_core` (`src/microwave_controller_core.sv`) dengan target periode *clock* `40.0` ns (`25 MHz`) pada **satu *open PDK* saja** (`sky130A`).
2. **Jalankan *flow* ASIC LibreLane** hingga tahap *signoff* (DRC, LVS, dan Static Timing Analysis / OpenSTA).
3. **Simpan ringkasan log & metrik PPA** ke folder `librelane/logs/` dan visualisasikan hasil *layout* `.gds` menggunakan **KLayout** (`sudo apt install -y klayout` di terminal WSL biasa di luar `nix-shell`).
4. **Lengkapi perbandingan FPGA vs. ASIC** pada `docs/report/fpga_vs_asic.md` dan *push* seluruh artefak ke GitHub.

---

## Lampiran: Cara Menutup Sesi WSL Setelah Selesai Bekerja

Agar WSL tidak terus berjalan di latar belakang dan memakan RAM laptop saat memakai VS Code untuk proyek lain:
1. Keluar dari *devshell* LibreLane (jika masih aktif) dengan mengetik `exit`.
2. Di VS Code, klik ikon biru **`WSL: Ubuntu`** di pojok kiri bawah $\rightarrow$ pilih **`Close Remote Connection`**.
3. Buka **PowerShell** Windows dan jalankan:
   ```powershell
   wsl --shutdown
   ```