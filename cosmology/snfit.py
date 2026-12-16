"""Fit Pantheon+ supernovae with flat LCDM and with the Janus solution.

Usage: python snfit.py Pantheon+SH0ES.dat [Pantheon+SH0ES_STAT+SYS.cov]

Without the covariance file, only diagonal errors are used.
The absolute magnitude M is marginalised analytically, so only the shape
of the Hubble diagram is fitted, not H0.
"""
import sys
import numpy as np
from scipy.integrate import quad
from scipy.optimize import minimize_scalar


def dl_lcdm(z, om):
    """Luminosity distance in units of c/H0, flat LCDM."""
    E = lambda x: np.sqrt(om * (1 + x) ** 3 + 1 - om)
    return (1 + z) * quad(lambda x: 1 / E(x), 0, z)[0]


def dl_janus(z, q0):
    """Mattig formula, valid for q0 < 0 while 1 + 2 q0 z > 0."""
    return (z * q0 + (q0 - 1) * (np.sqrt(1 + 2 * q0 * z) - 1)) / q0**2


def chi2(model, p, z, mu, Ci):
    """Chi-square with the magnitude offset marginalised."""
    r = mu - 5 * np.log10([model(zi, p) for zi in z])
    one = np.ones(len(z))
    r = r - (one @ Ci @ r) / (one @ Ci @ one)
    return r @ Ci @ r


cols = open(sys.argv[1]).readline().split()
d = np.genfromtxt(sys.argv[1], names=cols, skip_header=1, dtype=None,
                  encoding=None)
# Drop Cepheid calibrators and very low redshifts (peculiar velocities).
sel = (d["zHD"] > 0.01) & (d["IS_CALIBRATOR"] == 0)
z, mu, err = d["zHD"][sel], d["m_b_corr"][sel], d["m_b_corr_err_DIAG"][sel]
if len(sys.argv) > 2:
    c = np.loadtxt(sys.argv[2])
    n = int(c[0])
    Ci = np.linalg.inv(c[1:].reshape(n, n)[np.ix_(sel, sel)])
else:
    Ci = np.diag(1 / err**2)
print(f"{sel.sum()} supernovae, z from {z.min():.3f} to {z.max():.2f}")

# Janus needs 1 + 2 q0 z > 0 for every supernova.
qmin = -0.5 / z.max() + 1e-4
for name, model, bounds in [("LCDM  Omega_m", dl_lcdm, (0.05, 0.6)),
                            ("Janus q0     ", dl_janus, (qmin, -1e-3))]:
    r = minimize_scalar(lambda p: chi2(model, p, z, mu, Ci),
                        bounds=bounds, method="bounded")
    print(f"{name} = {r.x:+.3f}   chi2 = {r.fun:.1f} for {len(z) - 2} dof")
