# Implementasi FPGA (`fpga/`)

Folder ini berisi *wrapper* top-level (`fpga/microwave_fpga_top.sv`), *constraint* pin/waktu, serta catatan hasil sintesis/kompilasi *bitstream* tanpa mengubah logika inti di `src/microwave_controller_core.sv`.

## Hal yang Perlu Dilengkapi Saat Tahap W12
* Menyesuaikan *constraint* pin & *clock* (`25 MHz` / periode `40 ns`, atau hasil evaluasi transisi W12–W13) sesuai *device/board* target di Quartus/Vivado.
* Menjalankan sintesis hingga *bitstream* dan mencatat penggunaan *resource* serta nilai $F_{\max}$ ke folder `fpga/reports/`.
