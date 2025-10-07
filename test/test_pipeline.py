import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ClockCycles


def safe_int(sig, default=0):
    """Convert signal to int safely; return default if 'x' or 'z' present."""
    try:
        return int(sig.value)
    except (ValueError, TypeError):
        return default


async def reset(dut, cycles=2):
    """Reset DUT."""
    dut.reset.value = 1
    await ClockCycles(dut.clk, cycles)
    dut.reset.value = 0
    await ClockCycles(dut.clk, 5)


@cocotb.test()
async def test_riscv_pipelined(dut):
    """Testbench for Top module of RISC-V pipelined processor."""

    # Start clock with 10 ns period
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    await reset(dut)

    prev_pc = safe_int(dut.PC_TOP)

    # Header
    cocotb.log.info(
        "Cycle |   PC   | Instruction |    RD1    |    RD2    | ALU_OUT  | DATA_MEM_OUT | REG_WRITE | Zero | Branch"
    )
    cocotb.log.info("-" * 110)

    # Run simulation for a fixed number of cycles
    for cycle in range(40):
        await RisingEdge(dut.clk)

        pc = safe_int(dut.PC_TOP)
        instr = safe_int(dut.INSTRUCTION_TOP)
        RD1 = safe_int(dut.rd1_out)
        RD2 = safe_int(dut.rd2_out)
        alu_out = safe_int(dut.ALU_OUT_TOP)
        mem_out = safe_int(dut.DATA_MEM_OUT_TOP)
        reg_write = safe_int(dut.REG_WRITE_DATA_TOP)
        zero_flag = safe_int(dut.zero_TOP)
        branch_taken = safe_int(dut.branch_taken_TOP)

        # Log current cycle values in decimal
        cocotb.log.info(
            f"{cycle:02d} | {pc:06d} | {instr:010d} | "
            f"{RD1:010d} | {RD2:010d} | {alu_out:010d} | "
            f"{mem_out:010d} | {reg_write:010d} | {zero_flag}     | {branch_taken}"
        )

        # Simple PC increment check
        expected_pc = prev_pc + 4
        if not branch_taken and pc != expected_pc:
            cocotb.log.warning(
                f"[Cycle {cycle}] PC not incrementing correctly: got {pc}, expected {expected_pc}"
            )

        prev_pc = pc

    cocotb.log.info("Simulation finished successfully.")
