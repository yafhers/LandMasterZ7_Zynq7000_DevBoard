# tcl file for creating a Vivado project in the vivado tcl console,
# go in the repo project folder, then source ./tcl/create_project.tcl

# initial message
puts "creating project LandMasterZ7_Test"

# create project
create_project LandMasterZ7_Test ./vivado/
set_property part xc7z010clg400-2 [current_project]

# set language and simulator
set_property Target_Language VHDL [current_project]
set_property simulator_language VHDL [current_project]
set_property target_simulator XSim [current_project]

# import VHDL files
proc add_vhdl_recursive {dir} {
    foreach f [glob -directory $dir *] {
        if {[file isdirectory $f]} {
            add_vhdl_recursive $f
        } elseif {[string match "*.vhd" $f]} {
            add_files $f
        }
    }
}
add_vhdl_recursive ./src
update_compile_order -fileset sources_1

# import testbench files (if any)
if {[llength [glob -nocomplain ./tb/*.vhd]] > 0} {
    add_files -fileset sim_1 [glob ./tb/*.vhd]
}

# add constrain file
add_files -fileset constrs_1 ./constraints/landmasterz7.xdc