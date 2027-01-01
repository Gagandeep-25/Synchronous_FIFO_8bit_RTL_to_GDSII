# 8-bit Synchronous FIFO | RTL to GDSII

`FIFO` · `VERILOG` · `SVA` · `SKY130` · `OPENROAD`

Eight-entry byte FIFO with a queue-based SystemVerilog checker, assertions and SKY130 layout artifacts.

## How it works

A synchronous active-low reset clears pointers, count and registered output. Three-bit pointers wrap naturally. Four-bit occupancy distinguishes empty from full when pointers coincide. Only accepted operations advance pointers.

**Requests → Acceptance logic → Pointer and count updates**

[Start with the source](RTL_design/fifo.v) · [Related implementation](Verification/fifo_tb.sv)

## Clock-edge contract

At rising clk with rst high, read acceptance is rd AND nonempty. Write acceptance is wr AND (nonfull OR accepted read). A blocked read retains data_out. Memory contents are not reset.

| Before | wr, rd | Accepted | After | Registered output |
|---|---|---|---|---|
| Empty | 1, 1 | Write only | 1 | Held |
| 1–7 | 1, 1 | Both | Unchanged | Old head |
| Full | 1, 0 | Neither | 8 | Held |
| Full | 1, 1 | Both | 8 | Old head |
| Any | rst low | Reset | 0 | Zero |

At full occupancy the pointers coincide. Nonblocking assignments read the pre-write byte. A replacement RAM must support this same-address behavior or provide equivalent logic.

| Requirement | Implemented check | Evidence still needed |
|---|---|---|
| Flags and count | SVA range, increment, decrement and stability | Assertion attempt counts |
| Pointer wrap | Pointer properties and wrap sequences | Non-vacuous hit report |
| Ordering | Queue pop before push, directed traffic and 100 random iterations | Seeded transcript and boundary cross coverage |

## Implementation evidence

| Stage | Repository summary |
|---|---|
| [Mapping](Synthesis/logs.txt) | SKY130 medium-speed sky130_fd_sc_ms, 224 cells, 4561.83 µm², setup +6.950 ns and hold −0.140 ns |
| [Physical design](PD/PnR/PnR.tcl) | Liberty TT 25 °C 1.80 V, met1/4/5 power grid, placement, clock tree synthesis and routing |
| [Placement and routing](PD/PnR/PnR_logs.txt) | 115.515 µm square die, 8545.046 µm² core, 5292 µm² design, 248 reported cells |
| [Timing](PD/STA/STA_reports.txt) | 100 MHz target, 10 ns period, +6.140 ns setup slack, zero reported hold violations |
| [Physical checks](PD/PV/PV_reports.txt) | Summary reports zero DRC and antenna violations and matching LVS. Raw signoff decks and transcripts are unavailable. |
| [Stream file](GDSII/layout_ffe2ef1d-73fb-401b-99a4-cc263c165876.gds) | Layout artifact, no measured silicon frequency |

**Consistency checks.** 5292 / 8545.046 gives 61.93%, close to the stated 62%. The listed 224 initial cells plus 8 slew and 9 CTS buffers total 241. Seven of the stated 248 need reconciliation. The pre-layout hold failure and later zero violations refer to different stages.

The 2.126 ns synthesis delay gives 470.37 MHz by reciprocal, close to the reported 470.5 MHz. The routing summary lists 392.5 MHz (2.548 ns). The STA example instead gives 9.89 − 3.75 = 6.14 ns on an input path with 2 ns external delay. Subtracting that slack from 10 ns gives 3.86 ns (259.1 MHz) under fixed assumptions. This path alone cannot establish Fmax. Reproduce the routing figure with the original constraints, corner and limiting path before citing it as achieved.

The PnR script needs a mapped Verilog netlist, SDC and local PDK paths. The first two inputs are absent from this snapshot. The archived layout supports inspection, while a complete rebuild needs those inputs.

