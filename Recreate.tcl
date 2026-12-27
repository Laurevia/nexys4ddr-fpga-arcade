# Run with Vivado 2019.2 from any directory. No board store required.
set pkg [file dirname [file normalize [info script]]]
set src [file join $pkg src]
set project_name arcade
set out [file join $pkg Vivado]
set part xc7a100tcsg324-1
if {[file exists $out]} {error "Vivado folder exists. Work on a copy and rename that folder first."}
if {![llength [get_parts -quiet $part]]} {error "Install Artix-7 device support."}
create_project $project_name $out -part $part
set_property target_language Verilog [current_project]
set_property target_simulator XSim [current_project]
set source_list {}
foreach rel {rtl/arcade_accel.v rtl/arcade_core.v rtl/arcade_top.v rtl/atlas.vh rtl/decimal.v rtl/draw.vh rtl/maze.v rtl/runner.v rtl/space.v rtl/video.v assets/depth.mem assets/digits.mem assets/jump.mem assets/paving.mem assets/pit.mem assets/points.mem assets/scene0.mem assets/scene1.mem assets/scene2.mem assets/scene3.mem assets/scene4.mem assets/scenepal.mem assets/spritepal.mem assets/tiles0.mem assets/tiles1.mem assets/tiles2.mem assets/tiles3.mem assets/wall.mem} {
    lappend source_list [file normalize [file join $src $rel]]
}
add_files -fileset sources_1 -norecurse $source_list
add_files -fileset constrs_1 -norecurse [file join $src arcade.xdc]
add_files -fileset sim_1 -norecurse [file join $src tests/smoke.v]
set hook [file join $src synth_pre.tcl]
add_files -fileset utils_1 -norecurse $hook
set_property STEPS.SYNTH_DESIGN.TCL.PRE $hook [get_runs synth_1]
foreach fs {sources_1 sim_1} {
    set_property include_dirs [list [file normalize [file join $src rtl]]] [get_filesets $fs]
}
set_property top arcade_top [get_filesets sources_1]
set_property top smoke [get_filesets sim_1]
set_property xsim.simulate.runtime 100us [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "PROJECT_CREATED $project_name"
close_project
