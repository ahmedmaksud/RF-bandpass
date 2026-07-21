#!/usr/bin/env python3
"""
draw_schematic.py — render the 4th-order shunt-first band-pass filter schematic to schematic.png using schemdraw.
The topology mirrors the ngspice netlist rf_bandpass.cir:

  PORT1(50) -- shunt{C1 || L1+ESR} -- series{L2+ESR+C2}
            -- shunt{C4 || L3+ESR} -- series{L4+ESR+C3} -- PORT2(50)

Inductor ESRs are the series w0*L/Q resistors (Q = 50 at 2.4 GHz);
capacitors are effectively ideal. Run:  python3 draw_schematic.py
"""

import matplotlib
import schemdraw
import schemdraw.elements as elm

matplotlib.rcParams["savefig.facecolor"] = "white"

schemdraw.config(unit=2.2, fontsize=12)
d = schemdraw.Drawing()

# ---- Port 1: 1 V source + 50 ohm source resistor, on the far-left leg ----
d += elm.Ground()
d += elm.SourceSin().up().label("$V_s$", loc="left")
d += elm.Resistor().up().label("50 Ω", loc="left")
d += elm.Dot()
d += elm.Line().right().length(1.6).label("PORT1", loc="top")  # rail to node "in"
d += elm.Dot()
IN = d.here

# ---- shunt tank 1 at node "in": C1 (left leg) and L1+ESR (right leg) ----
d.push()
d += elm.Capacitor().down().label("$C_1$\n12.18 pF", loc="bottom")
d += elm.Ground()
d.pop()

d += elm.Line().right().length(2.2)
d += elm.Dot()
NODE_L1 = d.here
d.push()
d += elm.Inductor().down().label("$L_1$\n361.8 pH", loc="bottom")
d += elm.Resistor().down().label("0.109 Ω", loc="bottom")
d += elm.Ground()
d.pop()

# ---- series resonator 1: L2 + ESR + C2 to node "mid" ----
d += elm.Inductor().right().label("$L_2$  73.52 nH")
d += elm.Resistor().right().label("22.17 Ω")
d += elm.Capacitor().right().label("$C_2$  59.92 fF")
d += elm.Dot()
MID = d.here

# ---- shunt tank 2 at node "mid": C4 (left leg) and L3+ESR (right leg) ----
d.push()
d += elm.Capacitor().down().label("$C_4$\n29.41 pF", loc="bottom")
d += elm.Ground()
d.pop()

d += elm.Line().right().length(2.2)
d += elm.Dot()
d.push()
d += elm.Inductor().down().label("$L_3$\n149.5 pH", loc="bottom")
d += elm.Resistor().down().label("0.045 Ω", loc="bottom")
d += elm.Ground()
d.pop()

# ---- series resonator 2: L4 + ESR + C3 to node "out" ----
d += elm.Inductor().right().label("$L_4$  30.45 nH")
d += elm.Resistor().right().label("9.18 Ω")
d += elm.Capacitor().right().label("$C_3$  144.7 fF")
d += elm.Dot()

# ---- Port 2: 50 ohm load to ground ----
d += elm.Line().right().length(1.0).label("PORT2", loc="top")
d += elm.Resistor().down().label("50 Ω", loc="bottom")
d += elm.Ground()

d.save("schematic.png", dpi=200, transparent=False)
print("wrote schematic.png")