`timescale 1ns / 1ps

module tb_microwave_controller;

    localparam int unsigned CLK_HALF_PERIOD  = 20; // 25 MHz -> periode 40 ns (half = 20 ns)
    localparam int unsigned TICK_CYCLES      = 4;  // 4 siklus clk per tick
    localparam int unsigned DEFAULT_DURATION = 20; // Cukup panjang agar tidak keburu habis saat TC6-TC9
    localparam int unsigned PWM_PERIOD       = 4;  // 0, 1, 2, 4 -> 0%, 25%, 50%, 100%

    localparam logic [2:0] ST_IDLE      = 3'b000;
    localparam logic [2:0] ST_READY_SET = 3'b001;
    localparam logic [2:0] ST_COOKING   = 3'b010;
    localparam logic [2:0] ST_PAUSED    = 3'b011;
    localparam logic [2:0] ST_DONE      = 3'b100;

    logic       clk;
    logic       rst;
    logic       start_btn;
    logic       pause_btn;
    logic       door_open;
    logic [1:0] pwr_level;

    logic       heat_pwm;
    logic       turntable_en;
    logic       done_led;
    logic [2:0] state_out;

    int pass_count = 0;
    int fail_count = 0;

    microwave_controller_core #(
        .TICK_CYCLES(TICK_CYCLES),
        .DEFAULT_DURATION(DEFAULT_DURATION),
        .PWM_PERIOD(PWM_PERIOD)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start_btn(start_btn),
        .pause_btn(pause_btn),
        .door_open(door_open),
        .pwr_level(pwr_level),
        .heat_pwm(heat_pwm),
        .turntable_en(turntable_en),
        .done_led(done_led),
        .state_out(state_out)
    );

    // Bangkitkan clock 25 MHz (periode 40 ns)
    initial begin
        clk = 1'b0;
        forever #CLK_HALF_PERIOD clk = ~clk;
    end

    // Rekam waveform ke file .vcd
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_microwave_controller);
    end

    task automatic check_cond(
        input string       case_name,
        input logic        cond,
        input string       detail
    );
        if (cond) begin
            pass_count++;
            $display("[PASS] %s | %s", case_name, detail);
        end else begin
            fail_count++;
            $display("[FAIL] %s | %s", case_name, detail);
        end
    endtask

    task automatic step_cycles(input int n);
        repeat (n) @(posedge clk);
        #1;
    endtask

    initial begin
        // TC1: Inisialisasi awal & reset aktif -> IDLE
        rst       = 1'b1;
        start_btn = 1'b0;
        pause_btn = 1'b0;
        door_open = 1'b0;
        pwr_level = 2'b00;

        step_cycles(2);
        check_cond(
            "TC1_Reset_To_IDLE",
            (state_out == ST_IDLE) && (heat_pwm == 1'b0) && (turntable_en == 1'b0) && (done_led == 1'b0),
            $sformatf("state=%0d pwm=%b turn=%b done=%b", state_out, heat_pwm, turntable_en, done_led)
        );

        // TC2: Lepas reset, tetap IDLE selama pwr_level == 2'b00
        rst = 1'b0;
        step_cycles(2);
        check_cond(
            "TC2_Stay_IDLE_When_Pwr_Zero",
            (state_out == ST_IDLE) && (heat_pwm == 1'b0),
            $sformatf("state=%0d pwr=%0d", state_out, pwr_level)
        );

        // TC3: Set daya (2'b10 = 50% PWM) -> pindah ke READY_SET
        pwr_level = 2'b10;
        step_cycles(1);
        check_cond(
            "TC3_IDLE_To_READY_SET",
            (state_out == ST_READY_SET) && (heat_pwm == 1'b0) && (turntable_en == 1'b0),
            $sformatf("state=%0d pwr=%0d", state_out, pwr_level)
        );

        // TC4: Coba start saat pintu terbuka -> tetap di READY_SET
        door_open = 1'b1;
        start_btn = 1'b1;
        step_cycles(1);
        start_btn = 1'b0;
        check_cond(
            "TC4_Block_Start_When_Door_Open",
            (state_out == ST_READY_SET) && (heat_pwm == 1'b0),
            $sformatf("state=%0d door_open=%b", state_out, door_open)
        );

        // TC5: Tutup pintu lalu tekan start_btn -> masuk COOKING
        door_open = 1'b0;
        start_btn = 1'b1;
        step_cycles(1);
        start_btn = 1'b0;
        check_cond(
            "TC5_READY_SET_To_COOKING",
            (state_out == ST_COOKING) && (turntable_en == 1'b1),
            $sformatf("state=%0d turn=%b pwm=%b", state_out, turntable_en, heat_pwm)
        );

        // TC6: Setelah 1 tick, masih COOKING (belum habis karena durasi = 20 tick)
        step_cycles(TICK_CYCLES);
        check_cond(
            "TC6_COOKING_Active_Tick",
            (state_out == ST_COOKING) && (turntable_en == 1'b1),
            $sformatf("state=%0d turn=%b pwm=%b", state_out, turntable_en, heat_pwm)
        );

        // TC7: Buka pintu saat COOKING -> wajib paksa masuk PAUSED & matikan heat_pwm
        door_open = 1'b1;
        step_cycles(1);
        check_cond(
            "TC7_Door_Open_Forces_PAUSED_And_Heat_Off",
            (state_out == ST_PAUSED) && (heat_pwm == 1'b0) && (turntable_en == 1'b0),
            $sformatf("state=%0d pwm=%b turn=%b", state_out, heat_pwm, turntable_en)
        );

        // TC8: Tutup pintu, lalu tekan pause_btn saat PAUSED -> batalkan ke IDLE
        door_open = 1'b0;
        pause_btn = 1'b1;
        step_cycles(1);
        pause_btn = 1'b0;
        check_cond(
            "TC8_PAUSED_To_IDLE_On_Pause_Cancel",
            (state_out == ST_IDLE) && (heat_pwm == 1'b0),
            $sformatf("state=%0d pwm=%b", state_out, heat_pwm)
        );

        // TC9: Masuk COOKING lagi lalu tekan pause_btn -> masuk PAUSED
        pwr_level = 2'b11;
        step_cycles(1);
        start_btn = 1'b1;
        step_cycles(1);
        start_btn = 1'b0;
        step_cycles(1);
        pause_btn = 1'b1;
        step_cycles(1);
        pause_btn = 1'b0;
        check_cond(
            "TC9_COOKING_To_PAUSED_On_Pause_Btn",
            (state_out == ST_PAUSED) && (heat_pwm == 1'b0) && (turntable_en == 1'b0),
            $sformatf("state=%0d pwm=%b turn=%b", state_out, heat_pwm, turntable_en)
        );

        // TC10: Lanjutkan dari PAUSED -> COOKING dan tunggu sampai timer habis ke DONE
        start_btn = 1'b1;
        step_cycles(1);
        start_btn = 1'b0;
        step_cycles((DEFAULT_DURATION + 4) * TICK_CYCLES);

        check_cond(
            "TC10_Timer_Expired_To_DONE",
            (state_out == ST_DONE) && (done_led == 1'b1) && (heat_pwm == 1'b0) && (turntable_en == 1'b0),
            $sformatf("state=%0d done=%b pwm=%b turn=%b", state_out, done_led, heat_pwm, turntable_en)
        );

        // TC11: Keluar dari DONE lewat pause_btn -> kembali ke IDLE
        pause_btn = 1'b1;
        step_cycles(1);
        pause_btn = 1'b0;
        check_cond(
            "TC11_DONE_To_IDLE",
            (state_out == ST_IDLE) && (done_led == 1'b0),
            $sformatf("state=%0d done=%b", state_out, done_led)
        );

        $display("==================================================");
        $display("SUMMARY: PASS=%0d | FAIL=%0d", pass_count, fail_count);
        $display("==================================================");

        if (fail_count > 0) begin
            $fatal(1, "Testbench gagal: ada %0d kasus FAIL", fail_count);
        end else begin
            $finish;
        end
    end

endmodule
