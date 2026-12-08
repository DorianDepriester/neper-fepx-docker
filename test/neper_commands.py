import os, neper
n = int(os.environ.get("NP", 4))
part = int(os.environ.get("NPROC", 2))

neper.T(n=n, id=1, o="simulation")        # neper -T -n 4 -id 1 -o simulation
neper.M("simulation.tess", part=part)  		# neper -M poly.tess -part 4
neper.V("simulation.tess", datacellcol="id", print="img") # neper -V simulation.tess -datacellcol id -print img
