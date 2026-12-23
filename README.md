# Countdown Timer: RTL-to-GDSII Digital ASIC Flow (Cadence 45 nm and open-source sky130)

This repository contains a complete digital ASIC implementation of a **countdown timer**, from Verilog RTL to the final layout (GDSII and an OpenAccess library). It uses the Cadence toolchain on the **gpdk045 / gsclib045** 45 nm generic process. The same RTL is also implemented with a fully **open-source flow** (LibreLane on SkyWater **sky130**, 130 nm); see [Open-source flow](#open-source-flow-librelane-sky130).

The work was done for the *Digital CMOS Design Lab* course of the Multinational Master's in Microelectronics (Universitat de València).

![Final layout in Virtuoso Layout XL](docs/img/layout_virtuoso.png)

## Results at a glance (Cadence, gpdk045)

| Metric | After synthesis (Genus) | After place & route (Innovus) |
|---|---:|---:|
| Standard cells (sequential / combinational / total) | 21 / 155 / 176 | 21 / 166 / 187 |
| Logic cell area | 370.0 µm² | 386.5 µm² |
| Die area | n/a | 37.2 × 34.4 µm (1279 µm²), 42.6 % utilization |
| Setup slack at 250 MHz (WNS) | +1.978 ns | +1.505 ns |
| Max frequency, 1 / (T - WNS) | 494.6 MHz | 400.8 MHz |
| Clock-to-output delay (`led[1]`) | 0.778 ns | 0.894 ns |
| Total power (leakage / internal / switching) | 26.6 µW (0.008 / 22.3 / 4.3) | 28.0 µW (0.008 / 21.9 / 6.1) |
| Worst static IR drop (VDD = 0.9 V) | n/a | 21 µV (Metal1) |
| Setup / hold / DRC / connectivity violations | 0 / n/a / n/a / n/a | **0 / 0 / 0 / 0** |

The full lab report, in Spanish, is in [docs/P8/P8_Implementacion.md](docs/P8/P8_Implementacion.md), with a PDF copy at [P8_Implementacion.pdf](P8_Implementacion.pdf).

## The design

Module `contador` ([DESCRIPCION/Contador.v](DESCRIPCION/Contador.v)) is a programmable countdown timer for a board with a 500 Hz clock:

| Port | Function |
|---|---|
| `key[0]` | Asynchronous reset, active low |
| `key[1]` | *prog*: while held, the count increments (auto-repeat) |
| `key[2]` | *start/stop*: toggles counting, using edge detection through the `*_LISTO` states |
| `led[0]` | Blinks once per second while the timer runs |
| `led[1]` | Lit when the count reaches 0 |
| `hex0`, `hex1` | Two 7-segment displays showing the 8-bit count in hex |

Internally, a 6-state FSM (`PARADO`, `PARADO_LISTO`, `CORRIENDO`, `CORRIENDO_LISTO`, `SUMANDO`, `PARADO_SUMANDO`) controls a 9-bit prescaler, which divides the 500 Hz clock to 1 Hz, and an 8-bit count register. A combinational decoder drives the 7-segment displays.

## Flow

```
RTL (Verilog) ─► Simulation ─► Synthesis ─► Gate-level sim ─► Place & Route ─► Sign-off ─► GDSII ─► OA library
   Xcelium         SimVision      Genus      Xcelium + SDF       Innovus       Voltus/DRC   stream   Virtuoso
```

| Step | Directory | Key files |
|---|---|---|
| RTL and functional simulation | [DESCRIPCION/](DESCRIPCION/) | `Contador.v`, `test_bench.v` |
| Logic synthesis (Genus 22.13) | [Sintesis/](Sintesis/) | `genus_script.tcl`, `constrains.sdc`, `reports/*.rpt`, `outputs/` (netlist, SDC, SDF) |
| Gate-level simulation with SDF back-annotation | [simulacion/](simulacion/) | `test.v`, `delays.sdf` |
| Place & route (Innovus 22.33) | [Implementacion/](Implementacion/) | `scripts/innovus_flow.tcl`, `contador.view` (MMMC), `temporizador_pins.io`, `contador_final.v`, `contador.def`, `contador.spef` |
| Timing, DRC, power and IR sign-off | [Implementacion/](Implementacion/) | `timingReports/`, `contador.drc.rpt`, `contador.conn.rpt`, `run_power/contador.rpt` |
| OpenAccess layout library | [Implementacion/scripts/](Implementacion/scripts/) | `crear_libreria_layout.sh` |

### Place-and-route highlights

- **MMMC setup:** the slow corner (`slow_vdd1v0`, 0.9 V / 125 °C) is used for setup and the fast corner for hold, with QRC tech-file extraction.
- **Power grid:** VDD/VSS core rings on Metal10/11, a stripe mesh on Metal1 and Metal10, and special routing to the follow-pins.
- **Clock tree:** built with CCOpt. Routing is timing- and SI-driven NanoRoute with antenna fixing.
- **Sign-off:** post-route OCV timing, DRC, connectivity, static power and Voltus static rail analysis.

### Note on generating the layout library

Innovus cannot write an OpenAccess cellview when the design was loaded from **LEF** libraries: `saveDesign -cellview` fails with `IMPOAX-1258`. Instead, the final GDSII is exported with the standard-cell layouts merged in, then imported into a new OA library attached to the `gpdk045` technology with Virtuoso's XStream In:

```bash
source /eda/cdsenv.sh
bash Implementacion/scripts/crear_libreria_layout.sh     # -> Implementacion/temporizador_layout/contador/layout
```

## Open-source flow (LibreLane, sky130)

[Sky130_LibreLane/](Sky130_LibreLane/) takes the same `Contador.v` to GDSII using only open tools and an open PDK (`sky130A`, `sky130_fd_sc_hd` cells).

```
RTL (Verilog) ─► Lint ─► Synthesis ─► Place & Route ─► RC + STA + IR ─► GDSII ─► DRC / LVS
              Verilator    Yosys         OpenROAD          OpenROAD   Magic/KLayout  Magic, KLayout, Netgen
```

![2.5D view of the sky130 chip](docs/img/sky130_3d_chip.png)

| Metric | After synthesis (Yosys) | After place & route (OpenROAD) |
|---|---:|---:|
| Logic cells (sequential / other / total) | 24 / 157 / 181 | 24 / 191 / 215 |
| Logic cell area | 2137.1 µm² | 2521.2 µm² |
| Die area | n/a | 120 × 120 µm (14400 µm²), 25.5 % utilization |
| Reg-to-reg setup slack at 50 MHz, slow corner | +13.989 ns | +13.704 ns |
| Max frequency, 1 / (T - slack), slow corner | 166.4 MHz | 158.8 MHz |
| Clock-to-output delay (`led[1]`), slow corner | 2.660 ns | 3.538 ns |
| Total power, typical corner (1.8 V, 25 °C) | 183.1 µW | 260.4 µW |
| Worst static IR drop (VPWR = 1.8 V) | n/a | 61 µV |
| Setup / hold / DRC / LVS / antenna violations | n/a | **0 / 0 / 0 / 0 / 0** |

- **Registers:** Yosys re-encodes the 6-state FSM as one-hot, hence 24 flip-flops instead of 21.
- **Corners:** timing is signed off on nine corners (ss / tt / ff, each with min / nom / max interconnect). The worst slack over all paths is +11.535 ns for setup, on output `hex1[3]`, and +0.105 ns for hold.
- **Comparison:** node, voltage, clock target and activity all differ from the Cadence run, so the two result tables do not compare the tools themselves.
- **Not done:** gate-level simulation of the sky130 netlist.

| Path | Contents |
|---|---|
| [config.json](Sky130_LibreLane/config.json), [constraints/](Sky130_LibreLane/constraints/) | LibreLane configuration and SDC |
| [resultados/](Sky130_LibreLane/resultados/) | Metrics, timing, power, IR, DRC and LVS reports, final netlist and DEF |
| [scripts/](Sky130_LibreLane/scripts/) | 2.5D view for KLayout; layer heights are read from the PDK |

Section 7 of the lab report covers this flow in detail.

## Reproducing

### Cadence flow

These steps need a licensed Cadence installation (Xcelium, Genus, Innovus/Voltus, Virtuoso IC 23.1) and the gpdk045 PDK. The paths in the scripts match the university servers (`/eda/...`).

```bash
source /eda/cdsenv.sh
cd Sintesis       && genus -files genus_script.tcl                   # synthesis
cd ../Implementacion && innovus -files scripts/innovus_flow.tcl         # place & route + sign-off
bash scripts/crear_libreria_layout.sh                                 # OA layout library
```

### Open-source flow

This needs Nix, LibreLane cloned in `~/librelane`, and the sky130 PDK, installed in `~/.ciel`. The 2.5D view uses a system KLayout (`KLAYOUT_DIR`, by default `~/klayout/bin-release`), because the Nix build crashed when opening the OpenGL window.

```bash
cd Sky130_LibreLane
make                              # RTL to GDSII; results in runs/
make klayout                      # open the final GDSII
make 3d                           # 2.5D view of the whole chip
make 3d ZONA="50 50 56 56"        # 2.5D view of a few cells (window in µm)
```

## What is *not* in this repository

The following files are left out on purpose:

- **Files derived from the foundry PDK:** the merged GDSII, the OpenAccess libraries, the Innovus database (it contains copies of the LEF and Liberty files), and the Voltus power databases. They contain proprietary standard-cell data from the gpdk045 / gsclib045 kits, which cannot be redistributed.
- **Course handouts**, simulator databases, waveform dumps and raw tool logs.
- **LibreLane run directories** (`Sky130_LibreLane/runs/`), including the sky130 GDSII. They are not proprietary, just large, and `make` regenerates them.

## Tools

Cadence Xcelium 23.03 · Genus 22.13 · Innovus 22.33 · Voltus 22.13 · Virtuoso IC 23.10 (XStream) · gpdk045 v6.0 / gsclib045 v4.4

LibreLane 3.0.19 · Yosys 0.62 · OpenROAD · Magic 8.3.623 · KLayout 0.30.7 · Netgen 1.5.316 · Verilator 5.044 · SkyWater sky130A / sky130_fd_sc_hd
