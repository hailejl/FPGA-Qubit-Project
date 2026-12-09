# Assumes only SystemVerilog (.sv) files are used
# Format is:
#    Product : List of Dependencies (Use \ at the end of the line for line continuation)
#
# Types of products are:
#    *.rtl.json:  Simulation file
#    *.vcd:  Value Change Dump (signal trace)
#    *.ice40.jpg:  Ice40 synthesis
#    *.aig.jpg:  AIG synthesis
#    *.bin:  bitstream
#    *.edit: Open the preceeding file for editing
#    *.riscv-sim: Simulate the file (using launch.json view; Must config launch.json)
#    *.ice40.dot: Ice40 synthesis in dot format
#    *.rom.txt: Convert a single .s file to assembly format for RISC-V ROM (Does not sanity check; Will remove any lines between <RM> and </RM> tags)
# Products still in alpha testing:
#	 *.placed.svg : Placement data and file viewer (requires webserver be running to view)
#	 *.router.svg : Router data and file viewer (requires webserver be running to view)
#
# A line preceeding a target that starts with a comment can "override" the type of target or the label used in the task
#   With either/both label="..." or type="..." (Types include a dot for the extension, like .edit or .rtl.json)
#   A type of "edit" can be used to open the file in code.
#
# There are also global dependencies that can be used to launch common tasks independent of specific modules or projects:
#   The type="server" can be used to include a task for the FPGA server
#   The type="rebuild" can be usd to include a task for rebuilding the tasks themselves (still need to be refreshed)

# label="1.1 Edit alu.sv" type=".edit"
alu.sv.edit:



# label="1.2 Simulate alu.sv"
products/alu.rtl.json: \
	alu.sv

# label="1.3 alu32 testbench verification"
products/alu32_tb.vcd: \
	alu32_tb.sv \
	alu_tb.sv \
	alu.sv

# label="1.4 alu4 testbench verification"
products/alu4_tb.vcd: \
	alu4_tb.sv \
	alu_tb.sv \
	alu.sv


# label="1.5 alu bitstream"
products/alu.bin: \
	alu_top_reference.sv \
	ledandkey.sv \
	pins.pcf \
	seven_segments_hex.sv \
	risingedge_detector.sv \
	digit_select.sv \
	alu.sv

# label="1.6 Edit register_file.sv" type=".edit"
register_file_reference.sv.edit:

# label="1.7 calculator bitstream"
products/calculator.bin: \
	top.sv \
	ledandkey.sv \
	pins.pcf \
	seven_segments_hex.sv \
	risingedge_detector.sv \
	digit_select.sv \
	register_file_reference.sv \
	timed_enable.sv \
	alu.sv

# label="2.2 Edit alu_top.sv" type=".edit"
alu_top_reference.sv.edit:

# label="2.3 Edit calculator_top.sv" type=".edit"
top.sv.edit:
