# Wishbone to I2C Bus Functional Model (BFM) Verification

This project implements a comprehensive SystemVerilog verification environment for a Wishbone to I2C Master Bridge (I2CMB) design. The verification environment uses a layered testbench architecture with Bus Functional Models (BFMs) for both Wishbone and I2C interfaces.

## Project Overview

The I2CMB is a bridge that translates Wishbone bus transactions into I2C bus operations. This verification environment provides:

- **Wishbone BFM**: Handles Wishbone bus protocol transactions
- **I2C BFM**: Handles I2C bus protocol transactions
- **Layered Testbench**: Implements a structured verification environment with agents, drivers, monitors, scoreboards, and coverage
- **Comprehensive Test Suite**: Includes various test scenarios to verify the bridge functionality

## Directory Structure

```
wishbone_i2c_bfm_verification/
├── rtl/                          # RTL Design Files (VHDL)
│   ├── iicmb_m_wb.vhd          # Wishbone interface wrapper
│   ├── iicmb_m.vhd              # I2C Master core
│   ├── regblock.vhd             # Register block
│   ├── sequencer.vhd            # I2C sequencer
│   ├── mbyte.vhd                # Byte-level I2C controller
│   ├── mbit.vhd                 # Bit-level I2C controller
│   ├── bus_state.vhd            # Bus state machine
│   ├── filter.vhd               # Signal filter
│   ├── conditioner.vhd          # Signal conditioner
│   └── ...                      # Additional RTL modules
│
├── testbench/                    # SystemVerilog Testbench
│   └── top.sv                   # Top-level testbench module
│
├── sim/                          # Simulation Scripts and Files
│   ├── Makefile                 # Build and simulation Makefile
│   ├── lab1_filelist.f          # File list for compilation
│   ├── wave.do                  # Waveform configuration
│   ├── i2cmb_test_plan.xml      # Test plan in XML format
│   ├── i2cmb_run_test.sh        # Test execution script
│   ├── regress.sh               # Regression test script
│   └── testlist.sh              # Test list script
│
├── verification_ip/              # Verification IP Components
│   ├── ncsu_pkg/                # NCSU verification package
│   ├── interface_packages/
│   │   ├── wb_pkg/              # Wishbone BFM package
│   │   │   ├── wb_pkg.sv
│   │   │   └── src/
│   │   │       ├── wb_if.sv     # Wishbone interface
│   │   │       ├── wb_agent.svh  # Wishbone agent
│   │   │       ├── wb_driver.svh # Wishbone driver
│   │   │       ├── wb_monitor.svh# Wishbone monitor
│   │   │       └── wb_transaction.svh
│   │   │
│   │   └── i2c_pkg/             # I2C BFM package
│   │       ├── i2c_pkg.sv
│   │       └── src/
│   │           ├── i2c_if.sv    # I2C interface
│   │           ├── i2c_agent.svh# I2C agent
│   │           ├── i2c_driver.svh# I2C driver
│   │           ├── i2c_monitor.svh# I2C monitor
│   │           └── i2c_transaction.svh
│   │
│   └── environment_packages/
│       └── i2cmb_env_pkg/       # I2CMB Environment Package
│           ├── i2cmb_env_pkg.sv
│           └── src/
│               ├── i2cmb_environment.svh
│               ├── i2cmb_test.svh
│               ├── i2cmb_generator.svh
│               ├── i2cmb_scoreboard.svh
│               ├── i2cmb_predictor.svh
│               └── i2cmb_coverage.svh
│
└── docs/                         # Documentation
    └── iicmb_mb.pdf             # I2CMB Design Specification
```

## Dependencies

### EDA Tools
- **ModelSim/QuestaSim**: For simulation (vcom, vlog, vsim commands)
- **Quartus Prime**: Optional, for synthesis

### Verification Libraries
- **NCSU Verification Package**: Included in `verification_ip/ncsu_pkg/`
- **SystemVerilog**: For testbench implementation

## Building and Running

### Prerequisites

1. Ensure ModelSim/QuestaSim is installed and in your PATH
2. Navigate to the project directory:
   ```bash
   cd wishbone_i2c_bfm_verification/sim
   ```

### Compilation and Simulation

**Important:** All make commands must be run from the `sim/` directory.

#### Basic Simulation Flow

1. **Clean previous builds:**
   ```bash
   make clean
   ```

2. **Compile and simulate:**
   ```bash
   make debug_3step
   ```
   This will:
   - Clean previous builds
   - Compile RTL and testbench
   - Optimize the design
   - Run simulation with waveform viewing

3. **Run specific test with seed:**
   ```bash
   make cli TEST_SEED=12345 GEN_TRANS_TYPE=i2cmb_generator
   ```
   
   Available generator types:
   - `i2cmb_generator` - Default generator (used if GEN_TRANS_TYPE not specified)
   - `i2cmb_test_gen` - Test generator for register testing

