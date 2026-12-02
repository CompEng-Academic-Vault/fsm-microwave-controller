# Template Timing & Pin Constraint untuk Target Clock 25 MHz (Periode = 40.000 ns)
# Acuan baseline: Xilinx Vivado (.xdc), standar I/O LVCMOS33
# Pastikan nama port sama persis dengan fpga/microwave_fpga_top.sv

create_clock -period 40.000 -name board_clk [get_ports board_clk]

# ----------------------------------------------------------------------------
# 1. Clock & Reset (isi <PIN_...> sesuai board FPGA saat sintesis)
# ----------------------------------------------------------------------------
# set_property PACKAGE_PIN <PIN_CLK> [get_ports board_clk]
# set_property IOSTANDARD LVCMOS33 [get_ports board_clk]

# set_property PACKAGE_PIN <PIN_RST> [get_ports board_rst]
# set_property IOSTANDARD LVCMOS33 [get_ports board_rst]

# ----------------------------------------------------------------------------
# 2. Input Kontrol & Sensor
# ----------------------------------------------------------------------------
# set_property PACKAGE_PIN <PIN_SW_DOOR> [get_ports sw_door]
# set_property IOSTANDARD LVCMOS33 [get_ports sw_door]

# set_property PACKAGE_PIN <PIN_SW_PWR_0> [get_ports {sw_pwr[0]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {sw_pwr[0]}]
# set_property PACKAGE_PIN <PIN_SW_PWR_1> [get_ports {sw_pwr[1]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {sw_pwr[1]}]

# set_property PACKAGE_PIN <PIN_BTN_START> [get_ports btn_start]
# set_property IOSTANDARD LVCMOS33 [get_ports btn_start]

# set_property PACKAGE_PIN <PIN_BTN_PAUSE> [get_ports btn_pause]
# set_property IOSTANDARD LVCMOS33 [get_ports btn_pause]

# ----------------------------------------------------------------------------
# 3. Output Indikator
# ----------------------------------------------------------------------------
# set_property PACKAGE_PIN <PIN_LED_HEAT> [get_ports led_heat]
# set_property IOSTANDARD LVCMOS33 [get_ports led_heat]

# set_property PACKAGE_PIN <PIN_LED_TURNTABLE> [get_ports led_turntable]
# set_property IOSTANDARD LVCMOS33 [get_ports led_turntable]

# set_property PACKAGE_PIN <PIN_LED_DONE> [get_ports led_done]
# set_property IOSTANDARD LVCMOS33 [get_ports led_done]

# set_property PACKAGE_PIN <PIN_LED_STATE_0> [get_ports {led_state[0]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {led_state[0]}]
# set_property PACKAGE_PIN <PIN_LED_STATE_1> [get_ports {led_state[1]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {led_state[1]}]
# set_property PACKAGE_PIN <PIN_LED_STATE_2> [get_ports {led_state[2]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {led_state[2]}]
