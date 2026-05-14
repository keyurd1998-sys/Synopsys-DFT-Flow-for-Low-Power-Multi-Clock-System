# =========================================================
# Top Design and Library Setup
# =========================================================
set DESIGN_NAME "SYS_TOP"                     ;# Top module name
set FILE_PATH "~/Synopsys-DFT-Flow-for-Low-Power-Multi-Clock-System/RTL" ;# RTL file path
set LIB_PATH "~/Library"          ;# Library path
set LIB_NAME "saed14lvt_tt0p8v25c.db"        ;# Technology library

# =========================================================
# Environment Setup
# =========================================================
remove_design -all                           ;# Remove old loaded designs
set_app_var search_path ". $FILE_PATH $LIB_PATH $search_path" ;# Add search paths
set_app_var target_library "$LIB_PATH/$LIB_NAME"              ;# Set target library
set_app_var link_library "* $LIB_PATH/$LIB_NAME"              ;# Set link library

# =========================================================
# Work Directory Setup
# =========================================================
set WORK_DIR "${DESIGN_NAME}_synth"          ;# Output directory
file mkdir $WORK_DIR/Report                  ;# Create report folder
file mkdir $WORK_DIR/NETLIST                 ;#Create NETLIST folder
file mkdir ../NETLIST                        ;#Create Common Netlist Directory 
define_design_lib WORK -path "./$WORK_DIR"  ;# Define WORK library

# =========================================================
# RTL Read and Elaboration
# =========================================================
analyze -format sverilog [glob $FILE_PATH/*] ;# Read RTL files
elaborate $DESIGN_NAME                       ;# Elaborate top module
link                                         ;# Resolve references
check_design                                 ;# Check design consistency

# =========================================================
# Read Constraints
# =========================================================
source cons.tcl                              ;# Read constraints file

# =========================================================
# Run Synthesis
# =========================================================
compile                                      ;# Perform synthesis

# =========================================================
# Generate Reports
# =========================================================
report_hierarchy > "${WORK_DIR}/report/rpt_hierarchy.txt" ;# Hierarchy report
report_area      > "${WORK_DIR}/report/rpt_area.txt"      ;# Area report
report_timing    > "${WORK_DIR}/report/rpt_timing.txt"    ;# Timing report
report_qor       > "${WORK_DIR}/report/rpt_qor.txt"       ;# QoR report
report_power     > "${WORK_DIR}/report/rpt_power.txt"     ;# Power report
report_design    > "${WORK_DIR}/report/rpt_design.txt"    ;# Design report
report_cell      > "${WORK_DIR}/report/rpt_cell.txt"      ;# Cell usage report
report_reference > "${WORK_DIR}/report/rpt_reference.txt" ;# Reference report
report_resources > "${WORK_DIR}/report/rpt_resources.txt" ;# Resource report
report_clock     > "${WORK_DIR}/report/rpt_clock.txt"     ;# Clock report
report_net       > "${WORK_DIR}/rpt_net.txt"              ;# Net report

# =========================================================
# Write Output Files
# =========================================================
write -format verilog -hierarchy -output "${WORK_DIR}/${DESIGN_NAME}_Netlist.v" ;# Write synthesized netlist
write -format verilog -hierarchy -output "../NETLIST/${DESIGN_NAME}_Netlist.v"  ;# Copy netlist to NETLIST folder
write -format ddc -hierarchy -output "${WORK_DIR}/${DESIGN_NAME}.ddc"            ;# Write DDC database
