################################################################################
# Project  : Hardware-Accelerated MJPEG on PYNQ-Z2
# File     : pynq_z2.xdc
# Author   : Bahar Ates
# Company  : 
# Created  : February 2026
#
# Description:
#   Pin assignment and timing constraints for the PYNQ-Z2 board.
#   Target device: xc7z020clg400-1
#
# This file covers:
#     - System clock
#     - GPIO debug pins (optional)
#     - Timing constraints for the DCT pipeline
################################################################################

# System clock (125 MHz from PS)
create_clock -period 8.000 -name clk_fpga_0 [get_ports clk_fpga_0]

################################################################################
# False path constraints
################################################################################
# set_false_path -from [get_cells ...] -to [get_cells ...]

################################################################################
# Timing exceptions for BRAM-based transpose buffer
################################################################################
# set_multicycle_path 2 -setup -from [get_cells u_dct/u_transpose_bram*]

################################################################################
# PYNQ-Z2 onboard LEDs 
# LD0 = H17, LD1 = K17, LD2 = J18, LD3 = G15
################################################################################
# set_property PACKAGE_PIN H17 [get_ports {debug_led[0]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {debug_led[0]}]

################################################################################
# PYNQ-Z2 Pmod JA 
################################################################################
# set_property PACKAGE_PIN Y18  [get_ports {pmod_ja[0]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {pmod_ja[0]}]
