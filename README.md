# MIPS32 Pipeline Processor Implementation

![VHDL](https://img.shields.io/badge/VHDL-Hardware%20Description%20Language-blue?style=for-the-badge)
![FPGA](https://img.shields.io/badge/FPGA-Digital%20Design-orange?style=for-the-badge)
![MIPS32](https://img.shields.io/badge/MIPS32-Processor%20Architecture-green?style=for-the-badge)

<p align="center">
  <img src="images/schema_procesorului_pipeline.jpg" width="900">
</p>

## Description

This project implements a **32-bit MIPS pipelined processor** designed using **VHDL** and tested on an FPGA board.  
The processor follows the classic **5-stage pipeline architecture**, allowing multiple instructions to be executed simultaneously in different stages of the pipeline. The design includes the implementation of control signals, pipeline registers, branching logic, and memory operations.  
Additional instructions were integrated into the architecture, requiring modifications in the control logic and pipeline stages.  
The project demonstrates fundamental computer architecture concepts such as instruction pipelining, control signal propagation, and hardware-level implementation of a processor datapath.

## Pipeline Architecture

The processor is organized into the following pipeline stages:

| Stage | Description |
|-|-|
| IF | Instruction Fetch - reads instructions from instruction memory |
| ID | Instruction Decode - decodes instruction and reads registers |
| EX | Execute - performs ALU operations and calculates branch addresses |
| MEM | Memory Access - accesses data memory for load/store instructions |
| WB | Write Back - writes results back to the register file |

Pipeline registers are used between stages to store intermediate results and control signals.

Examples include:

- IF/ID
- ID/EX
- EX/MEM
- MEM/WB

These registers propagate both **data signals and control signals** across the pipeline stages.


## Processor Datapath

<p align="center">
  <img src="images/rtl_schematic.png" width="1000">
</p>

The datapath integrates:

- Program Counter (PC)
- Instruction Memory
- Register File
- ALU
- Data Memory
- Control Unit
- Pipeline Registers

The RTL schematic illustrates the complete processor structure, including pipeline registers and signal connections between modules.


## Implemented Instructions

The processor supports several types of instructions.

### R-type
- ADD
- SUB
- AND
- OR
- XOR
- SLT

### I-type
- LW
- SW
- BEQ
- BNE
- BGEZ

### J-type
- JUMP


Some instructions required additional control logic.  
For example:
- **BNE** and **BGEZ** required additional **AND gates in the MEM stage**.
- These signals were connected together with the **Branch signal through an OR gate** in order to correctly determine the next value of the Program Counter.


## Branch Logic

Branch instructions are evaluated in the **MEM stage**.  
Additional control signals were introduced:
- `Br_ne`
- `Br_gez`

These signals are generated in the **Main Control Unit** and propagated through the pipeline registers until the MEM stage where the branch decision is made.


## Technologies
- VHDL
- FPGA
- Digital Logic Design
- MIPS32 Architecture

Tools used:
- Vivado / Xilinx tools
- FPGA development board


## Project Structure
```
MIPS32-Pipeline/
│
├── IFetch.vhd # Instruction Fetch stage
├── ID.vhd # Instruction Decode stage
├── EX.vhd # Execute stage
├── MEM.vhd # Memory stage
├── UC.vhd # Control Unit
│
├── SSD.vhd # Seven segment display module
├── mpg.vhd # Button control module
│
├── test_env.vhd # Top level test environment
│
└── test_env.bit # FPGA bitstream
```

## Features

- 5-stage pipelined processor
- Full datapath implementation
- Control unit with multiple instruction types
- Branch instruction support
- Additional branch instructions (`BNE`, `BGEZ`)
- FPGA implementation and testing
- Seven-segment display debugging


## Testing
To validate the functionality of the pipelined processor, a small assembly test program was implemented and executed on the FPGA board.  
The program was designed to verify correct instruction execution and to observe the behavior of the pipeline.  
Two versions of the program were tested:

- **Before hazard resolution**, where instruction dependencies required manual spacing between instructions.
<p align="center">
  <img src="images/program_before_hazard_solving.png" width="1000">
</p>

- **After hazard resolution**, where the processor handled instruction dependencies correctly without requiring additional delays.
<p align="center">
  <img src="images/program_after_hazard_solving.png" width="1000">
</p>

This allowed verification of the correct operation of the pipeline and the improvements brought by hazard handling.


## Author
Francesca Lara Szarka  
Computer Science Student  
Technical University of Cluj-Napoca















