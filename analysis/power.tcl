# Power sensitivity for the routed APEX-8 MAC, at TT and 20 MHz.
# Set APEX8_LIB, APEX8_NL, APEX8_SDC, and APEX8_SPEF to the run inputs.
read_liberty $::env(APEX8_LIB)
read_verilog $::env(APEX8_NL)
if {![link_design -no_black_boxes apex8_top]} {
    error "Could not link APEX-8"
}
set_cmd_units -time ns -capacitance pF
read_sdc $::env(APEX8_SDC)
set_propagated_clock [all_clocks]
read_spef $::env(APEX8_SPEF)

set operands [get_ports {a[*] b[*]}]
if {[llength $operands] != 16} {
    error "Expected sixteen operand input pins"
}
foreach {port duty} {rst 0.0 in_valid 1.0 out_ready 1.0} {
    set_power_activity -input_ports [get_ports $port] -activity 0.0 -duty $duty -clock [get_clocks clk]
}
foreach activity {0.1 0.5} {
    puts "Operand transitions per cycle: $activity"
    set_power_activity -input_ports $operands -activity $activity -duty 0.5 -clock [get_clocks clk]
    report_power -digits 6
}