4. **Run with GUI:**
   ```bash
   make run_gui TEST_SEED=12345 GEN_TRANS_TYPE=i2cmb_generator
   ```

5. **Run without specifying generator (uses default):**
   ```bash
   make simulate
   ```

#### Available Makefile Targets

- `make clean` - Remove generated files (work, *.wlf, transcript, etc.)
- `make comp_I2C_MB` - Compile I2C Master Bridge RTL
- `make comp_bench` - Compile testbench
- `make compile` - Compile everything (RTL + testbench)
- `make optimize` - Optimize compiled design
- `make simulate` - Compile and run simulation
- `make debug_3step` - Clean, compile, and simulate
- `make cli` - Run command-line simulation with coverage
- `make run_gui` - Run GUI simulation
- `make convert_testplan` - Convert XML test plan to UCDB
- `make merge_coverage` - Merge coverage databases
- `make report_coverage` - Generate HTML coverage report
- `make clean_coverage` - Remove coverage files

### Running Tests

Use the provided test scripts:

```bash
# Run individual test
./i2cmb_run_test.sh

# Run regression suite
./regress.sh

# List available tests
./testlist.sh
```

## Testbench Architecture

The testbench follows a layered architecture:

1. **Test Layer**: Contains test scenarios (`i2cmb_test.svh`)
2. **Environment Layer**: Manages agents, scoreboard, predictor, and coverage (`i2cmb_environment.svh`)
3. **Agent Layer**: 
   - **Wishbone Agent**: Drives and monitors Wishbone transactions
   - **I2C Agent**: Drives and monitors I2C transactions
4. **Interface Layer**: Virtual interfaces for Wishbone and I2C buses
5. **DUT**: I2C Master Bridge RTL design

### Key Components

- **Wishbone BFM**: Handles Wishbone protocol (read/write transactions)
- **I2C BFM**: Handles I2C protocol (start, stop, read, write, ACK/NACK)
- **Scoreboard**: Compares expected vs. actual transactions
- **Predictor**: Predicts expected I2C transactions from Wishbone transactions
- **Coverage**: Functional coverage for I2CMB operations

## Verification Features

- **Transaction-Level Modeling**: High-level transaction abstraction
- **Functional Coverage**: Coverage for I2C operations, register accesses, and error conditions
- **Scoreboarding**: Automatic checking of transaction correctness
- **Randomized Testing**: Constrained random test generation
- **Assertion-Based Verification**: Protocol and design assertions

## Test Scenarios

The default test generator (`i2cmb_generator`) includes three comprehensive test scenarios that verify different aspects of the Wishbone-to-I2C bridge functionality:

### Test 1: Large Block Write Test
- **Purpose**: Tests large data transfer capability
- **Operation**: WRITE (256 bytes)
- **I2C Address**: 0x44 (68 decimal)
- **Data Pattern**: Sequential bytes from 0 to 255
- **What it verifies**: 
  - Bridge's ability to handle maximum block size transfers
  - Buffer management and burst transfer capability
  - Correct translation of Wishbone write transactions to I2C protocol
  - Data integrity across large transfers

### Test 2: Medium Block Read Test
- **Purpose**: Tests read operation capability
- **Operation**: READ (32 bytes)
- **I2C Address**: 0x44 (68 decimal)
- **Data Pattern**: Sequential bytes from 100 to 131
- **What it verifies**:
  - Bridge's ability to perform block read operations
  - Correct translation of Wishbone read requests into I2C read transactions
  - Proper handling of read data from I2C slave devices
  - Read transaction sequencing and timing

### Test 3: Alternating Write-Read Pattern Test
- **Purpose**: Tests rapid alternating operations
- **Pattern**: 64 iterations of alternating single-byte operations
  - WRITE: Values 64 to 127 (increasing)
  - READ: Values 63 down to 0 (decreasing)
- **What it verifies**:
  - Bridge's ability to handle rapid write/read alternation
  - State machine transitions between write and read operations
  - Command queue handling and proper sequencing
  - No data corruption during rapid operation switching
  - Common I2C usage pattern (typical of register-based I2C devices)

### Verification Methodology

These tests use a scoreboard-based verification approach:
- The **Wishbone agent** sends transactions through the bridge (DUT)
- The **I2C agent** simultaneously sends expected I2C transactions
- The **scoreboard** compares what the bridge actually does on the I2C bus versus what was expected
- This validates that the bridge correctly translates Wishbone operations to I2C protocol

## Documentation

Refer to `docs/iicmb_mb.pdf` for detailed design specification of the I2C Master Bridge.

## Notes

- The RTL design is written in VHDL
- The testbench is written in SystemVerilog
- The verification environment uses the NCSU verification methodology
- Coverage data is generated in UCDB format (ModelSim/QuestaSim)

## Author

Created as part of ECE745 Advanced Digital Design Verification course project using NCSU's verification packaging meant to model UVM.

