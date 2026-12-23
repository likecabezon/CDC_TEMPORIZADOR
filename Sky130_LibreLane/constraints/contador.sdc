# Restricciones para sky130_fd_sc_hd (adaptadas de ../Sintesis/constrains.sdc)
# Periodo de 20 ns (50 MHz): 4 ns era el objetivo en 45 nm; en 130 nm se relaja.
create_clock -name clk -period 20 [get_ports clk]
set_clock_transition 0.15 [get_clocks clk]
set_clock_uncertainty 0.25 [get_clocks clk]

set_input_delay  4.0 -clock [get_clocks clk] [get_ports key]
set_output_delay 4.0 -clock [get_clocks clk] [get_ports {led hex0 hex1}]

set_load 0.033 [all_outputs]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin Y [get_ports key]
