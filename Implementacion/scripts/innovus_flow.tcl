###############################################################################
# Flujo de implementación (place & route) del temporizador "contador" - Innovus 22.33
#
# Reconstruido a partir del historial de comandos (innovus.cmd / innovus.log)
# de la sesión interactiva. El floorplan se hizo desde la GUI: la línea
# create_floorplan reproduce el resultado registrado en el log
# (core 32 x 29.07 um, márgenes 2.6 / 2.66 um).
#
# Uso:  source /eda/cdsenv.sh ; cd Implementacion ; innovus -files scripts/innovus_flow.tcl
###############################################################################

# --- Inicialización ----------------------------------------------------------
set_db init_power_nets  VDD
set_db init_ground_nets VSS
read_mmmc contador.view
read_physical -lef { \
    /eda/gsclib045_all_v4.4/gsclib045/lef/gsclib045_tech.lef \
    /eda/gsclib045_all_v4.4/gsclib045/lef/gsclib045_macro.lef \
    /eda/gsclib045_all_v4.4/gsclib045/lef/gsclib045_multibitsDFF.lef \
    /eda/giolib045_v3.3/lef/giolib045.lef }
read_netlist ../Sintesis/outputs/contador_netlist.v
init_design

# --- Floorplan y pines ---------------------------------------------------------
create_floorplan -site CoreSite -core_size 32 29.07 2.6 2.66 2.6 2.66
read_io_file temporizador_pins.io

# --- Red de alimentación -------------------------------------------------------
connect_global_net VDD -type pg_pin -pin VDD -inst_base_name *
connect_global_net VSS -type pg_pin -pin VSS -inst_base_name *

add_rings -nets {VDD VSS} -type core_rings -follow core \
    -layer {top Metal11 bottom Metal11 left Metal10 right Metal10} \
    -width {top 0.7 bottom 0.7 left 0.7 right 0.7} \
    -spacing {top 0.2 bottom 0.2 left 0.2 right 0.2} \
    -offset {top 0.5 bottom 0.5 left 0.5 right 0.5}

add_stripes -nets {VDD VSS} -layer Metal1  -direction horizontal -width 0.3 -spacing 0.4 \
    -set_to_set_distance 5 -start_from left -start_offset 1
add_stripes -nets {VDD VSS} -layer Metal10 -direction vertical   -width 0.3 -spacing 0.4 \
    -set_to_set_distance 5 -start_from left -start_offset 1

route_special -connect core_pin -nets {VDD VSS} \
    -layer_change_range {Metal1(1) Metal11(11)} -allow_layer_change 1 \
    -crossover_via_layer_range {Metal1(1) Metal11(11)} \
    -target_via_layer_range {Metal1(1) Metal11(11)} \
    -block_pin_target nearest_target -core_pin_target first_after_row_end -allow_jogging 1

# --- Colocación, árbol de reloj y rutado --------------------------------------
add_endcaps -start_row_cap DECAP2 -end_row_cap DECAP2 -prefix ENDCAP
place_opt_design
create_clock_tree_spec
ccopt_design

set_db route_detail_fix_antenna   1
set_db route_with_timing_driven   true
set_db route_with_si_driven       true
set_db design_top_routing_layer    11
set_db design_bottom_routing_layer 1
route_design -global_detail

add_fillers -base_cells {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER

# --- Extracción, timing y verificación ----------------------------------------
extract_rc
write_parasitics -spef_file contador.spef -rc_corner rccorners
set_db timing_analysis_type ocv
time_design -post_route
time_design -post_route -hold

set_db check_drc_report contador.drc.rpt
check_drc
check_connectivity -type all -geometry_connect -error 1000 -warning 50

# --- Potencia y caída IR (Voltus) ---------------------------------------------
set_db power_method static
set_db power_view   wc
set_db power_corner max
set_db power_write_db true
set_db power_write_static_currents true
set_power_output_dir ./run_power
set_default_switching_activity -input_activity 0.2 -period 10.0
report_power -rail_analysis_format VS -out_file ./run_power/contador.rpt

set_rail_analysis_config -method era_static -accuracy xd -analysis_view wc \
    -extraction_tech_file /eda/gsclib045_all_v4.4/gsclib045/qrc/qx/gpdk045.tch \
    -voltage_source_search_distance 50
set_power_data -format current -scale 1 run_power/static_VDD.ptiavg
set_power_pads -net VDD -format xy -file temporizador.pp
report_rail -type net -results_directory ./run_power VDD

# --- Exportación ----------------------------------------------------------------
write_db temporizador
write_netlist contador_netlist2.v -phys -exclude_leaf_cells
write_stream temporizador.gds -map_file /eda/ayudas/gpdkInnovus.map -lib_name DesignLib \
    -merge { /eda/gsclib045_all_v4.4/gsclib045/gds/gsclib045.gds } \
    -uniquify_cell_names -unit 2000 -mode all
defOut -floorplan -netlist -routing contador.def
saveNetlist contador_final.v

# Nota: saveDesign -cellview {...} NO funciona con un diseño cargado desde LEF
# (IMPOAX-1258). La librería OA con el layout se genera importando el GDS:
#   scripts/crear_libreria_layout.sh
