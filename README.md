# RF-bandpass: 4th-Order 2.4 GHz Band-Pass Filter

Design and S-parameter analysis of a **4th-order shunt-first band-pass filter** for the 2.3–2.5 GHz band (Wi-Fi/Bluetooth ISM).
The design is cross-validated with two independent solvers, ngspice and MATLAB.

**Author:** Ahmed Maksud, [ahmedmaksud.github.io](https://ahmedmaksud.github.io)

---

## The filter

![Circuit schematic](schematic.png)

Two shunt LC tanks and two series LC resonators sit between 50 Ω ports, and all of them are tuned to $f_0 = 2.4$ GHz.
The component losses follow the design value of `Q = 50` at `fq = 2.4 GHz`.
Each inductor carries its series ESR $R_s = \omega_0 L / Q$, and the capacitors are treated as ideal.
This is the loss model behind the curves below, as shown in the [Validation](#validation-two-independent-solvers-agree) section.

| Component | Value | Inductor ESR $\omega_0 L/Q$ |
|---|---|---|
| C1 | 12.18 pF | |
| C2 | 59.92 fF | |
| C3 | 144.7 fF | |
| C4 | 29.41 pF | |
| L1 | 361.8 pH | 0.109 Ω |
| L2 | 73.52 nH | 22.17 Ω |
| L3 | 149.5 pH | 0.045 Ω |
| L4 | 30.45 nH | 9.18 Ω |

Each LC pair resonates at the band center.

| Resonator | Elements | Tuned to |
|---|---|---|
| Shunt tank 1 | C1 = 12.18 pF ∥ L1 = 361.8 pH | 2.398 GHz |
| Series 1 | L2 = 73.52 nH + C2 = 59.92 fF | 2.398 GHz |
| Shunt tank 2 | C4 = 29.41 pF ∥ L3 = 149.5 pH | 2.400 GHz |
| Series 2 | L4 = 30.45 nH + C3 = 144.7 fF | 2.399 GHz |

The circuit is driven from Port 1 with a 50 Ω source and terminated into Port 2 with a 50 Ω load.
ngspice extracts the S-parameters with the classic two-resistor method, using a 1 V AC source behind a 50 Ω source resistor into a 50 Ω load.
The transmission is $S_{21} = 2\,V_\text{out}/V_s$ and the reflection is $S_{11} = 2\,V_\text{in}/V_s - 1$.

## Analysis

**$S_{11}$ (reflection).**
It stays below −10 dB across the passband, which confirms a good input match to the 50 Ω source.

**$S_{21}$ (transmission and insertion loss).**
It has a sharp peak at 2.4 GHz with steep skirts, near **−110 dB at 1 GHz** and **−89 dB at 4 GHz**, so out-of-band signals are strongly rejected.
The passband peak sits near **−5 dB**.
This loss comes from the inductor ESRs at Q = 50, not from any impedance mismatch.

<p align="center">
  <img src="matlab-s11.png" width="420">
  <img src="matlab-s21.png" width="420">
</p>

<p align="center"><em>MATLAB ABCD-matrix S<sub>11</sub> and S<sub>21</sub>, computed independently of the ngspice run.</em></p>

### Filter-order comparison

A 4th-order design is easier to appreciate next to lower orders.
The plot below shows analog Butterworth band-pass prototypes at 2.4 GHz from `compare_orders.m`.
The 1st-order filter in blue has a broad passband and a shallow roll-off.
The 2nd-order filter in orange is narrower and has a steeper transition.
The 4th-order filter in yellow has a flat, well-defined passband and the sharpest skirts of the three.
A higher order needs more components and is more sensitive to tolerances, but it gives the selectivity needed to isolate the 2.4 GHz band.

<p align="center">
  <img src="matlab-orders.png" width="560">
</p>

### Q-factor

The loaded quality factor is $Q = f_c / \mathrm{BW}$.
The filter is a 4th-order Butterworth design for the 2.3–2.5 GHz band, so the design bandwidth is 200 MHz, a fractional bandwidth of 8.33% that sets the component values above.

$$Q = \frac{2.4\ \text{GHz}}{0.2\ \text{GHz}} = 12.$$

In simulation, the −3 dB band runs from 2.31 to 2.49 GHz (180 MHz), so the loaded Q is about 13: the inductor ESR at Q = 50 rounds off the passband edges and narrows the band slightly.
A loaded Q of 12 to 13 makes the filter moderately selective, a good balance for the 2.4 GHz ISM band used by Wi-Fi and Bluetooth, since it isolates the band without the tight tolerances a high-Q design would need.

### Noise figure

For a passive filter the noise figure equals the passband insertion loss.
The insertion loss read from $S_{21}$ is about **5 dB**, so the noise figure is about 5 dB.
The loss is set by the inductor Q, so higher-Q inductors would lower both the insertion loss and the noise figure.

## Validation: two independent solvers agree

Two independent calculations confirm the design.
One is a MATLAB ABCD-matrix cascade in `sparams_ladder.m`, and the other is an ngspice nodal S-parameter run in `rf_bandpass.cir`.
The two solvers use completely different math, an analytic 2×2 cascade versus a SPICE nodal solve, and they still agree to **0.01 dB** on the skirts and the peak.

| Quantity | MATLAB (ABCD cascade) | ngspice (nodal, 2-resistor) |
|---|---|---|
| S21 @ 1 GHz | −110.08 dB | −110.08 dB |
| S21 @ 4 GHz | −88.63 dB | −88.63 dB |
| S21 passband peak | −5.40 dB @ 2.405 GHz | −5.40 dB @ 2.404 GHz |
| S11 ≤ −10 dB band | 2.30–2.50 GHz | 2.31–2.49 GHz |
| **S11 true null** | **−58.7 dB @ 2.369 GHz** | **−58.65 dB @ 2.369 GHz** |

The close agreement across the skirts, the peak, and the deep S11 null confirms the design.

<p align="center">
  <img src="ngspice-sparams.png" width="640">
</p>

<p align="center"><em>ngspice S-parameters from a 3001-point sweep. The data is in <a href="sparams.dat"><code>sparams.dat</code></a>.</em></p>

## Run it

Everything is reproduced by one script.

```bash
./run_all.sh
```

It runs three steps in order.

1. **ngspice** (free) runs `ngspice -b rf_bandpass.cir`, which does the 3001-point sweep, prints the S21 and S11 `meas` values, and writes `sparams.dat`.
2. **MATLAB** (Signal Processing Toolbox for `butter` and `freqs`) runs three scripts.
   `sparams_ladder.m` writes the ABCD S-parameters to `matlab-s11.png` and `matlab-s21.png`, `compare_orders.m` writes `matlab-orders.png`, and `plot_sparams.m` reads `sparams.dat` and writes `ngspice-sparams.png`.
3. **schemdraw** (Python) runs `draw_schematic.py`, which writes `schematic.png`.
   If schemdraw is not already importable, `run_all.sh` falls back to `uv` or to a local `.venv` built from `requirements.txt`.

You can also run any piece on its own, and each file's header explains how.
Tested with ngspice 42.

## Repository layout

```
run_all.sh          # reproduces every result below
rf_bandpass.cir     # ngspice netlist (S11/S21 via the two-resistor method)
sparams_ladder.m    # MATLAB ABCD S-parameter analysis   -> matlab-s11/s21.png
compare_orders.m    # MATLAB filter-order comparison     -> matlab-orders.png
plot_sparams.m      # plots ngspice sparams.dat          -> ngspice-sparams.png
draw_schematic.py   # schemdraw schematic (no LaTeX)     -> schematic.png
requirements.txt    # Python deps for draw_schematic.py
sparams.dat         # committed ngspice output (3001-point sweep)
*.png               # committed result plots and schematic
```
