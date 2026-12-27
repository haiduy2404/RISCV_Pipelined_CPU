# 5-Stage Pipelined RISC-V CPU

A 32-bit RISC-V CPU written in SystemVerilog for the DE10-Lite board (Intel MAX 10).

## Pipeline

| Stage | File | Work |
|---|---|---|
| Fetch | `fetch.sv`, `instrmem.sv` | PC and instruction memory |
| Decode | `decoder.sv`, `imm_gen.sv`, `regfile.sv` | Control signals, immediate, register read |
| Execute | `execute.sv`, `alu.sv`, `brc.sv` | ALU, branch compare, jump target |
| Memory | `memory.sv`, `lsu.sv`, `dmem.sv` | Data memory and I/O |
| Writeback | `pipelined.sv` | Selects memory data, ALU result or PC + 4 |

The pipeline registers are `fd_reg.sv`, `de_reg.sv`, `em_reg.sv` and `mw_reg.sv`. The top module of the CPU is `pipelined.sv`.

## Hazards

- **Data:** results in the M and W stages are forwarded to the ALU inputs. The register file also returns the new value when a register is read and written in the same cycle.
- **Load-use:** the pipeline stalls for one cycle.
- **Branch and jump:** resolved in the Execute stage. The three instructions fetched after a taken branch are flushed. It is three and not two because the instruction memory has a clocked read, which adds one cycle.

## Instructions

All RV32I arithmetic, logic, shift, compare, branch and jump instructions, plus `lui`, `auipc`, `lw` and `sw`.

Not supported: byte and halfword load/store, `fence`, `ecall`, `ebreak`.

## Memory map

| Address | Device |
|---|---|
| `0x0000` - `0x03FF` | Data memory, 256 words |
| `0x7000` - `0x700F` | LEDs |
| `0x7010` - `0x701F` | 7-segment displays |
| `0x7020` - `0x702F` | SPI output |

## Simulation

`mem/instr_mem.hex` is a test program that uses every supported instruction and writes each result to the SPI address. Run QuestaSim from the root folder, because the memory file is loaded with a relative path:

```
vlib work
vlog -sv rtl/common/*.sv rtl/core/*.sv testbench/tb_pipelined.sv
vsim -c tb_pipelined -do "run -all; quit"
```

The testbench prints the PC, instruction and outputs every cycle.

## Board

`rtl/top/top_de10_lite.sv` connects the CPU to the LEDs, 7-segment displays and SPI pins of the DE10-Lite, and steps the clock once per second for debugging. This version has only been simulated, not yet tested on the board.

## Tools

SystemVerilog, Quartus Prime, QuestaSim.
