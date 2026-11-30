# Template Timing Constraint untuk Target Clock 25 MHz (Periode = 40.0 ns)
# Ganti [get_ports board_clk] sesuai nama port clock top-level di wrapper
create_clock -period 40.000 -name board_clk [get_ports board_clk]

# Pin assignment (lengkapi sesuai pinout board FPGA saat sintesis)
# set_property PACKAGE_PIN <PIN_CLK> [get_ports board_clk]
# set_property IOSTANDARD LVCMOS33 [get_ports board_clk]
