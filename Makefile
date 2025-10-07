# ============================================
# Makefile for RISC-V Pipelined Processor
# ============================================

PROJECT = riscv_pipelined

SOURCES = \
src/ALU.v \
src/clk.v \
src/Control_Unit.v \
src/DataMem.v \
src/EX_Mux.v \
src/EX_stage.v \
src/Hazard_Unit.v \
src/IF_ID_stage.v \
src/imm.v \
src/Instruction_Mem.v \
src/Mem_stage.v \
src/PC_incre.v \
src/PCSelect.v \
src/Reg_File.v \
src/Write_back.v \
src/WriteBack_stage.v \
src/Top.v

# COCOTB variables
export COCOTB_REDUCED_LOG_FMT=1
export PYTHONPATH := test:$(PYTHONPATH)
export LIBPYTHON_LOC=$(shell cocotb-config --libpython)

all: test_pipeline

test_pipeline:
	rm -rf sim_build/
	mkdir sim_build/
	iverilog -o sim_build/sim.vvp -s Top -s dump -g2012 src/ALU.v src/clk.v src/Control_Unit.v src/DataMem.v src/EX_Mux.v src/EX_stage.v src/Hazard_Unit.v src/IF_ID_stage.v src/imm.v src/Instruction_Mem.v src/Mem_stage.v src/PC_incre.v src/PCSelect.v src/Reg_File.v src/Write_back.v src/WriteBack_stage.v src/Top.v test/dump.v
	PYTHONOPTIMIZE=${NOASSERT} MODULE=test.test_pipeline vvp -M $$(cocotb-config --prefix)/cocotb/libs -m libcocotbvpi_icarus sim_build/sim.vvp
	! grep failure results.xml

show_waveform: Top.vcd
	gtkwave Top.vcd

# general recipes
lint:
	verible-verilog-lint scr/*v --rules_config verible.rules

clean:
	rm -rf *vcd sim_build test/__pycache__ results.xml

.PHONY: clean


