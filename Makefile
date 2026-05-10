gui:
	quartus fpga &

syn:
	quartus_sh --flow compile fpga

fpga:
	quartus_pgm -c "USB-Blaster" -m JTAG -o "p;output/fpga.sof"

drc:
	quartus_drc fpga

# Simulation settings
SIM_DIR = sim
TB_FILE = lfsr_tb.v
DESIGN_FILES = lfsr.v

sim:
	mkdir -p $(SIM_DIR)
	iverilog -o $(SIM_DIR)/lfsr_sim.out $(TB_FILE) $(DESIGN_FILES)
	vvp $(SIM_DIR)/lfsr_sim.out

# Yosys settings
YOSYS_LOG = yosys.log
TOP_MODULE = fpga_top
DESIGN_FILES = fpga_top.v lfsr.v bin_display.v clkdiv.v ctrl_74hc595.v

synth:
	mkdir -p $(SIM_DIR)
	yosys -p "read_verilog $(DESIGN_FILES); synth -top $(TOP_MODULE); write_verilog $(SIM_DIR)/synth.v" > $(YOSYS_LOG)
	@echo "Synthesis complete for TOP: $(TOP_MODULE). Log saved to $(YOSYS_LOG)"

viz:
	mkdir -p $(SIM_DIR)/png
	yosys -p "read_verilog $(DESIGN_FILES); hierarchy -check -top $(TOP_MODULE); show -format dot -prefix $(SIM_DIR)/all_modules"
	@echo "Splitting and converting modules to PNG..."
	@cd $(SIM_DIR) && awk '/^digraph/ {filename="mod_" ++u ".dot"} {print > filename} /^\}/ {close(filename)}' all_modules.dot
	@for f in $(SIM_DIR)/mod_*.dot; do \
		module_name=$$(grep "digraph" $$f | sed 's/.*\"\(.*\)\".*/\1/' | sed 's/[^a-zA-Z0-9_]/_/g'); \
		dot -Tpng $$f -o $(SIM_DIR)/png/$$module_name.png; \
		rm $$f; \
	done
	@rm -f $(SIM_DIR)/all_modules.dot
	@echo "Success! PNGs generated in $(SIM_DIR)/png/"

clean:
	rm -rf $(SIM_DIR) *.vcd *.lxt *.fst

	rm -rf db incremental_db output fpga.qws greybox_tmp *.bak

	rm -rf *.log

.PHONY: syn fpga clean gui drc sim
