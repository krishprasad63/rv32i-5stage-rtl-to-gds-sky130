# RV32I 5-Stage Pipelined Processor: RTL to GDS on SKY130

A 32-bit, five-stage pipelined RISC-V processor, taken from Verilog to a finished chip layout (GDS) with open-source tools and the SkyWater 130 nm process (sky130A).

The final layout passes routing, DRC, LVS, antenna, slew, capacitance and fanout checks with 0 errors. It meets setup and hold timing at 20 MHz at all 9 timing corners. The limits of these checks are listed under "Known limits" below.

![Layout of the chip][chip]

This repository records the whole path, including the runs that failed and how each problem was solved. The original processor, developed and simulated in Xilinx Vivado, is in [riscv-rv32i-processor-mk2][original].

---

## Final result (state S34)

| Item | Value |
| ---- | ----- |
| Process | SkyWater 130 nm, sky130A, sky130_fd_sc_hd cells |
| Clock | 50 ns (20 MHz) |
| Die | 1520 x 1020 um (1.55 mm2) |
| On-chip memory | 1 KB instruction, 4 KB data (three SRAM macros) |
| Flip-flops | 1,276 |
| Total wire length | 1.24 m |
| Power, typical corner | 6.24 mW (tool estimate) |

| Check | Errors |
| ----- | ------ |
| Magic DRC (foundry memory arrays left out) | 0 |
| KLayout DRC | 0 |
| LVS (memories as black boxes) | 0 |
| GDS compare (XOR) | 0 |
| Routing, antenna, disconnected pins, power grid | 0 |
| Setup and hold, 9 corners | 0 |
| Slew, capacitance, fanout, 9 corners | 0 |

| Timing | Worst slack | Corner |
| ------ | ----------- | ------ |
| Setup | +18.37 ns | max_ss_100C_1v60 |
| Hold | +0.041 ns | min_ff_n40C_1v95 |

The layout file is [riscv.gds.gz][gds], the reports are in [reports][reports], and the full story of this step is in [NOTES.md][notes].

---

## Processor

- Five stages: Instruction Fetch, Decode, Execute, Memory Access, Write Back
- Forwarding from EX/MEM and MEM/WB to the Execute stage, also for store data
- Load-use hazard detection with a one-cycle stall
- Flush of the wrong instructions when a branch is taken
- 32 registers, with x0 always zero
- Shift-and-add multiplier for MUL

| Type | Instructions |
| ---- | ------------ |
| Arithmetic | ADD, SUB, ADDI |
| Logical | AND, OR, XOR, ANDI, ORI, XORI |
| Shift | SLL, SRL, SRA, SLLI, SRLI, SRAI |
| Comparison | SLT, SLTI |
| Multiplication | MUL |
| Memory | LW, SW |
| Branch | BEQ, BNE, BLT, BGE |

This is a subset of RV32I (23 instructions) plus MUL. JAL, JALR, LUI, AUIPC, byte and halfword memory access, and unsigned comparisons are not implemented.

---

## From the original core to the chip

| Problem found | Solution |
| ------------- | -------- |
| Synthesis failed because reset and flush shared one asynchronous condition | Reset is checked first, flush second (S04) |
| 33 jump wires had no driver | Tied to zero, because jumps are not implemented (S08) |
| Memories built from flip-flops: 42,281 flip-flops, and routing stopped because of congestion (S10) | Three SRAM macros, 1,276 flip-flops (S13 to S24) |
| 13.6 million Magic DRC errors, all inside the SRAM macros | Traced to foundry memory cell rules and a GDS reading effect. Only the memory arrays are left out of the check, and a planted error is still found (S31 to S33) |
| Slow corner missed 50 ns by 27 ns | One line of the multiplier rewritten, proven equal with a SAT solver (S34) |
| 3,209 slew, 207 capacitance, 85 fanout violations and 10 antenna nets | Measured wire values, repair at three corners, stronger drivers (S34) |

---

## Repository structure

    Design Sources/   Verilog of the processor and two testbenches
    Testbenches/      27 test programs
    states/           One folder per step, S00 to S34

Each main step has its own folder in `states/` and a git tag with the same number. A few numbers in between were reading steps without a tag. Its `NOTES.md` explains the goal, what was run, the evidence, the difficulty, the options, the change, the result and the open points.

| States | Content |
| ------ | ------- |
| S00 to S02 | Original core, all tests in Icarus Verilog, one test program corrected |
| S03 to S06 | First synthesis and the fixes it needed |
| S07 to S12 | Full flow with flip-flop memories, stopped by congestion, and its diagnosis |
| S13 to S18 | Change to SRAM macros, simulation and synthesis |
| S19 to S24 | Placement, clock tree and routing with the macros |
| S25 to S27 | Extraction, timing, first GDS, DRC and LVS |
| S28 to S33 | Study of the remaining violations, Magic DRC brought to 0 |
| S34 | Final clean layout |

The final chip uses the files in `Design Sources/` together with changed copies: the memory and fetch files in `states/S17_both_macros/rtl_copy/` and the multiplier in `states/S34_slew_sweep/mul/V1/`.

---

## Verification

- All 29 test programs pass in Icarus Verilog. 25 check themselves, and the other 4 are checked by the script in `states/S14_verdict_script/`.
- The final routed netlist was simulated next to the original core with these 29 programs and 5 random ones. There were 0 differences.
- As a control, one wrong gate was planted in the netlist. All 5 random programs found it.

These simulations check the function without wire delays. Timing is checked separately with static timing analysis.

---

## Tools

| Task | Tool |
| ---- | ---- |
| Environment | IIC-OSIC-TOOLS 2026.11 (Docker) |
| Flow | LibreLane |
| Synthesis | Yosys |
| Placement, clock tree, routing, timing | OpenROAD, OpenSTA |
| GDS and DRC | Magic, KLayout |
| LVS | Netgen |
| Simulation | Icarus Verilog |
| Original development | Xilinx Vivado |

### Open the layout

Inside the IIC-OSIC-TOOLS container, from the root of this repository:

    gunzip -k states/S34_slew_sweep/final/riscv.gds.gz
    klayout states/S34_slew_sweep/final/riscv.gds

### Repeat the flow

The settings and scripts of every step are in its state folder. Select the process first with `sak-pdk sky130A`. The scripts expect the repository at `/foss/designs/rv32i_rtl2gds`. The final layout was built in several rounds that continue from earlier runs. Those run folders are too large for git, so S34 does not repeat with a single command.

---

## Known limits

- This is a finished core layout, not a chip ready for manufacturing. It has no I/O pads, and its 133 signal pins would need a small serial loader.
- Magic DRC leaves out the two foundry memory arrays, and the spacing at their edges is not checked.
- LVS compares the SRAM macros as black boxes.
- The SRAM timing model exists only for the typical corner.
- Reset must be held while a program is loaded.

## Future work

- New SRAM macros, a serial loader and I/O pads for a real tape-out
- The missing RV32I instructions
- Simulation with real wire delays

---

## Author

**Krish Prasad**, Electronics and Communication Engineering

Contact: krishprasad.kp7@gmail.com

## License

This project is intended for educational, academic and research purposes. Appropriate acknowledgment is appreciated if it is used as a reference.

[chip]: states/S34_slew_sweep/reports/chip.png
[gds]: states/S34_slew_sweep/final/riscv.gds.gz
[reports]: states/S34_slew_sweep/reports
[notes]: states/S34_slew_sweep/NOTES.md
[original]: https://github.com/krishprasad63/riscv-rv32i-processor-mk2
