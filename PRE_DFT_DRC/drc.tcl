# =========================================================
# DESIGN AND LIBRARY SETUP
# =========================================================
set DESIGN "SYS_TOP"                          ;# Top module name
set FILE_NAME "SYS_TOP_Netlist.v"             ;# Input netlist file
set FILE_PATH "~/Synopsys-DFT-Flow-for-Low-Power-Multi-Clock-System/NETLIST"                    ;# Netlist path
set LIB_PATH "~/Library"                         ;# Library path
set LIB_NAME "saed14lvt_tt0p8v25c.db"         ;# Technology library

remove_design -all                            ;# Remove old loaded designs

set_app_var search_path ". $FILE_PATH $LIB_PATH $search_path" ;# Add search paths
set_app_var target_library "$LIB_PATH/$LIB_NAME"              ;# Set target library
set_app_var link_library "* $LIB_PATH/$LIB_NAME"              ;# Set link library

# =========================================================
# WORK DIRECTORY
# =========================================================
set WORK_DIR "PRE_DFT_DRC_REPORT"             ;# Report directory
file mkdir $WORK_DIR                          ;# Create report folder

# =========================================================
# READ NETLIST
# =========================================================
read_file -format verilog $FILE_NAME          ;# Read synthesized netlist
current_design $DESIGN                        ;# Set current design
link                                          ;# Resolve references

# =========================================================
# SCAN CONFIGURATION
# =========================================================
set_scan_configuration -style multiplexed_flip_flop ;# Set scan style

# =========================================================
# CREATE DFT PORTS
# =========================================================
create_port SI -dir IN                        ;# Scan input
create_port SO -dir OUT                       ;# Scan output
create_port SE -dir IN                        ;# Scan enable
create_port TM -dir IN                        ;# Test mode
create_port Scan_Clock -dir IN                ;# Scan clock
create_port Scan_Reset -dir IN                ;# Scan reset

# =========================================================
# DEFINE DFT SIGNALS
# =========================================================
set_dft_signal -port Scan_Clock \
-type ScanClock -view spec                    ;# Define scan clock

set_dft_signal -port Scan_Reset \
-type Reset -view spec -active_state 0        ;# Define reset signal

set_dft_signal -port TM \
-type TestMode -view spec -active_state 1     ;# Define test mode

set_dft_signal -port SE \
-type ScanEnable -view spec \
-active_state 1 -usage scan                   ;# Define scan enable

set_dft_signal -port SI \
-type ScanDataIn -view spec                   ;# Define scan input

set_dft_signal -port SO \
-type ScanDataOut -view spec                  ;# Define scan output

# =========================================================
# CREATE TEST PROTOCOL
# =========================================================
create_test_protocol -infer_clock -infer_asynch ;# Generate test protocol

# =========================================================
# RUN PRE-DFT DRC
# =========================================================
dft_drc > $WORK_DIR/pre_dft_drc.rpt           ;# Run DFT DRC
