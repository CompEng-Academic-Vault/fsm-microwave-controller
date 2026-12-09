`timescale 1ns / 1ps

module microwave_fpga_top #(
    // Baseline 25 MHz (40 ns): 25_000_000 siklus = 1 detik per tick
    parameter int unsigned TICK_CYCLES      = 25_000_000,
    parameter int unsigned DEFAULT_DURATION = 10,
    parameter int unsigned PWM_PERIOD       = 4
) (
    input  logic       board_clk,
    input  logic       board_rst,
    input  logic       sw_door,
    input  logic [1:0] sw_pwr,
    input  logic       btn_start,
    input  logic       btn_pause,
    output logic       led_heat,
    output logic       led_turntable,
    output logic       led_done,
    output logic [2:0] led_state
);

    // 2-stage synchronizer untuk input asinkron dari board (sesuaikan polaritas jika active-low)
    logic       rst_sync1, rst_sync2;
    logic       door_sync1, door_sync2;
    logic       start_sync1, start_sync2;
    logic       pause_sync1, pause_sync2;
    logic [1:0] pwr_sync1, pwr_sync2;

    always_ff @(posedge board_clk) begin
        rst_sync1   <= board_rst;
        rst_sync2   <= rst_sync1;

        door_sync1  <= sw_door;
        door_sync2  <= door_sync1;

        start_sync1 <= btn_start;
        start_sync2 <= start_sync1;

        pause_sync1 <= btn_pause;
        pause_sync2 <= pause_sync1;

        pwr_sync1   <= sw_pwr;
        pwr_sync2   <= pwr_sync1;
    end

    microwave_controller_core #(
        .TICK_CYCLES(TICK_CYCLES),
        .DEFAULT_DURATION(DEFAULT_DURATION),
        .PWM_PERIOD(PWM_PERIOD)
    ) u_core (
        .clk(board_clk),
        .rst(rst_sync2),
        .start_btn(start_sync2),
        .pause_btn(pause_sync2),
        .door_open(door_sync2),
        .pwr_level(pwr_sync2),
        .heat_pwm(led_heat),
        .turntable_en(led_turntable),
        .done_led(led_done),
        .state_out(led_state)
    );

endmodule
