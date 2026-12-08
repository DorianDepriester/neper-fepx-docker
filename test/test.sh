#!/bin/bash
# Démo minimale Neper + FEPX : tessellation -> maillage -> calcul EF -> visualisation
set -e

# Ensure that neper_commands.py can be reached
SRC=$(dirname "$(readlink -f "$0")")
if [ "$(readlink -f "$SRC")" != "$(pwd)" ]; then
    cp "$SRC/neper_commands.py" .
fi

NP=${NP:-4}          # nombre de grains
NPROC=${NPROC:-2}    # nombre de processus MPI

# Check that Neper works properly through Python
python3 neper_commands.py # Check T, M and V modules

# Download simple example from FEPX and run it with MPI
wget https://raw.githubusercontent.com/neperfepx/FEPX/refs/heads/main/tutorials/simple_simulation/simulation.cfg
grep -q "crystal_type" simulation.cfg || { echo "Downloaded config looks wrong"; exit 1; } # Check that the file has been downloaded
mpirun -np $NPROC fepx

# Generate image of results
# Example taken from https://fepx.info/doc/tutorials/simple_simulation.html
neper -S simulation.sim -resmesh stress,strain
neper -V simulation.sim -step 1 -datanodecoo coo -datanodecoofact 10 -showelt1d all \
    -dataelt1drad 0.004 -dataelt3dedgerad 0.0015 -dataelt3dedgecol 32:32:32 -cameraangle \
    13.5 -imagesize 800:800 -dataeltcol stress33 -dataeltscale \
    200:250:300:350:400:450:500:550 -print img_stress33_step1

# Now check that all requested files are present
EXPECTED_FILES=(
    "simulation.tess"
    "simulation.msh"
    "img.png"
    "simulation.sim/inputs/simulation.cfg"
    "simulation.sim/inputs/simulation.msh"
    "simulation.sim/results/elts/ori/ori.step2"
    "simulation.sim/results/elts/stress/stress.step2"
    "simulation.sim/results/elts/strain/strain.step2"
    "simulation.sim/results/nodes/coo/coo.step2"
    "img_stress33_step1.png"
    "img_stress33_step1-scale3d.png"
)

echo "Checking expected output files..."
ERROR=0
for f in "${EXPECTED_FILES[@]}"; do
    if [ ! -s "$f" ]; then
        echo "  MISSING OR EMPTY: $f"
        ERROR=1
    else
        echo "  OK: $f"
    fi
done

# Check that no FEPX output file is empy
for f in $(find simulation.sim -name "*.step2" 2>/dev/null); do
    if [ ! -s "$f" ]; then
        echo "  EMPTY RESULT: $f"
        ERROR=1
    fi
done

if [ $ERROR -ne 0 ]; then
    echo "TEST FAILED: some expected files are missing or empty."
    exit 1
fi

echo "TEST PASSED: all expected files are present."
