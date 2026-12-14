# 800V to 48V Full-Bridge Converter: Si vs. SiC (LTspice)

Data center and AI server racks are moving toward 800 VDC bus distribution to keep busbar current and copper losses down before stepping back to 48 V. I wanted to see what actually happens when you swap a 950 V Silicon superjunction MOSFET for a 1200 V SiC part at that bus voltage, using real manufacturer models instead of ideal switches.

I ran the comparison in two stages in LTspice: a clamped inductive double-pulse test (DPT) to look at raw switching behavior, followed by an open-loop ~5 kW isolated full-bridge converter at 100 kHz.

### Devices Used
* **Silicon:** Infineon `IPW95R060PFD7` (950 V CoolMOS, L1 model, 12 V / 0 V gate drive)
* **SiC:** Infineon `IMZA120R040M1H` (1200 V CoolSiC, L3 electro-thermal model with Kelvin source, 15 V / -4 V gate drive)

---

## 1. Double-Pulse Test (800 V, 15 A, 25 °C)

Both devices went into the same half-bridge testbench (200 uH load inductor, 15 nH stray bus inductance, 5 Ohm gate resistor) to measure turn-on/turn-off energy, reverse recovery, and drain voltage overshoot.

| Metric | 950 V Si (`IPW95R060PFD7`) | 1200 V SiC (`IMZA120R040M1H`) | Difference |
| :--- | :---: | :---: | :--- |
| Turn-off current (`Ioff`) | 14.74 A | 14.87 A | ~15 A test point |
| Turn-off energy (`Eoff`) | 212.7 uJ | 35.5 uJ | 6.0x lower |
| Turn-on energy (`Eon`) | 1,921.2 uJ | 150.4 uJ | 12.8x lower |
| Total switching energy (`Etot`) | **2.13 mJ** | **0.19 mJ** | **11.5x lower (-91.3%)** |
| Peak turn-on current (`Ipeak`) | 102.6 A | 40.3 A | -61% recovery spike |
| Peak drain voltage (`Vpeak`) | 804.1 V | 836.5 V | +32.4 V more overshoot |
| Switching loss @ 100 kHz | 213.4 W | 18.6 W | -194.8 W per FET |
| Switching loss @ 250 kHz | 533.5 W | 46.5 W | -487.0 W per FET |

![DPT Switching Comparison](images/chart_dpt_switching.png)

Looking at the turn-on waveforms makes the gap pretty obvious. Silicon's body-diode reverse recovery pulls current past 100 A while drain voltage hangs near 750 V. The SiC part cuts that spike down to 40.3 A and drops drain voltage in about 20 ns. The trade-off shows up at turn-off: because SiC switches so much faster, it rings 32.4 V higher across the 15 nH loop (836.5 V vs. 804.1 V). That still leaves plenty of headroom on a 1200 V part, though it shows why tight busbar layout matters on real 800 V boards.

| 950 V Silicon Turn-On | 1200 V CoolSiC Turn-On |
| :---: | :---: |
| ![Si DPT Turn-On](images/dpt_si_turnon.png) | ![SiC DPT Turn-On](images/dpt_sic_turnon.png) |

---

## 2. 5 kW Full-Bridge Converter (800 V to 48 V, 100 kHz, 65 °C)

Next, I dropped both parts into a 4-switch primary full-bridge driving a 14:1 transformer, a low-loss secondary rectifier, and a 0.48 Ohm load (~100 A at 48 V). Both runs used the same open-loop PWM timing (D = 0.435).

| Metric | 950 V Si | 1200 V SiC | Difference |
| :--- | :---: | :---: | :--- |
| Average output voltage (`Vout`) | 52.39 V | **48.80 V** | Closer to 48 V target |
| Average output current (`Iout`) | 109.14 A | **101.67 A** | ~100 A nominal |
| Output power (`Pout`) | 5,718.0 W | **4,961.4 W** | ~5 kW class |
| Total converter loss | 163.0 W | **90.6 W** | -72.4 W (-44.4%) |
| Efficiency | 97.23% | **98.21%** | **+0.98%** |
| Primary 4-FET loss | 72.62 W (44.6%) | **7.08 W (7.8%)** | **10.3x lower (-90.3%)** |
| Est. junction temp (`Tj` @ 1.0 K/W) | 63.16 °C | **46.77 °C** | -16.4 °C cooler |
| Waste heat per 1 MW rack load | 28.5 kW | **18.3 kW** | -10.2 kW / MW (-36%) |

![Converter Losses and Rack Scaling](images/chart_converter_losses.png)

| CoolSiC Soft-Start (`Vout`) | Steady-State `Vout` & Primary Node (`Va`) |
| :---: | :---: |
| ![SiC Soft Start](images/converter_sic_vout.png) | ![SiC Steady State](images/converter_sic_steadystate.png) |

---

## Notes from the Simulation

In the Silicon converter, the four primary MOSFETs burned 72.6 W, which was nearly half of the 163 W total loss. Swapping to SiC pulled primary-stage switch loss down to 7.1 W (under 8% of total loss). At that point the transformer and secondary rectifier become the main loss bottleneck, and you pick up enough thermal margin to push switching frequency