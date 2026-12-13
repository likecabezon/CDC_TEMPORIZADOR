# ####################################################################

#  Created by Genus(TM) Synthesis Solution 22.13-s093_1 on Wed Nov 04 18:05:20 CET 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design contador

create_clock -name "clk" -period 4.0 -waveform {0.0 2.0} [get_ports clk]
set_clock_transition 0.1 [get_clocks clk]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay -max 1.0 [get_ports {key[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 1.0 [get_ports {key[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 1.0 [get_ports {key[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 1.0 [get_ports {led[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 1.0 [get_ports {led[0]}]
set_wire_load_mode "enclosed"
set_clock_uncertainty -setup 0.01 [get_ports clk]
set_clock_uncertainty -hold 0.01 [get_ports clk]
