# =========================================================
# DESIGN SETUP
# =========================================================
set DESIGN_NAME "SYS_TOP"                     ;# Top module name
set FILE_NAME "SYS_TOP_Netlist.v"             ;# Input netlist

set FILE_PATH "~/Synopsys-DFT-Flow-for-Low-Power-Multi-Clock-System/NETLIST" ;# Netlist path
set LIB_PATH "~/Library"           ;# Library path
set LIB_NAME "saed14lvt_tt0p8v25c.db"         ;# Technology library

remove_design -all                            ;# Remove old designs

set_app_var search_path ". $FILE_PATH $LIB_PATH $search_path" ;# Add search paths
set_app_var target_library "$LIB_PATH/$LIB_NAME"              ;# Set target library
set_app_var link_library "* $LIB_PATH/$LIB_NAME"              ;# Set link library

# =========================================================
# WORK DIRECTORY
# =========================================================
set WORK_DIR "${DESIGN_NAME}_SCAN"            ;# Output directory

file mkdir $WORK_DIR                          ;# Create work directory
file mkdir $WORK_DIR/reports                  ;# Create reports directory
file mkdir $WORK_DIR/output                   ;# Create output directory

define_design_lib WORK -path "./$WORK_DIR"   ;# Define WORK library

# =========================================================
# READ NETLIST
# =========================================================
read_file -format verilog $FILE_NAME          ;# Read synthesized netlist
current_design $DESIGN_NAME                   ;# Set current design
link                                          ;# Resolve references

# =========================================================
# INITIAL REPORTS
# =========================================================
report_hierarchy > $WORK_DIR/reports/pre_hierarchy.rpt ;# Hierarchy report
report_design > $WORK_DIR/reports/pre_design.rpt       ;# Design report
report_area > $WORK_DIR/reports/pre_area.rpt           ;# Area report
report_qor > $WORK_DIR/reports/pre_qor.rpt             ;# QoR report
report_power > $WORK_DIR/reports/pre_power.rpt         ;# Power report
report_reference > $WORK_DIR/reports/pre_reference.rpt ;# Reference report
report_resources > $WORK_DIR/reports/pre_resources.rpt ;# Resource report
report_cell > $WORK_DIR/reports/pre_cell.rpt           ;# Cell report
report_net > $WORK_DIR/reports/pre_net.rpt             ;# Net report
report_clock > $WORK_DIR/reports/pre_clock.rpt         ;# Clock report

# =========================================================
# SCAN CONFIGURATION
# =========================================================
set_scan_configuration -style multiplexed_flip_flop ;# Set scan style
set_scan_configuration -clock_mixing no_mix         ;# Disable clock mixing
set_scan_configuration -replace true                ;# Replace flops with scan flops
set_scan_configuration -max_length 100              ;# Max scan chain length
set_scan_configuration -chain_count 4               ;# Number of scan chains

# =========================================================
# CREATE DFT PORTS
# =========================================================
create_port ScanClock -direction in     ;# Scan clock
create_port ScanReset -direction in     ;# Scan reset
create_port ScanEnable -direction in    ;# Scan enable
create_port TestMode -direction in      ;# Test mode

create_port "ScanIn[4]" -direction in   ;# Scan input 4
create_port "ScanIn[3]" -direction in   ;# Scan input 3
create_port "ScanIn[2]" -direction in   ;# Scan input 2
create_port "ScanIn[1]" -direction in   ;# Scan input 1
create_port "ScanIn[0]" -direction in   ;# Scan input 0

create_port "ScanOut[4]" -direction out ;# Scan output 4
create_port "ScanOut[3]" -direction out ;# Scan output 3
create_port "ScanOut[2]" -direction out ;# Scan output 2
create_port "ScanOut[1]" -direction out ;# Scan output 1
create_port "ScanOut[0]" -direction out ;# Scan output 0

# =========================================================
# DEFINE DFT SIGNALS
# =========================================================
set_dft_signal -view existing_dft -type ScanClock -port ScanClock -timing {45 55} ;# Define scan clock
set_dft_signal -view spec -type TestData -port ScanClock                           ;# Define clock as test data

set_dft_signal -view existing_dft -type Reset -port ScanReset -active_state 0      ;# Define reset
set_dft_signal -view spec -type TestData -port ScanReset -active_state 0           ;# Define reset test data

set_dft_signal -view spec -type ScanEnable -port ScanEnable \
-active_state 1 -usage scan                                                         ;# Define scan enable

set_dft_signal -view spec -type TestMode -port TestMode -active_state 1            ;# Define test mode

