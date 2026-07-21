#!/usr/bin/env bash
# run_all.sh — reproduce every result in this repo with free, open tools.
#
#   1. ngspice  : S-parameter sweep -> sparams.dat, ngspice-sparams meas
#   2. MATLAB   : ABCD cross-check + order comparison + ngspice plot
#   3. schemdraw: circuit schematic (pure Python, no LaTeX)
#
set -euo pipefail
cd "$(dirname "$0")"

need() { command -v "$1" >/dev/null 2>&1 || { echo "ERROR: '$1' not found on PATH"; exit 1; }; }

echo "==> [1/3] ngspice: S-parameter sweep (3001 points)"
need ngspice
ngspice -b rf_bandpass.cir

echo "==> [2/3] MATLAB: ABCD S-params, order comparison, ngspice plot"
need matlab
matlab -batch "sparams_ladder; compare_orders; plot_sparams"

echo "==> [3/3] schemdraw: circuit schematic"
if python3 -c "import schemdraw" 2>/dev/null; then
    python3 draw_schematic.py
elif command -v uv >/dev/null 2>&1; then
    uv run --with schemdraw --with matplotlib python draw_schematic.py
else
    echo "    schemdraw missing and no uv; creating ./.venv"
    python3 -m venv .venv
    ./.venv/bin/python -m pip install -q -r requirements.txt
    ./.venv/bin/python draw_schematic.py
fi

echo
echo "==> done. Results:"
echo "    sparams.dat  ngspice-sparams.png  matlab-s11.png"
echo "    matlab-s21.png  matlab-orders.png  schematic.png"