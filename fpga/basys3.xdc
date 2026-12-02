# Timing Constraint Target Clock 25 MHz (Periode = 40.000 ns)
create_clock -period 40.000 -name board_clk [get_ports board_clk]

# 1. Clock & Reset (Basys 3)
# board_clk -> W5 (100 MHz oscillator bawaan; sesuaikan TICK_CYCLES jika dipakai langsung)
set_property -dict { PACKAGE_PIN W5  IOSTANDARD LVCMOS33 } [get_ports board_clk]
# board_rst -> btnU (T18) sebagai tombol reset
set_property -dict { PACKAGE_PIN T18 IOSTANDARD LVCMOS33 } [get_ports board_rst]

# 2. Input Kontrol & Sensor (Basys 3)
# sw_door -> sw[0] (V17)
set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports sw_door]
# sw_pwr[1:0] -> sw[2:1] (W16, V16)
set_property -dict { PACKAGE_PIN W16 IOSTANDARD LVCMOS33 } [get_ports {sw_pwr[0]}]
set_property -dict { PACKAGE_PIN V16 IOSTANDARD LVCMOS33 } [get_ports {sw_pwr[1]}]
# btn_start -> btnR (T17)
set_property -dict { PACKAGE_PIN T17 IOSTANDARD LVCMOS33 } [get_ports btn_start]
# btn_pause -> btnL (W19)
set_property -dict { PACKAGE_PIN W19 IOSTANDARD LVCMOS33 } [get_ports btn_pause]

# 3. Output Indikator (Basys 3)
# led_heat -> led[0] (U16)
set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports led_heat]
# led_turntable -> led[1] (E19)
set_property -dict { PACKAGE_PIN E19 IOSTANDARD LVCMOS33 } [get_ports led_turntable]
# led_done -> led[2] (U19)
set_property -dict { PACKAGE_PIN U19 IOSTANDARD LVCMOS33 } [get_ports led_done]
# led_state[2:0] -> led[7:5] (W3, U3, P3)
set_property -dict { PACKAGE_PIN W3  IOSTANDARD LVCMOS33 } [get_ports {led_state[0]}]
set_property -dict { PACKAGE_PIN U3  IOSTANDARD LVCMOS33 } [get_ports {led_state[1]}]
set_property -dict { PACKAGE_PIN P3  IOSTANDARD LVCMOS33 } [get_ports {led_state[2]}]
