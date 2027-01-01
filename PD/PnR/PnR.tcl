# ==============================================================================
# OpenROAD RTL-to-GDS Flow Script (Reconstructed from fifo.def)
# PDK: SkyWater 130nm (sky130_fd_sc_ms)
# ==============================================================================

set design "fifo"
set pdk_dir "$::env(PDK_ROOT)/sky130A"
set lib_dir "$pdk_dir/libs.ref/sky130_fd_sc_ms"

# 1. Read Liberty, Tech LEF, and Cell LEF
read_liberty "$lib_dir/lib/sky130_fd_sc_ms__tt_025C_1v80.lib"
read_lef "$lib_dir/techlef/sky130_fd_sc_ms__nom.tlef"
read_lef "$lib_dir/lef/sky130_fd_sc_ms.lef"

# 2. Read Synthesized Netlist & Constraints
read_verilog "${design}_synth.v"
link_design $design
read_sdc "${design}.sdc"

# 3. Floorplan Initialization (Matches DIEAREA 0 0 115515 115515 & 27 ROWs)
initialize_floorplan \
    -die_area  {0.0 0.0 115.515 115.515} \
    -core_area {10.56 10.68 105.60 100.59} \
    -site unithd

# Generate Routing Tracks
make_tracks

# 4. I/O Pin Placement (Matches top-edge met2 pins)
place_pins -hor_layers met3 -ver_layers met2 -random

# 5. Tap & Endcap Insertion
tapcell \
    -tapcell_master "sky130_fd_sc_ms__tapvpwrvgnd_1" \
    -distance 14

# 6. Power Distribution Network (Matches VDD/VSS stripes on met4 & met5)
add_global_connection -net VDD -pin_pattern "^VPWR$" -power
add_global_connection -net VDD -pin_pattern "^VPB$"  -power
add_global_connection -net VSS -pin_pattern "^VGND$" -ground
add_global_connection -net VSS -pin_pattern "^VNB$"  -ground
global_connect

set_voltage_domain -name CORE -power VDD -ground VSS
define_pdn_grid -name core_grid -voltage_domains CORE
add_pdn_stripe -grid core_grid -layer met1 -width 0.48 -followpins
add_pdn_stripe -grid core_grid -layer met4 -width 1.60 -pitch 50.0 -offset 13.57
add_pdn_stripe -grid core_grid -layer met5 -width 1.60 -pitch 50.0 -offset 13.60
add_pdn_connect -grid core_grid -layers {met1 met4}
add_pdn_connect -grid core_grid -layers {met4 met5}
pdngen

# 7. Global & Detailed Placement
set_wire_rc -signal -layer met2
set_wire_rc -clock  -layer met3
global_placement -density 0.65
detailed_placement
optimize_mirroring
check_placement -verbose

# 8. Clock Tree Synthesis (CTS)
clock_tree_synthesis \
    -buf_list {sky130_fd_sc_ms__clkbuf_1 sky130_fd_sc_ms__clkbuf_2 sky130_fd_sc_ms__clkbuf_4 sky130_fd_sc_ms__clkbuf_8} \
    -root_buf sky130_fd_sc_ms__clkbuf_4 \
    -sink_clustering_enable

repair_clock_nets
detailed_placement

# 9. Post-CTS Timing Repair & Filler Insertion
estimate_parasitics -placement
repair_design
repair_timing

filler_placement {
    sky130_fd_sc_ms__decap_12
    sky130_fd_sc_ms__decap_8
    sky130_fd_sc_ms__decap_6
    sky130_fd_sc_ms__decap_4
    sky130_fd_sc_ms__decap_3
    sky130_fd_sc_ms__fill_8
    sky130_fd_sc_ms__fill_4
    sky130_fd_sc_ms__fill_2
    sky130_fd_sc_ms__fill_1
}

# 10. Global & Detailed Routing
set_routing_layers -signal li1-met5 -clock met2-met5
global_route -congestion_iterations 50 -verbose
detailed_route -output_drc "${design}_drc.rpt" -verbose 1

# 11. Post-Route Extraction, Timing Reports & DEF Export
estimate_parasitics -global_routing
report_checks -path_delay min_max -format full_clock_expanded > "${design}_timing.rpt"
report_tns > "${design}_tns.rpt"
report_wns > "${design}_wns.rpt"
write_def "${design}_final.def"