set_dft_signal -view spec -type ScanDataIn -port [get_ports "ScanIn*"]             ;# Define scan inputs
set_dft_signal -view spec -type ScanDataOut -port [get_ports "ScanOut*"]           ;# Define scan outputs

# =========================================================
# LOAD CONSTRAINTS
# =========================================================
source cons.tcl                               ;# Read timing constraints

# =========================================================
# ENABLE AUTOFIX
# =========================================================
set_dft_configuration -test_points enable    ;# Enable test points
set_dft_configuration -fix_clock enable      ;# Enable clock fixing
set_dft_configuration -fix_reset enable      ;# Enable reset fixing
set_dft_configuration -fix_set enable        ;# Enable set fixing

# =========================================================
# AUTOFIX CONFIGURATION
# =========================================================
set_autofix_configuration -type clock \
-test_data ScanClock -control_signal TestMode ;# Clock autofix

set_autofix_configuration -type reset \
-method mux -test_data ScanReset -control_signal TestMode ;# Reset autofix

set_autofix_configuration -type set \
-method mux -test_data ScanReset -control_signal TestMode ;# Set autofix

# =========================================================
# FORCE TEST MODE
# =========================================================
set_case_analysis 1 [get_ports TestMode]     ;# Force test mode active

# =========================================================
# CREATE TEST PROTOCOL
# =========================================================
create_test_protocol -infer_clock -infer_asynch ;# Generate test protocol

# =========================================================
# DFT REPORTS
# =========================================================
report_dft_configuration > $WORK_DIR/reports/dft_configuration.rpt     ;# DFT config report
report_autofix_configuration > $WORK_DIR/reports/autofix_configuration.rpt ;# Autofix report

# =========================================================
# PREVIEW DFT
# =========================================================
preview_dft > $WORK_DIR/reports/preview_dft.rpt ;# Preview scan insertion

# =========================================================
# PRE-DFT DRC
# =========================================================
dft_drc > $WORK_DIR/reports/pre_dft_drc.rpt ;# Run pre-DFT DRC

# =========================================================
# INSERT DFT
# =========================================================
insert_dft                                   ;# Insert scan chains

# =========================================================
# INCREMENTAL COMPILE
# =========================================================
compile -incremental                         ;# Optimize after DFT insertion

# =========================================================
# POST-DFT DRC
# =========================================================
dft_drc > $WORK_DIR/reports/post_dft_drc.rpt ;# Run post-DFT DRC

# =========================================================
# SCAN REPORTS
# =========================================================
report_scan_chain > $WORK_DIR/reports/scan_chain.rpt ;# Scan chain report
report_scan_path -view existing_dft > $WORK_DIR/reports/scan_path.rpt ;# Scan path report

# =========================================================
# FINAL REPORTS
# =========================================================
report_timing -max_paths 50 -delay_type max > $WORK_DIR/reports/post_timing_setup.rpt ;# Setup timing
report_timing -max_paths 50 -delay_type min > $WORK_DIR/reports/post_timing_hold.rpt  ;# Hold timing
report_qor > $WORK_DIR/reports/post_qor.rpt                     ;# QoR report
report_area > $WORK_DIR/reports/post_area.rpt                   ;# Area report
report_power > $WORK_DIR/reports/post_power.rpt                 ;# Power report
report_design > $WORK_DIR/reports/post_design.rpt               ;# Design report
report_cell > $WORK_DIR/reports/post_cell.rpt                   ;# Cell report
report_reference > $WORK_DIR/reports/post_reference.rpt         ;# Reference report
report_resources > $WORK_DIR/reports/post_resources.rpt         ;# Resource report
report_net > $WORK_DIR/reports/post_net.rpt                     ;# Net report
report_clock > $WORK_DIR/reports/post_clock.rpt                 ;# Clock report
report_constraint -all_violators > $WORK_DIR/reports/post_constraint.rpt ;# Constraint violations

# =========================================================
# WRITE OUTPUTS
# =========================================================
write -format verilog -hierarchy \
-output $WORK_DIR/output/${DESIGN_NAME}_Scan_Inserted_Netlist.v ;# Write scan netlist

write -format verilog -hierarchy \
-output ../NETLIST/${DESIGN_NAME}_Scan_Inserted_Netlist.v       ;# Copy scan netlist

write_file -format ddc -hierarchy \
-output $WORK_DIR/output/${DESIGN_NAME}_scan.ddc                ;# Write DDC file

write_test_protocol \
-output $WORK_DIR/output/${DESIGN_NAME}.spf                     ;# Write SPF file
