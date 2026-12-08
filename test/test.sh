#!/bin/bash
# Démo minimale Neper + FEPX : tessellation -> maillage -> calcul EF -> visualisation
set -e
NP=${NP:-4}          # nombre de grains
NPROC=${NPROC:-4}    # nombre de processus MPI

# Check that Neper works properly through Python
python3 neper_commands.py # Check T, M and V modules

# Download simple example from FEPX and run it with MPI
wget https://fepx.info/_downloads/6b2258b84d6ad032dc075e901ef8ba51/simulation.cfg
mpirun -np $NPROC fepx

# Generate image of results
# Example taken from https://fepx.info/doc/tutorials/simple_simulation.html
neper -S simulation.sim -resmesh stress,strain
neper -V simulation.sim -step 1 -datanodecoo coo -datanodecoofact 10 -showelt1d all \
    -dataelt1drad 0.004 -dataelt3dedgerad 0.0015 -dataelt3dedgecol 32:32:32 -cameraangle \
    13.5 -imagesize 800:800 -dataeltcol stress33 -dataeltscale \
    200:250:300:350:400:450:500:550 -print img_stress33_step1
