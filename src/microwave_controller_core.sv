`timescale 1ns / 1ps

module microwave_controller_core #(
    parameter int unsigned TICK_CYCLES      = 25_000_000, // 1 detik pada clock 25 MHz
    parameter int unsigned DEFAULT_DURATION = 10,         // Durasi awal (detik/tick)
    parameter int unsigned PWM_PERIOD       = 4           // Resolusi periode PWM (0..3 -> 0%,25%,50%,100%)
) (
    input  logic       clk,
    input  logic       rst,
    input  logic       start_btn,
    input  logic       pause_btn,
    input  logic       door_open,
    input  logic [1:0] pwr_level,
    output logic       heat_pwm,
    output logic       turntable_en,
    output logic       done_led,
    output logic [2:0] state_out
);

    typedef enum logic [2:0] {
        ST_IDLE      = 3'b000,
        ST_READY_SET = 3'b001,
        ST_COOKING   = 3'b010,
        ST_PAUSED    = 3'b011,
        ST_DONE      = 3'b100
    } state_t;

    state_t state_q, next_state;

    localparam int unsigned TICK_CNT_W = (TICK_CYCLES > 1) ? $clog2(TICK_CYCLES) : 1;
    localparam int unsigned TMR_CNT_W  = (DEFAULT_DURATION > 1) ? $clog2(DEFAULT_DURATION + 1) : 1;
    localparam int unsigned PWM_CNT_W  = (PWM_PERIOD > 1) ? $clog2(PWM_PERIOD) : 1;

    logic [TICK_CNT_W-1:0] tick_cnt_q;
    logic [TMR_CNT_W-1:0]  sec_cnt_q;
    logic [PWM_CNT_W-1:0]  pwm_cnt_q;

    logic tick_1s;
    logic timer_zero;
    logic load_timer;
    logic clr_timer;
    logic count_timer;
    logic heat_active;
    logic pwm_wave;

    assign timer_zero   = (sec_cnt_q == '0);
    assign heat_active  = (state_q == ST_COOKING) && !door_open && (pwr_level != 2'b00);
    assign heat_pwm     = heat_active ? pwm_wave : 1'b0;
    assign turntable_en = heat_active ? 1'b1 : 1'b0;
    assign done_led     = (state_q == ST_DONE) ? 1'b1 : 1'b0;
    assign state_out    = state_q;

    // -------------------------------------------------------------------------
    // 1. FSM Next-State & Control Signals (Combinational, Latch-Free)
    // -------------------------------------------------------------------------
    always_comb begin
        next_state = state_q;
        load_timer = 1'b0;
        clr_timer  = 1'b0;
        count_timer = 1'b0;

        unique case (state_q)
            ST_IDLE: begin
                if (pwr_level != 2'b00) begin
                    load_timer = 1'b1;
                    next_state = ST_READY_SET;
                end else begin
                    clr_timer = 1'b1;
                end
            end

            ST_READY_SET: begin
                if (pause_btn) begin
                    clr_timer  = 1'b1;
                    next_state = ST_IDLE;
                end else if (start_btn && !door_open) begin
                    next_state = ST_COOKING;
                end
            end

            ST_COOKING: begin
                if (door_open || pause_btn) begin
                    next_state = ST_PAUSED;
                end else if (timer_zero) begin
                    next_state = ST_DONE;
                end else begin
                    count_timer = 1'b1;
                    if (tick_1s && (sec_cnt_q <= TMR_CNT_W'(1))) begin
                        next_state = ST_DONE;
                    end
                end
            end

            ST_PAUSED: begin
                if (pause_btn) begin
                    clr_timer  = 1'b1;
                    next_state = ST_IDLE;
                end else if (start_btn && !door_open && !timer_zero) begin
                    next_state = ST_COOKING;
                end
            end

            ST_DONE: begin
                if (pause_btn || door_open) begin
                    clr_timer  = 1'b1;
                    next_state = ST_IDLE;
                end
            end

            default: begin
                clr_timer  = 1'b1;
                next_state = ST_IDLE;
            end
        endcase
    end

    // -------------------------------------------------------------------------
    // 2. State Register (Sequential)
    // -------------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            state_q <= ST_IDLE;
        end else begin
            state_q <= next_state;
        end
    end

    // -------------------------------------------------------------------------
    // 3. Datapath: Tick Prescaler & Countdown Timer
    // -------------------------------------------------------------------------
    always_ff @(posedge clk) begin
        if (rst) begin
            tick_cnt_q <= '0;
            tick_1s    <= 1'b0;
            sec_cnt_q  <= '0;
        end else begin
            tick_1s <= 1'b0;

            if (clr_timer) begin
                tick_cnt_q <= '0;
                sec_cnt_q  <= '0;
            end else if (load_timer) begin
                tick_cnt_q <= '0;
                sec_cnt_q  <= TMR_CNT_W'(DEFAULT_DURATION);
            end else if (count_timer) begin
                if (TICK_CYCLES <= 1) begin
                    tick_1s <= 1'b1;
                    if (sec_cnt_q != '0) begin
                        sec_cnt_q <= sec_cnt_q - TMR_CNT_W'(1);
                    end
                end else if (tick_cnt_q == TICK_CNT_W'(TICK_CYCLES - 1)) begin
                    tick_cnt_q <= '0;
                    tick_1s    <= 1'b1;
                    if (sec_cnt_q != '0) begin
                        sec_cnt_q <= sec_cnt_q - TMR_CNT_W'(1);
                    end
                end else begin
                    tick_cnt_q <= tick_cnt_q + TICK_CNT_W'(1);
                end
            end else begin
                tick_cnt_q <= '0;
            end
        end
    end

    // -------------------------------------------------------------------------
    // 4. Datapath: PWM Generator (0%, 25%, 50%, 100%)
    // -------------------------------------------------------------------------
    logic [PWM_CNT_W:0] pwm_threshold;

    always_comb begin
        unique case (pwr_level)
            2'b00:   pwm_threshold = '0;
            2'b01:   pwm_threshold = 3'((PWM_PERIOD * 1) / 4);
            2'b10:   pwm_threshold = 3'((PWM_PERIOD * 2) / 4);
            2'b11:   pwm_threshold = 3'(PWM_PERIOD);
            default: pwm_threshold = '0;
        endcase
        pwm_wave = ({1'b0, pwm_cnt_q} < pwm_threshold) ? 1'b1 : 1'b0;
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            pwm_cnt_q <= '0;
        end else if (!heat_active) begin
            pwm_cnt_q <= '0;
        end else if (PWM_PERIOD <= 1) begin
            pwm_cnt_q <= '0;
        end else if (pwm_cnt_q == PWM_CNT_W'(PWM_PERIOD - 1)) begin
            pwm_cnt_q <= '0;
        end else begin
            pwm_cnt_q <= pwm_cnt_q + PWM_CNT_W'(1);
        end
    end

endmodule

