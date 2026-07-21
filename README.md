# RF-bandpass — 4th-Order 2.4 GHz Band-Pass Filter

Design and S-parameter analysis of a **4th-order shunt-first band-pass filter** for the 2.3–2.5 GHz band (Wi-Fi/Bluetooth ISM), originally built in **Cadence Virtuoso (SpectreRF)** and analyzed with **MATLAB** for UCR EE221 (RFIC Design), Spring 2023.

**Provenance:** the original Cadence library, MATLAB scripts, and LaTeX source were lost; only the submitted report PDF survived. This repository is a **2026 source reconstruction** from that PDF — the design values, topology, and loss model were recovered from the report's table, schematic screenshot, and result curves, then validated against the reported results with an independent ABCD-matrix computation (see table below). The reconstructed report documents every found inconsistency in an Errata appendix rather than silently fixing it.

**Author:** Ahmed Maksud — [ahmedmaksud.github.io](https://ahmedmaksud.github.io)

---

## The filter

<p align="center">
  <img src="schematic/rf_bandpass_schematic.png" width="820">
</p>

Two shunt LC tanks and two series LC resonators, all tuned to $f_0 = 2.4$ GHz, between 50 Ω ports. Component losses follow the schematic's `q = 50, fq = 2.4G` parameters: each inductor carries its series ESR $\omega_0 L/Q$; capacitors are effectively ideal (this is the loss model that reproduces the reported curves — see validation).

| Resonator | Elements | Tuned to |
|---|---|---|
| Shunt tank 1 | C1 = 12.18 pF ∥ L1 = 361.8 pH | 2.398 GHz |
| Series 1 | L2 = 73.52 nH + C2 = 59.92 fF | 2.398 GHz |
| Shunt tank 2 | C4 = 29.41 pF ∥ L3 = 149.5 pH | 2.400 GHz |
| Series 2 | L4 = 30.45 nH + C3 = 144.7 fF | 2.399 GHz |

## Results (original simulation, from the report)

<p align="center">
  <img src="report/figs/fig2-s11.png" width="470">
  <img src="report/figs/fig3-s21.png" width="470">
</p>

- **S11 < −10 dB across the passband** (plotted floor ≈ −15.7 dB near 2.4 GHz)
- Sharp S21 peak at 2.4 GHz with steep skirts: ≈ **−110 dB @ 1 GHz**, ≈ **−89 dB @ 4 GHz**
- **BW = 100 MHz → loaded Q = f₀/BW = 24**; passive noise figure ≈ passband insertion loss

<p align="center">
  <img src="report/figs/fig4-orders.png" width="560">
</p>

MATLAB comparison of 1st/2nd/4th-order responses (analog Butterworth band-pass prototypes): the 4th-order design trades component count for a flat passband and far steeper roll-off.

## Reconstruction validation

The recovered design was checked with an independent ABCD-matrix analysis (Python, committed nowhere — the MATLAB script below implements the same math):

| Quantity | Report | Reconstruction |
|---|---|---|
| S21 @ 1 GHz | ≈ −110 dB | −110.1 dB |
| S21 @ 4 GHz | ≈ −89 dB | −88.7 dB |
| S21 passband peak | ≈ −4.5 dB (Fig. 3) | −5.4 dB |
| S11 ≤ −10 dB band | "designed range" | 2.30–2.50 GHz |
| S11 minimum | −15.7 dB plotted | −55 dB (true null; the original's coarse ≈25 MHz sweep samples past it — visible as the kinked polyline in Fig. 2) |

The exact skirt agreement pins the topology and element values; the S11/S21 depth differences are explained by sweep resolution and the plotted-vs-claimed insertion loss discrepancy documented in the Errata.

## Repository layout

```
matlab/
├── sparams_ladder.m      # ABCD S-parameter analysis (recreates Figs. 2–3; prints metrics)
└── compare_orders.m      # Butterworth order comparison (recreates Fig. 4)
spice/
├── rf_bandpass.scs       # Spectre netlist + sp analysis (Virtuoso-compatible)
└── rf_bandpass.cir       # ngspice netlist (S11/S21 via the two-resistor method)
schematic/
├── rf_bandpass_schematic.tex   # circuitikz vector redraw (+ compiled .pdf/.png)
report/
├── main.tex              # reconstructed report source (IEEEtran) + Errata appendix
├── main.pdf              # compiled reconstruction (5 pages, matching the original)
└── figs/                 # original figures extracted from the submitted PDF
```

## Run it

- **MATLAB** (Signal Processing Toolbox for `butter`/`freqs`): run `matlab/sparams_ladder.m` and `matlab/compare_orders.m`. Set `capQ = 50` in the S-parameter script for the uniform-Q loss variant.
- **ngspice:** `ngspice spice/rf_bandpass.cir` — plots S11/S21 and writes `sparams.dat`.
- **Spectre/Virtuoso:** `spice/rf_bandpass.scs` netlists the same circuit with a 1–4 GHz `sp` analysis.
- **Report:** `pdflatex report/main.tex` (IEEEtran).

## Errata found during reconstruction

1. **C2/C3 units:** listed as pF in the submitted table, actually **fF** (schematic labels `59.92f`, `144.7f`; only fF resonates at 2.4 GHz).
2. **Capacitor ESR column:** inconsistent with uniform Q = 50 (decimal-exponent slips in the hand calculation); the simulated curves correspond to lossy inductors + effectively ideal capacitors.
3. **Insertion loss:** the report's NF section claims ≈ 1 dB, but Fig. 3 shows ≈ −4.5 dB at the peak (reconstruction: ≈ −5 dB).
4. **L3:** schematic label 149.8 pH vs. table 149.5 pH; the table value (exact 2.400 GHz tune) is used.
