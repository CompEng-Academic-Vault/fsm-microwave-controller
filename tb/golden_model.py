from dataclasses import dataclass
from enum import IntEnum


class State(IntEnum):
    IDLE = 0       # 3'b000
    READY_SET = 1  # 3'b001
    COOKING = 2    # 3'b010
    PAUSED = 3     # 3'b011
    DONE = 4       # 3'b100


PWM_DUTY_MAP = {
    0b00: 0.0,   # 0%
    0b01: 0.25,  # 25%
    0b10: 0.50,  # 50%
    0b11: 1.0,   # 100%
}


@dataclass
class Inputs:
    rst: int = 0
    start_btn: int = 0
    pause_btn: int = 0
    door_open: int = 0
    pwr_level: int = 0  # 0..3 (2-bit)
    tick_sec: int = 1   # 1 when 1-second/1-step timer tick occurs


@dataclass
class Outputs:
    state: State
    timer_val: int
    heat_pwm: int
    turntable_en: int
    done_led: int
    state_out: int


class MicrowaveGoldenModel:
    def __init__(self, default_duration: int = 10, pwm_period: int = 4):
        self.default_duration = default_duration
        self.pwm_period = pwm_period
        self.state = State.IDLE
        self.timer_val = 0
        self.pwm_cnt = 0

    def _compute_pwm(self, active: bool, pwr_level: int) -> int:
        if not active:
            self.pwm_cnt = 0
            return 0
        duty = PWM_DUTY_MAP.get(pwr_level & 0x3, 0.0)
        threshold = int(round(duty * self.pwm_period))
        out = 1 if self.pwm_cnt < threshold else 0
        self.pwm_cnt = (self.pwm_cnt + 1) % self.pwm_period
        return out

    def step(self, inp: Inputs) -> Outputs:
        pwr = inp.pwr_level & 0x3

        # Priority reset
        if inp.rst:
            self.state = State.IDLE
            self.timer_val = 0
            self.pwm_cnt = 0
            return Outputs(self.state, self.timer_val, 0, 0, 0, int(self.state))

        next_state = self.state

        if self.state == State.IDLE:
            self.timer_val = 0
            if pwr != 0:
                self.timer_val = self.default_duration
                next_state = State.READY_SET

        elif self.state == State.READY_SET:
            if inp.pause_btn:
                self.timer_val = 0
                next_state = State.IDLE
            elif inp.start_btn and not inp.door_open:
                next_state = State.COOKING

        elif self.state == State.COOKING:
            if inp.door_open or inp.pause_btn:
                next_state = State.PAUSED
            elif self.timer_val == 0:
                next_state = State.DONE
            else:
                if inp.tick_sec:
                    if self.timer_val > 1:
                        self.timer_val -= 1
                    else:
                        self.timer_val = 0
                        next_state = State.DONE

        elif self.state == State.PAUSED:
            if inp.pause_btn:
                self.timer_val = 0
                next_state = State.IDLE
            elif inp.start_btn and not inp.door_open and self.timer_val > 0:
                next_state = State.COOKING

        elif self.state == State.DONE:
            self.timer_val = 0
            if inp.pause_btn or inp.door_open:
                next_state = State.IDLE

        self.state = next_state

        heating_active = (self.state == State.COOKING) and (not inp.door_open)
        heat_pwm = self._compute_pwm(heating_active, pwr)
        turntable_en = 1 if heating_active else 0
        done_led = 1 if self.state == State.DONE else 0

        return Outputs(
            state=self.state,
            timer_val=self.timer_val,
            heat_pwm=heat_pwm,
            turntable_en=turntable_en,
            done_led=done_led,
            state_out=int(self.state),
        )


if __name__ == "__main__":
    model = MicrowaveGoldenModel(default_duration=5, pwm_period=4)
    scenario = [
        ("reset", Inputs(rst=1)),
        ("idle_off", Inputs(pwr_level=0)),
        ("set_med_power", Inputs(pwr_level=2)),
        ("start_cook_1", Inputs(pwr_level=2, start_btn=1, tick_sec=1)),
        ("cook_tick_2", Inputs(pwr_level=2, tick_sec=1)),
        ("door_opened", Inputs(pwr_level=2, door_open=1, tick_sec=1)),
        ("door_closed_still_paused", Inputs(pwr_level=2, door_open=0, tick_sec=1)),
        ("resume_cook", Inputs(pwr_level=2, start_btn=1, tick_sec=1)),
        ("cook_tick_4", Inputs(pwr_level=2, tick_sec=1)),
        ("cook_tick_5_done", Inputs(pwr_level=2, tick_sec=1)),
        ("done_state", Inputs(pwr_level=2)),
        ("clear_done", Inputs(pwr_level=2, pause_btn=1)),
    ]
    for label, step_inp in scenario:
        out = model.step(step_inp)
        print(
            f"{label:26s} | state={out.state.name:9s} ({out.state_out}) "
            f"| tmr={out.timer_val} | pwm={out.heat_pwm} | turn={out.turntable_en} | done={out.done_led}"
        )