## Reproduction notes

Example for Questa with concurrent SVA enabled, from the repository root. Inspect the final error count.

```sh
vlib work
vlog -sv RTL_design/fifo.v Verification/fifo_tb.sv
vsim -c fifo_tb -do "run -all; quit -f"
```

## Suggested validation

Fill with 00 through 07, then request both operations with AA. Expect output 00, count eight and drain order 01 through 07 then AA.

## Review note

The bench derives acceptance from DUT occupancy. Add an independent queue-size predictor and compare count after every edge to isolate count errors.

[View the existing project image](Architecture/image.png)

---

[Gagandeep L S](https://github.com/Gagandeep-25) · [Project files](https://github.com/Gagandeep-25/Synchronous_FIFO_8bit_RTL_to_GDSII)

[License](LICENSE)

---

<details>
<summary>Original project notes and supporting material</summary>

![Verilog](https://img.shields.io/badge/RTL-Verilog-blue)
![SystemVerilog](https://img.shields.io/badge/Verification-SystemVerilog-orange)
![SVA](https://img.shields.io/badge/Assertions-SVA-purple)
![Technology](https://img.shields.io/badge/Technology-SKY130-green)
![Flow](https://img.shields.io/badge/ASIC-RTL%20to%20GDSII-red)
![DRC](https://img.shields.io/badge/DRC-PASS-brightgreen)
![LVS](https://img.shields.io/badge/LVS-PASS-brightgreen)
![License](https://img.shields.io/badge/License-MIT-yellow)

## Overview

This project demonstrates the complete ASIC design flow of an **8-bit, 8-depth Synchronous First-In-First-Out (FIFO) memory**, starting from RTL development and functional verification through logic synthesis, physical design, static timing analysis, physical verification and final GDSII generation.

The FIFO is implemented in Verilog and verified using a self-checking SystemVerilog testbench incorporating SystemVerilog Assertions (SVA), randomized stimulus and a queue-based reference model.

The physical implementation targets the **SkyWater 130 nm (SKY130) Process Design Kit**, using the `sky130_fd_sc_ms` medium-speed standard cell library.

The project demonstrates practical understanding of both front-end and back-end ASIC design methodologies.

---

## Key Highlights

- Synthesizable Verilog RTL implementation
- 8-bit data width with 8 memory locations
- Single-clock synchronous architecture
- Active-low synchronous reset
- Independent read and write pointers
- Simultaneous read and write operations
- Overflow and underflow protection
- Circular buffer implementation
- Self-checking SystemVerilog testbench
- 17 SystemVerilog Assertions
- Queue-based reference model
- Directed and randomized verification
- Technology-mapped logic synthesis
- Floorplanning, placement, CTS and routing
- Post-layout Static Timing Analysis
- DRC, LVS and antenna verification
- Final GDSII layout generation

---

## Implementation Results

| Parameter | Reported Result |
|---|---|
| Technology Node | 130 nm |
| PDK | SkyWater SKY130 |
| Standard Cell Library | sky130_fd_sc_ms |
| Target Frequency | 100 MHz |
| Target Clock Period | 10 ns |
| Pre-layout Maximum Frequency | 470.5 MHz |
| Post-layout Maximum Frequency | 392.5 MHz |
| Post-layout Setup Slack | +6.140 ns |
| Total Negative Slack | 0.000 ns |
| Post-layout Hold Violations | 0 |
| Synthesis Cell Count | 224 |
| Final Standard Cell Count | 248 |
| Core Area | 8545.046 µm² |
| Final Design Area | 5292.000 µm² |
| Final Core Utilization | 62.0% |
| DRC Violations | 0 |
| LVS | PASS |
| Antenna Violations | 0 |
| GDSII Generation | Completed |

> Results are taken from the synthesis, physical design and verification reports available in this repository. Maximum frequencies are reported estimates. The design target is 100 MHz.

---

## Table of Contents

- [Design Specifications](#design-specifications)
- [FIFO Architecture](#fifo-architecture)
- [Interface Description](#interface-description)
- [Functional Operation](#functional-operation)
- [RTL Implementation](#rtl-implementation)
- [Functional Verification](#functional-verification)
- [SystemVerilog Assertions](#systemverilog-assertions)
- [RTL to GDSII Flow](#rtl-to-gdsii-flow)
- [Logic Synthesis](#logic-synthesis)
- [Physical Design](#physical-design)
- [Static Timing Analysis](#static-timing-analysis)
- [Physical Verification](#physical-verification)
- [GDSII Generation](#gdsii-generation)
- [Repository Structure](#repository-structure)
- [Running the Simulation](#running-the-simulation)
- [Future Enhancements](#future-enhancements)

---

## Design Specifications

| Specification | Description |
|---|---|
| Design Name | fifo |
| FIFO Type | Synchronous FIFO |
| RTL Language | Verilog |
| Verification Language | SystemVerilog |
| Data Width | 8 bits |
| FIFO Depth | 8 entries |
| Total Storage Capacity | 64 bits |
| Read Pointer Width | 3 bits |
| Write Pointer Width | 3 bits |
| Occupancy Counter Width | 4 bits |
| Clocking Scheme | Positive-edge triggered |
| Reset | Active-low synchronous |
| Read Output | Registered |
| Storage Architecture | Circular buffer |
| Overflow Protection | Supported |
| Underflow Protection | Supported |
| Simultaneous Read and Write | Supported |

---

## FIFO Architecture

![FIFO Architecture](Architecture/image.png)

The FIFO consists of five primary functional blocks.

### 1. Memory Array

An 8 × 8-bit memory array stores incoming data.

```verilog
reg [7:0] mem [0:7];
```

The memory provides a total storage capacity of 64 bits.

### 2. Write Pointer

The write pointer identifies the memory location where the next valid input data will be stored.

- Increments after every accepted write.
- Remains unchanged during invalid write requests.
- Wraps around automatically from address 7 to 0.

### 3. Read Pointer

The read pointer identifies the memory location containing the oldest unread data.

- Increments after every accepted read.
- Remains unchanged during invalid read requests.
- Wraps around automatically from address 7 to 0.

### 4. Occupancy Counter

A 4-bit counter tracks the number of valid entries currently stored in the FIFO.

The counter operates within the range of 0 to 8 and distinguishes between full and empty conditions when the read and write pointers are equal.

### 5. Status and Control Logic

The control logic determines whether incoming read and write requests can be accepted.

```verilog
assign empty = (fifo_cnt == 0);
assign full  = (fifo_cnt == 8);

assign rd_en = rd && !empty;
assign wr_en = wr && (!full || rd_en);
```

This implementation permits a simultaneous read and write when the FIFO is full, maintaining throughput without exceeding the available storage capacity.

[View Architecture Documentation](Architecture/architecture.txt)

---

## Interface Description

| Signal | Direction | Width | Description |
|---|---|---|---|
| `clk` | Input | 1 | System clock |
| `rst` | Input | 1 | Active-low synchronous reset |
| `wr` | Input | 1 | Write request |
| `rd` | Input | 1 | Read request |
| `data_in` | Input | 8 | Input data |
| `data_out` | Output | 8 | Registered output data |
| `empty` | Output | 1 | Indicates an empty FIFO |
| `full` | Output | 1 | Indicates a full FIFO |
| `fifo_cnt` | Output | 4 | Number of valid stored entries |

### Internal Signals

| Signal | Width | Purpose |
|---|---|---|
| `wr_ptr` | 3 bits | Write address pointer |
| `rd_ptr` | 3 bits | Read address pointer |
| `wr_en` | 1 bit | Accepted write operation |
| `rd_en` | 1 bit | Accepted read operation |
| `mem` | 8 × 8 bits | FIFO storage |

---

## Functional Operation

All operations are synchronized to the positive edge of the clock.

### Operation Table

| Reset | WR | RD | FIFO Condition | Operation | Counter |
|---|---|---|---|---|---|
| 0 | X | X | Any | Reset | 0 |
| 1 | 0 | 0 | Any | Idle | Unchanged |
| 1 | 1 | 0 | Not Full | Write | +1 |
| 1 | 0 | 1 | Not Empty | Read | -1 |
| 1 | 1 | 0 | Full | Write Blocked | Unchanged |
| 1 | 0 | 1 | Empty | Read Blocked | Unchanged |
| 1 | 1 | 1 | Partially Filled | Read and Write | Unchanged |
| 1 | 1 | 1 | Full | Read and Write | Unchanged |
| 1 | 1 | 1 | Empty | Write Only | +1 |

### Reset Operation

When `rst` is asserted low at the rising edge of the clock:

- Read pointer resets to zero.
- Write pointer resets to zero.
- FIFO counter resets to zero.
- Output data resets to zero.
- Empty flag is asserted.
- Full flag is deasserted.

The memory array is not explicitly cleared during reset. Previously stored contents become logically invalid because the occupancy counter is cleared.

### Write Operation

A valid write stores `data_in` at the address indicated by `wr_ptr`.

The write pointer increments, and the occupancy counter increases unless a simultaneous read is accepted.

### Read Operation

A valid read transfers the oldest stored data to `data_out`.

The read pointer increments, and the occupancy counter decreases unless a simultaneous write is accepted.

### Simultaneous Read and Write

The FIFO supports concurrent read and write operations within the same clock cycle.

| Condition | Behavior |
|---|---|
| Empty | Write accepted, read blocked |
| Partially Filled | Both operations accepted |
| Full | Both operations accepted |

When full, the existing oldest word is read while the incoming word replaces the consumed entry.

### Example Transaction

| Clock Cycle | Operation | Data In | Data Out | FIFO Count |
|---|---|---|---|---|
| 1 | Reset | -- | 0x00 | 0 |
| 2 | Write | 0xA1 | 0x00 | 1 |
| 3 | Write | 0xB2 | 0x00 | 2 |
| 4 | Write | 0xC3 | 0x00 | 3 |
| 5 | Read | -- | 0xA1 | 2 |
| 6 | Read + Write | 0xD4 | 0xB2 | 2 |
| 7 | Read | -- | 0xC3 | 1 |
| 8 | Read | -- | 0xD4 | 0 |

The example illustrates FIFO ordering and registered output behavior.

---

## RTL Implementation

The RTL is organized into separate sequential blocks for:

- Occupancy counter management
- Read and write pointer management
- Memory write operations
- Registered read operations

### Counter Logic

```verilog
case({wr_en, rd_en})
    2'b10: fifo_cnt <= fifo_cnt + 1'b1;
    2'b01: fifo_cnt <= fifo_cnt - 1'b1;
    default: fifo_cnt <= fifo_cnt;
endcase
```

Using accepted operations instead of raw requests ensures that invalid transactions do not corrupt the occupancy counter.

### Design Considerations

- Non-blocking assignments for sequential logic
- Single clock domain
- Natural pointer wrap-around
- Independent read and write control
- Registered output for synchronous data transfer
- Occupancy-based status generation

[View RTL Source Code](RTL_design/fifo.v)

---

## Functional Verification

The FIFO is verified using a self-checking SystemVerilog testbench containing directed stimulus, randomized transactions, concurrent assertions and a queue-based reference model.

### Verification Architecture

```mermaid
flowchart TD
    A[Directed and Random Stimulus] --> B[Driver]
    B --> C[FIFO DUT]
    B --> D[Reference Queue]
    C --> E[Scoreboard]
    D --> E
    C --> F[SystemVerilog Assertions]
    E --> G[Verification Report]
    F --> G
```

### Verification Components

| Component | Function |
|---|---|
| Clock Generator | Generates the simulation clock |
| Reset Generator | Initializes the DUT |
| Driver | Applies input transactions |
| Reference Queue | Models expected FIFO behavior |
| Scoreboard | Compares expected and actual results |
| Assertions | Checks design properties |
| Monitor | Displays signal activity |
| Error Counter | Tracks verification failures |
| VCD Generator | Dumps simulation waveforms |

### Verification Methodology

The testbench maintains a SystemVerilog queue as a reference model.

```systemverilog
logic [7:0] queue[$];
```

For each accepted transaction, the reference model tracks the expected FIFO contents.

During read operations, the expected data is compared against the DUT output. The FIFO occupancy counter is also compared against the reference queue size.

Stimulus is applied on the negative edge of the clock to separate input driving from the DUT's positive-edge sequential logic.

### Test Scenarios

| Test Case | Verification Objective |
|---|---|
| Reset Test | Verify initialization |
| Empty Read | Verify underflow protection |
| Sequential Writes | Verify memory storage |
| FIFO Fill | Verify full flag generation |
| Overflow Test | Verify blocked writes when full |
| Sequential Reads | Verify FIFO ordering |
| FIFO Drain | Verify empty flag generation |
| Simultaneous Read and Write | Verify concurrent operations |
| Simultaneous Operation at Full | Verify full-capacity throughput |
| Simultaneous Operation at Empty | Verify write-only acceptance |
| Pointer Wrap-Around | Exercise circular addressing |
| Randomized Transactions | Exercise mixed operation sequences |
| Idle Test | Verify state retention |
| Final Drain | Check remaining stored data |

The testbench includes **100 randomized transactions** in addition to directed boundary-condition tests.

[View SystemVerilog Testbench](Verification/fifo_tb.sv)

---

## SystemVerilog Assertions

The verification environment implements **17 concurrent assertions** to monitor functional correctness and design constraints.

| No. | Assertion Property | Verification Objective |
|---|---|---|
| 1 | `reset` | Verify reset behavior |
| 2 | `fifo_full` | Verify full flag generation |
| 3 | `fifo_empty` | Verify empty flag generation |
| 4 | `count_range` | Ensure occupancy remains within legal limits |
| 5 | `count_increment` | Verify counter increment |
| 6 | `count_decrement` | Verify counter decrement |
| 7 | `count_stable` | Verify counter stability |
| 8 | `write_pointer` | Verify write pointer increment |
| 9 | `read_pointer` | Verify read pointer increment |
| 10 | `write_pointer_stable` | Verify write pointer retention |
| 11 | `read_pointer_stable` | Verify read pointer retention |
| 12 | `overflow` | Verify overflow protection |
| 13 | `underflow` | Verify underflow protection |
| 14 | `simultaneous_rw` | Verify concurrent read and write |
| 15 | `simultaneous_empty` | Verify simultaneous requests when empty |
| 16 | `output_stable` | Verify output retention without a valid read |
| 17 | `unknown_check` | Detect unexpected unknown signal values |

### Verification Output

At the end of simulation, the testbench generates a verification summary containing:

- Number of reads checked
- Total errors detected
- Final pass or fail status

A successful simulation produces the following report format.

```text
================================
    FIFO VERIFICATION REPORT
================================
Reads checked = <number of reads>
Errors        = 0
================================
TEST PASSED
```

Waveforms are generated in `dump.vcd` for further debugging and analysis.

---

## RTL to GDSII Flow

The project follows a digital ASIC implementation flow.

```mermaid
flowchart TD
    A[Design Specifications] --> B[RTL Development]
    B --> C[Functional Verification]
    C --> D[RTL Linting]
    D --> E[Logic Synthesis]
    E --> F[Technology Mapping]
    F --> G[Pre-layout STA]
    G --> H[Floorplanning]
    H --> I[Power Planning]
    I --> J[Standard Cell Placement]
    J --> K[Clock Tree Synthesis]
    K --> L[Routing]
    L --> M[Post-layout STA]
    M --> N[Physical Verification]
    N --> O[GDSII Generation]
```

---

## Logic Synthesis

The RTL design is synthesized and mapped to the SkyWater 130 nm medium-speed standard cell library.

### Technology Configuration

| Parameter | Specification |
|---|---|
| Foundry | SkyWater |
| Technology | 130 nm |
| Standard Cell Library | sky130_fd_sc_ms |
| Library Type | Medium Speed |
| Process Corner | Typical-Typical (TT) |
| Supply Voltage | 1.80 V |
| Operating Temperature | 25°C |
| Cell Height | 3.33 µm |
| Cell Architecture | 11 Tracks |

### Synthesized Schematic

![Synthesized FIFO Schematic](Synthesis/fifo_schematic.png)

### Synthesis Results

| Parameter | Result |
|---|---|
| Total Cells | 224 |
| Cell Area | 4561.83 µm² |
| Critical Path Delay | 2.126 ns |
| Estimated Maximum Frequency | 470.5 MHz |
| Setup Slack | +6.950 ns |
| Hold Slack | -0.140 ns |
| Setup Timing | MET |
| Hold Timing | Pre-layout violation |

A hold violation of 0.140 ns was reported during pre-layout timing analysis. The post-layout STA report subsequently records zero hold violations.

### Synthesis Reports

- [Synthesis Logs](Synthesis/logs.txt)
- [RTL Lint Results](Synthesis/lint_results.txt)
- [Design Hierarchy](Synthesis/hierarchy.txt)
- [Synthesized Schematic](Synthesis/fifo_schematic.png)

---

## Physical Design

The synthesized design undergoes physical implementation to generate the routed ASIC layout.

### 1. Floorplanning

- Definition of core boundaries
- Core utilization planning
- Standard cell row organization
- Input and output pin planning

### 2. Power Planning

- Power and ground distribution
- Standard cell supply connectivity
- Power rail implementation

### 3. Placement

- Standard cell placement
- Placement legalization
- Timing-driven optimization
- Buffer insertion
- Congestion management

### 4. Clock Tree Synthesis

- Clock distribution network construction
- Clock buffer insertion
- Clock skew optimization
- Clock transition optimization

### 5. Routing

- Global routing
- Detailed routing
- Routing optimization
- Design rule violation checks
- Antenna verification

### Physical Design Results

| Parameter | Result |
|---|---|
| Core Area | 8545.046 µm² |
| Initial Design Area | 4561.83 µm² |
| Final Design Area | 5292.000 µm² |
| Initial Utilization | 53.4% |
| Final Utilization | 62.0% |
| Initial Cell Count | 224 |
| Reported Final Cell Count | 248 |
| Slew Buffers | 8 |
| CTS Buffers | 9 |
| Tap Cells | 87 |
| Filler Cells | 508 |
| Routing Iterations | 5 |
| Routing DRC Violations | 0 |
| Antenna Violations | 0 |

### Physical Design Files

- [Place and Route TCL Script](PD/PnR/PnR.tcl)
- [Place and Route Report](PD/PnR/PnR_logs.txt)
- [DEF Layout](PD/PnR/layout_ffe2ef1d-73fb-401b-99a4-cc263c165876.def)

---

## Static Timing Analysis

Static Timing Analysis (STA) is performed to evaluate whether the design satisfies its timing constraints.

The target operating frequency is **100 MHz**, corresponding to a clock period of **10 ns**.

### Pre-layout vs Post-layout Timing

| Parameter | Pre-layout | Post-layout |
|---|---|---|
| Target Frequency | 100 MHz | 100 MHz |
| Estimated Maximum Frequency | 470.5 MHz | 392.5 MHz |
| Setup Slack | +6.950 ns | +6.140 ns |
| Hold Status | -0.140 ns violation | No violations |
| Setup Status | MET | MET |

### Post-layout Timing Summary

| Timing Parameter | Result |
|---|---|
| Clock Period | 10.000 ns |
| Setup WNS | +6.140 ns |
| Setup TNS | 0.000 ns |
| Hold Violations | 0 |
| Setup Timing | MET |
| Hold Timing | MET |

The post-layout timing report indicates positive setup slack and no reported hold violations at the target clock frequency.

The change in estimated maximum frequency between synthesis and physical implementation reflects the impact of physical implementation and interconnect delays.

[View Static Timing Analysis Report](PD/STA/STA_reports.txt)

---

## Physical Verification

Physical verification checks the routed layout against process manufacturing rules and circuit connectivity requirements.

### Design Rule Check (DRC)

DRC checks the layout against technology-specific geometric design rules, including spacing, width, enclosure and manufacturing grid requirements.

| Parameter | Result |
|---|---|
| Tool | KLayout |
| Rule Deck | sky130A.drc |
| Rules Checked | 203 |
| Violations | 0 |
| Status | PASS |

### Layout Versus Schematic (LVS)

LVS compares the circuit extracted from the physical layout against the reference netlist.

| Parameter | Result |
|---|---|
| Tools | Magic and Netgen |
| Matched Devices | 248 |
| Matched Nets | 262 |
| Comparison Result | Circuits Match |
| Status | PASS |

### Antenna Verification

| Parameter | Result |
|---|---|
| Antenna Violations | 0 |
| Antenna Diodes Required | 0 |
| Status | PASS |

[View Physical Verification Report](PD/PV/PV_reports.txt)

---

## GDSII Generation

The final physical layout is exported in GDSII format.

GDSII is a standard layout database format used to represent integrated circuit geometry and hierarchical physical design information.

The generated layout represents the final output of this project's RTL-to-GDSII implementation flow.

### Final Design Status

| Design Stage | Status |
|---|---|
| RTL Development | Completed |
| SystemVerilog Testbench | Implemented |
| Assertion-Based Verification | Implemented |
| Logic Synthesis | Completed |
| Floorplanning | Completed |
| Placement | Completed |
| Clock Tree Synthesis | Completed |
| Routing | Completed |
| Post-layout Setup Timing | PASS |
| Post-layout Hold Timing | PASS |
| DRC | PASS |
| LVS | PASS |
| Antenna Check | PASS |
| GDSII Generation | Completed |

### GDSII Files

- [Final GDSII Layout](GDSII/layout_ffe2ef1d-73fb-401b-99a4-cc263c165876.gds)
- [GDSII Generation Logs](GDSII/GDS_logs.txt)

---

## Tools and Technologies

| Category | Technology |
|---|---|
| RTL Design | Verilog HDL |
| Functional Verification | SystemVerilog |
| Assertion-Based Verification | SVA |
| Reference Model | SystemVerilog Queue |
| Randomized Testing | `$urandom_range` |
| Scripting | TCL |
| Process Design Kit | SkyWater SKY130 |
| Standard Cell Library | sky130_fd_sc_ms |
| Static Timing Analysis | OpenSTA |
| Physical Verification | KLayout, Magic, Netgen |
| Waveform Format | VCD |
| Physical Design Exchange | DEF |
| Final Layout Format | GDSII |

---

## Repository Structure

```text
Synchronous_FIFO_8bit_RTL_to_GDSII/
│
├── Architecture/
│   ├── architecture.txt
│   └── image.png
│
├── RTL_design/
│   └── fifo.v
│
├── Verification/
│   └── fifo_tb.sv
│
├── Synthesis/
│   ├── fifo_schematic.png
│   ├── hierarchy.txt
│   ├── lint_results.txt
│   └── logs.txt
│
├── PD/
│   ├── PnR/
│   │   ├── PnR.tcl
│   │   ├── PnR_logs.txt
│   │   └── layout_ffe2ef1d-73fb-401b-99a4-cc263c165876.def
│   │
│   ├── STA/
│   │   └── STA_reports.txt
│   │
│   └── PV/
│       └── PV_reports.txt
│
├── GDSII/
│   ├── GDS_logs.txt
│   └── layout_ffe2ef1d-73fb-401b-99a4-cc263c165876.gds
│
├── LICENSE
└── README.md
```

---

## Running the Simulation

### 1. Clone the Repository

```bash
git clone https://github.com/Gagandeep-25/Synchronous_FIFO_8bit_RTL_to_GDSII.git

cd Synchronous_FIFO_8bit_RTL_to_GDSII
```

### 2. Using Siemens QuestaSim

```bash
vlib work

vlog -sv RTL_design/fifo.v Verification/fifo_tb.sv

vsim -c work.fifo_tb -do "run -all; quit -f"
```

### 3. Using Cadence Xcelium

```bash
xrun -sv RTL_design/fifo.v Verification/fifo_tb.sv \
     -top fifo_tb -access +rwc
```

### 4. Waveform Analysis

After simulation, the generated VCD file can be opened using GTKWave.

```bash
gtkwave dump.vcd
```

### Recommended Signals for Waveform Analysis

- `clk`
- `rst`
- `wr`
- `rd`
- `data_in`
- `data_out`
- `fifo_cnt`
- `full`
- `empty`
- `dut.wr_ptr`
- `dut.rd_ptr`
- `dut.wr_en`
- `dut.rd_en`

> A simulator supporting concurrent SystemVerilog Assertions and SystemVerilog queues is required to run the complete verification environment.

---

## Viewing the Physical Layout

The generated GDSII file can be opened using KLayout with the appropriate SKY130 technology configuration.

```bash
klayout GDSII/layout_ffe2ef1d-73fb-401b-99a4-cc263c165876.gds
```

Reproducing the physical implementation requires a compatible EDA environment, SKY130 technology files, standard cell libraries and appropriate tool configuration.

---

## Engineering Concepts Demonstrated

### Front-End Design

- Synchronous sequential circuit design
- Synthesizable RTL coding
- Circular buffer architecture
- Memory addressing
- Pointer wrap-around
- Counter-based occupancy tracking
- Boundary-condition handling
- Concurrent read and write control

### Design Verification

- SystemVerilog Assertions
- Self-checking testbench development
- Queue-based reference modeling
- Scoreboard implementation
- Directed testing
- Randomized stimulus generation
- Corner-case verification
- Waveform debugging

### ASIC Physical Design

- Logic synthesis
- Standard cell technology mapping
- Floorplanning
- Power planning
- Placement and legalization
- Clock tree synthesis
- Routing
- Setup and hold timing analysis
- Physical verification
- GDSII generation

---

## Future Enhancements

- Parameterized FIFO depth and data width
- Almost-full and almost-empty flags
- Programmable occupancy thresholds
- UVM-based verification environment
- Functional coverage using covergroups and cross coverage
- Code coverage analysis
- Formal property verification
- Gate-level simulation with SDF back-annotation
- Multi-corner timing analysis
- Power analysis and optimization
- Asynchronous FIFO implementation using Gray-code pointers
- Automated regression and implementation scripts

---

## Author

**Gagandeep L S**

Electronics Engineering — VLSI Design & Technology  
Nitte Meenakshi Institute of Technology, Bengaluru

Interested in RTL Design, ASIC Design Verification, FPGA Development and Digital IC Design.

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Gagandeep%20L%20S-0077B5?logo=linkedin&logoColor=white)](https://www.linkedin.com/in/gagandeep-l-s-89a755227/)
[![GitHub](https://img.shields.io/badge/GitHub-Gagandeep--25-181717?logo=github&logoColor=white)](https://github.com/Gagandeep-25)

---

## License

This project is distributed under the [MIT License](LICENSE).

Copyright © 2027 Gagandeep L S.

</details>
