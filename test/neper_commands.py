import neper

neper.T(n=4, id=1, o="simulation")				# neper -T -n 4 -id 1 -o poly
neper.M("simulation.tess", part=4)  				# neper -M poly.tess -part 4
neper.V("simulation.tess", datacellcol="id", print="img")     # neper -V poly.tess -datacellcol id -print img
