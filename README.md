# Standard Cell Library Design and Characterization

A small library of 13 standard cells using the SKY130 process. This repository performs NLDM (Non-Linear Delay Model) characterization through automated ngspice simulation and generates a Liberty timing library.

## Project Overview

This repository contains the end-to-end flow for standard cell library development and characterization:

- **Design:** SPICE subcircuit definitions for logic cells (INV, NAND2, NOR2, MAJ3)
- **Characterization:** Automated ngspice transient simulation across input transition and load vectors
- **Analysis:** Extraction of delay and transition timing metrics
- **Integration:** Generation of a Liberty (`cells.lib`) timing library for EDA use

## Cells Included

The library implements 13 standard cells across four logic families:

### Inverters
- `invx1`, `invx2`, `invx4`, `invx8`

### 2-input NAND
- `nand2x1`, `nand2x2`, `nand2x4`

### 2-input NOR
- `nor2x1`, `nor2x2`, `nor2x4`

### 3-input Majority
- `maj3x1`, `maj3x2`, `maj3x4`

All cells are characterized for the **SKY130 TT** corner at **25°C** and **VDD = 1.8 V**.

## Directory Structure

```
.
├── README.md                          # Project documentation
├── cells.sp                           # SPICE subcircuit library
├── cells.lib                          # Liberty timing library (generated)
├── characterize.py                    # Main characterization script
├── plot_results.py                    # Plot generation script
├── nldm_results.json                  # Extracted timing data (JSON format)
├── delay_vs_load_inverters.png        # Delay vs capacitive load plot
├── Report_Project1_DD2-2.pdf          # Final Report
└── sim_work/                          # Simulation directory (generated)
    ├── invx1/                         # Individual simulation outputs
    ├── invx2/
    ├── nand2x1/
    ├── [...]
```

## Files and Purpose

### `cells.sp`
- SPICE subcircuit library for all 13 standard cells
- Uses SKY130 models
- Defines inverter, NAND, NOR, and majority cell circuits

### `characterize.py`
- Generates transient SPICE testbenches for each cell, input transition, and load point
- Runs `ngspice` in batch mode
- Extracts `cell_rise`, `cell_fall`, `rise_transition`, and `fall_transition`
- Writes `nldm_results.json`, `report.md`, and `cells.lib`

### `plot_results.py`
- Loads `nldm_results.json`
- Produces `delay_vs_load_inverters.png`

### `nldm_results.json`
- Structured timing database for all measured cells and metrics

### `cells.lib`
- Liberty timing library generated from the measured NLDM data

## Installation

### Prerequisites

- Python 3.7+
- `ngspice` installed and available on `PATH`
- `matplotlib` for plot generation
- SKY130 SPICE library files available locally

### Setup

```bash
git clone https://github.com/FaridaRagheb05/Standard-Cell-Library-Design-and-Characterization.git
cd Standard-Cell-Library-Design-and-Characterization
pip install matplotlib
```

Verify `ngspice`:

```bash
ngspice -v
```

Set the SKY130 library path:

```bash
export SKY130_LIB="/path/to/sky130A/libs.tech/ngspice/sky130.lib.spice"
```

Or update the default path in `characterize.py`.

## Usage

### Run characterization

```bash
python3 characterize.py
```

### Common options

```bash
# Run a subset of cells
python3 characterize.py --cells invx1 invx2 nand2x1

# Use more workers
python3 characterize.py --workers 8

# Load existing JSON results
python3 characterize.py --load nldm_results.json

# Save JSON to a custom file
python3 characterize.py --save my_results.json

# Write a custom report file
python3 characterize.py --report my_report.md

# Write a custom Liberty file
python3 characterize.py --lib my_cells.lib

# Verbose mode
python3 characterize.py --verbose
```

### Generate plots

```bash
python3 plot_results.py
```

This generates:
- `delay_vs_load_inverters.png`

## Characterization Parameters

- Input transition times (ns): `0.0100`, `0.0231`, `0.0531`, `0.1225`, `0.2823`, `0.6507`, `1.5000`
- Output load capacitances (pF): `0.0005`, `0.0013`, `0.0035`, `0.0094`, `0.0249`, `0.0662`, `0.1758`
- Total simulation points: `49 per cell × 13 cells = 637`

## Output Files

- `nldm_results.json` — measured timing database
- `cells.lib` — Liberty library
- `report.md` — generated Markdown report
- `delay_vs_load_inverters.png` — inverter delay plot

## Troubleshooting

- If `ngspice` is not found, ensure it is installed and on `PATH`
- If `SKY130_LIB` path is incorrect, set the environment variable or edit `characterize.py`
- If plotting fails, install `matplotlib`

## Authors

Developed by Farida Ragheb and Tony Gerges
