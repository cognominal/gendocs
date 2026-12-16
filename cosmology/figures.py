"""Generate every figure of the cosmology tutorial into figs/*.svg.

Run through build.py, which supplies matplotlib, numpy, scipy and camb.
All curves are computed here from the formulas given in the text; no
observational data files are used. Measured values quoted in figure 9
(H0 measurements) are typed in from the papers cited in the bibliography.
"""

import os
import sys

import matplotlib

matplotlib.use("svg")
import matplotlib.pyplot as plt
import numpy as np
from scipy.integrate import quad, solve_ivp

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "figs")
os.makedirs(OUT, exist_ok=True)

plt.rcParams.update(
    {
        "font.family": "serif",
        "font.size": 10,
        "axes.spines.top": False,
        "axes.spines.right": False,
        "axes.grid": True,
        "grid.alpha": 0.25,
        "legend.frameon": False,
        "svg.fonttype": "path",
    }
)

C_LCDM = "#1f4e79"
C_JANUS = "#b5452b"
C_EDS = "#6b6b6b"
C_MILNE = "#3a8a4f"
C_EXTRA = "#8a5ca8"

C_KM = 299792.458  # km/s


def save(fig, name):
    path = os.path.join(OUT, name + ".svg")
    fig.tight_layout()
    fig.savefig(path)
    plt.close(fig)
    print("wrote", path)


# ---------------------------------------------------------------- distances


def dl_flat(z, om, ol, orad=0.0):
    """Luminosity distance in units of c/H0 for a flat-or-curved FLRW model."""
    ok = 1.0 - om - ol - orad

    def e(zz):
        return np.sqrt(orad * (1 + zz) ** 4 + om * (1 + zz) ** 3 + ok * (1 + zz) ** 2 + ol)

    dc = quad(lambda zz: 1.0 / e(zz), 0, z)[0]
    if abs(ok) < 1e-8:
        dm = dc
    elif ok > 0:
        dm = np.sinh(np.sqrt(ok) * dc) / np.sqrt(ok)
    else:
        dm = np.sin(np.sqrt(-ok) * dc) / np.sqrt(-ok)
    return (1 + z) * dm


def dl_mattig(z, q0):
    """Mattig luminosity distance (c/H0 units), dust-only FLRW, any q0."""
    return z + z * z * (1 - q0) / (1 + q0 * z + np.sqrt(1 + 2 * q0 * z))


def fig_hubble():
    z = np.linspace(0.01, 1.6, 200)
    models = [
        ("ΛCDM (Ωm=0.315, ΩΛ=0.685)", [dl_flat(zz, 0.315, 0.685) for zz in z], C_LCDM, "-"),
        ("Janus, Mattig with q0 = −0.087", dl_mattig(z, -0.087), C_JANUS, "--"),
        ("Einstein–de Sitter (Ωm=1)", dl_mattig(z, 0.5), C_EDS, ":"),
        ("Empty (Milne, q0 = 0)", dl_mattig(z, 0.0), C_MILNE, "-."),
    ]
    fig, (a1, a2) = plt.subplots(2, 1, figsize=(6.2, 6.0), sharex=True,
                                 gridspec_kw={"height_ratios": [2, 1.2]})
    milne = np.array(dl_mattig(z, 0.0))
    for lab, d, col, ls in models:
        d = np.array(d)
        mu = 5 * np.log10(d * C_KM / 70.0) + 25
        a1.plot(z, mu, ls, color=col, label=lab, lw=1.6)
        a2.plot(z, 5 * np.log10(d / milne), ls, color=col, lw=1.6)
    a1.set_ylabel("distance modulus μ (H0 = 70)")
    a1.legend(fontsize=8, loc="lower right")
    a2.set_ylabel("Δμ vs empty universe")
    a2.set_xlabel("redshift z")
    a2.axhline(0, color="k", lw=0.5)
    save(fig, "hubble_diagram")


# ---------------------------------------------------------------- a(t)


def scale_factor_history(om, ol, orad=0.0, h0=1.0):
    """Integrate da/dt from a tiny a to a=1 and beyond; time in units of 1/H0."""
    ok = 1 - om - ol - orad

    def adot(t, y):
        a = y[0]
        val = orad / a**2 + om / a + ok + ol * a**2
        return [h0 * np.sqrt(max(val, 0.0))]

    a0 = 1e-4
    sol = solve_ivp(adot, [0, 3.0], [a0], max_step=0.005, rtol=1e-8)
    t = sol.t
    a = sol.y[0]
    t_now = np.interp(1.0, a, t)
    return t - t_now, a


def fig_scale_factor():
    fig, ax = plt.subplots(figsize=(6.2, 3.8))
    for lab, (om, ol), col, ls in [
        ("ΛCDM", (0.315, 0.685), C_LCDM, "-"),
        ("Einstein–de Sitter", (1.0, 0.0), C_EDS, ":"),
        ("Empty (Milne)", (0.0, 0.0), C_MILNE, "-."),
    ]:
        t, a = scale_factor_history(om, ol)
        m = a < 3.5
        ax.plot(t[m], a[m], ls, color=col, lw=1.6, label=lab)
    # Janus-like: dust with negative total density Ω = 2 q0 = -0.174 and open
    # curvature. Exact solution (H0 = 1, a0 = 1): a = A cosh^2 u,
    # t = (A / sqrt(C)) (u + sinh(2u) / 2), with A = a_min = -Ω / (1 - Ω),
    # C = 1 / (1 - A). The scale factor has a minimum A at u = 0.
    om = -0.174
    A = -om / (1 - om)
    C = 1 / (1 - A)
    u0 = np.arccosh(np.sqrt(1 / A))
    u = np.linspace(0, 2.6, 400)
    a = A * np.cosh(u) ** 2
    t = (A / np.sqrt(C)) * ((u + np.sinh(2 * u) / 2) - (u0 + np.sinh(2 * u0) / 2))
    m = a < 3.5
    ax.plot(t[m], a[m], "--", color=C_JANUS, lw=1.6, label="Janus-like dust fit (Ω = 2q0 = −0.174)")
    ax.plot(t[0], a[0], "o", color=C_JANUS, ms=5)
    ax.annotate("minimum size a = 0.148\n(z ≈ 5.7): the dust-only\nfit cannot go further back",
                xy=(t[0], a[0]), xytext=(t[0] + 0.05, 0.75), fontsize=7.5,
                arrowprops=dict(arrowstyle="->", lw=0.6))
    ax.axhline(1, color="k", lw=0.5)
    ax.axvline(0, color="k", lw=0.5)
    ax.set_xlabel("time from today, in units of 1/H0  (1/H0 ≈ 14.5 Gyr)")
    ax.set_ylabel("scale factor a(t)")
    ax.set_xlim(-1.3, 1.6)
    ax.set_ylim(0, 3.2)
    ax.legend(fontsize=8, loc="upper left")
    save(fig, "scale_factor")


def fig_densities():
    a = np.logspace(-6, 1, 400)
    orad, om, ol = 9.1e-5, 0.315, 0.685
    r = orad * a**-4
    m = om * a**-3
    l = ol * np.ones_like(a)
    tot = r + m + l
    fig, ax = plt.subplots(figsize=(6.2, 3.6))
    ax.plot(a, r / tot, color=C_EXTRA, lw=1.6, label="radiation")
    ax.plot(a, m / tot, color=C_LCDM, lw=1.6, label="matter (dark + baryons)")
    ax.plot(a, l / tot, color=C_JANUS, lw=1.6, label="cosmological constant Λ")
    ax.set_xscale("log")
    ax.set_xlabel("scale factor a  (today a = 1)")
    ax.set_ylabel("fraction of total density")
    ax.axvline(1, color="k", lw=0.5)
    aeq = orad / om
    ax.annotate("matter–radiation\nequality, z ≈ 3400", xy=(aeq, 0.5), xytext=(1e-5, 0.62),
                fontsize=8, arrowprops=dict(arrowstyle="->", lw=0.6))
    ax.annotate("matter–Λ\nequality, z ≈ 0.3", xy=((om / ol) ** (1 / 3), 0.5), xytext=(0.6, 0.15),
                fontsize=8, arrowprops=dict(arrowstyle="->", lw=0.6))
    ax.legend(fontsize=8, loc="center left")
    save(fig, "densities")


# ---------------------------------------------------------------- CMB


def fig_cmb():
    try:
        import camb
    except ImportError:
        print("camb missing: skipping CMB figures", file=sys.stderr)
        return

    def spectrum(ombh2, omch2, H0=67.4, omk=0.0, mnu=0.06):
        p = camb.set_params(H0=H0, ombh2=ombh2, omch2=omch2, omk=omk, mnu=mnu,
                            As=2.1e-9, ns=0.965, tau=0.054, lmax=2600)
        res = camb.get_results(p)
        cl = res.get_cmb_power_spectra(p, CMB_unit="muK")["total"]
        ell = np.arange(cl.shape[0])
        return ell, cl[:, 0], res

    ell, tt, res = spectrum(0.0224, 0.120)
    fig, ax = plt.subplots(figsize=(6.2, 3.6))
    ax.plot(ell[2:2500], tt[2:2500], color=C_LCDM, lw=1.4)
    ax.set_xscale("log")
    ax.set_xlabel(r"multipole $\ell$  (angular scale ≈ 180°/$\ell$)")
    ax.set_ylabel(r"$D_\ell = \ell(\ell+1)C_\ell/2\pi$  [μK²]")
    for x, lab in [(220, "1st peak"), (540, "2nd"), (810, "3rd")]:
        i = int(x)
        ax.annotate(lab, xy=(i, tt[i]), xytext=(i * 0.9, tt[i] + 600), fontsize=8, ha="center")
    ax.annotate("Sachs–Wolfe\nplateau", xy=(10, tt[10]), xytext=(4, 2600), fontsize=8)
    ax.annotate("damping tail", xy=(1800, tt[1800]), xytext=(1100, 3200), fontsize=8,
                arrowprops=dict(arrowstyle="->", lw=0.6))
    save(fig, "cmb_tt")

    fig, ax = plt.subplots(figsize=(6.2, 3.8))
    ax.plot(ell[2:2500], tt[2:2500], color=C_LCDM, lw=1.6, label="ΛCDM (Planck-like)")
    ell2, tt2, _ = spectrum(0.0224, 0.0001, omk=0.0)
    ax.plot(ell2[2:2500], tt2[2:2500], "--", color=C_JANUS, lw=1.4,
            label="same baryons, no dark matter")
    ell3, tt3, _ = spectrum(0.035, 0.120)
    ax.plot(ell3[2:2500], tt3[2:2500], ":", color=C_EXTRA, lw=1.4,
            label="50% more baryons")
    ax.set_xscale("log")
    ax.set_xlabel(r"multipole $\ell$")
    ax.set_ylabel(r"$D_\ell$  [μK²]")
    ax.legend(fontsize=8, loc="upper left")
    save(fig, "cmb_variants")


# ---------------------------------------------------------------- galaxies


def fig_rotation():
    r = np.linspace(0.2, 30, 300)  # kpc
    G = 4.30091e-6  # kpc (km/s)^2 / Msun
    md, rd = 6e10, 3.0
    # Freeman exponential disk approximated by its enclosed mass (illustrative only)
    menc = md * (1 - np.exp(-r / rd) * (1 + r / rd))
    vdisk = np.sqrt(G * menc / r)
    rc, v0 = 4.0, 175.0
    vhalo = v0 * np.sqrt(1 - (rc / r) * np.arctan(r / rc))
    vtot = np.sqrt(vdisk**2 + vhalo**2)
    fig, ax = plt.subplots(figsize=(6.2, 3.6))
    ax.plot(r, vtot, color=C_LCDM, lw=1.8, label="observed-like total (flat)")
    ax.plot(r, vdisk, "--", color=C_EDS, lw=1.4, label="visible disk alone (falls off)")
    ax.plot(r, vhalo, ":", color=C_JANUS, lw=1.4, label="needed extra (dark halo)")
    ax.set_xlabel("radius [kpc]")
    ax.set_ylabel("circular speed [km/s]")
    ax.set_ylim(0, 260)
    ax.legend(fontsize=8, loc="lower right")
    save(fig, "rotation_curve")


# ---------------------------------------------------------------- tension


def fig_h0():
    # value, minus, plus, label  (see bibliography for each source)
    rows = [
        (67.4, 0.5, 0.5, "Planck 2018 CMB (ΛCDM)"),
        (67.9, 1.5, 1.5, "ACT DR4 CMB (ΛCDM)"),
        (69.8, 1.7, 1.7, "TRGB, Freedman 2021"),
        (73.3, 1.8, 1.7, "Lensing time delays, H0LiCOW 2020"),
        (73.04, 1.04, 1.04, "Cepheids + SNe, SH0ES 2022"),
    ]
    fig, ax = plt.subplots(figsize=(6.2, 2.9))
    for i, (v, lo, hi, lab) in enumerate(rows):
        col = C_LCDM if "CMB" in lab else C_JANUS
        ax.errorbar(v, i, xerr=[[lo], [hi]], fmt="o", color=col, capsize=3, ms=4)
        ax.text(v + hi + 0.4, i, lab, va="center", fontsize=8)
    ax.set_yticks([])
    ax.set_xlim(64, 84)
    ax.set_xlabel("H0  [km/s/Mpc]")
    ax.grid(axis="y", visible=False)
    ax.spines["left"].set_visible(False)
    save(fig, "h0_tension")


# ---------------------------------------------------------------- thermal history


def fig_timeline():
    events = [
        (1e-36, "inflation (hypothesis)"),
        (1e-11, "electroweak transition"),
        (1e-5, "quarks → hadrons"),
        (1.0, "neutrinos decouple"),
        (180, "nucleosynthesis (BBN)"),
        (5e4 * 3.15e7, "matter–radiation equality"),
        (3.8e5 * 3.15e7, "recombination: CMB released"),
        (1.5e8 * 3.15e7, "first stars"),
        (9.8e9 * 3.15e7, "Λ starts to dominate"),
        (13.8e9 * 3.15e7, "today"),
    ]
    fig, ax = plt.subplots(figsize=(6.2, 3.4))
    ax.set_xscale("log")
    ax.set_xlim(1e-38, 1e19)
    ax.set_ylim(-1, 1)
    ax.axhline(0, color="k", lw=1)
    for k, (t, lab) in enumerate(events):
        y = 0.55 if k % 2 == 0 else -0.55
        ax.plot([t, t], [0, y * 0.8], color=C_LCDM, lw=0.7)
        ax.plot(t, 0, "o", color=C_LCDM, ms=4)
        ax.text(t, y, lab, ha="center", va="center", fontsize=7.5, rotation=0)
    ax.set_yticks([])
    ax.set_xlabel("cosmic time [s]   (1 yr ≈ 3.2 × 10⁷ s)")
    ax.grid(False)
    ax.spines["left"].set_visible(False)
    save(fig, "timeline")


# ---------------------------------------------------------------- Janus pictures


def fig_janus_forces():
    fig, axes = plt.subplots(1, 3, figsize=(6.4, 1.9))
    cases = [
        ("+", "+", "attract", C_LCDM, C_LCDM, 1),
        ("−", "−", "attract", C_JANUS, C_JANUS, 1),
        ("+", "−", "repel", C_LCDM, C_JANUS, -1),
    ]
    for ax, (s1, s2, word, c1, c2, sign) in zip(axes, cases):
        ax.set_xlim(0, 4)
        ax.set_ylim(0, 2)
        ax.axis("off")
        for x, s, c in [(1, s1, c1), (3, s2, c2)]:
            ax.add_patch(plt.Circle((x, 1.1), 0.32, color=c))
            ax.text(x, 1.1, s, color="white", ha="center", va="center", fontsize=14, weight="bold")
        if sign > 0:
            ax.annotate("", xy=(1.5, 1.1), xytext=(2.0, 1.1), arrowprops=dict(arrowstyle="->", lw=1.5))
            ax.annotate("", xy=(2.5, 1.1), xytext=(2.0, 1.1), arrowprops=dict(arrowstyle="->", lw=1.5))
        else:
            ax.annotate("", xy=(0.3, 1.1), xytext=(0.65, 1.1), arrowprops=dict(arrowstyle="->", lw=1.5))
            ax.annotate("", xy=(3.7, 1.1), xytext=(3.35, 1.1), arrowprops=dict(arrowstyle="->", lw=1.5))
        ax.text(2, 0.3, word, ha="center", fontsize=10)
    save(fig, "janus_forces")


def fig_janus_bondi():
    fig, axes = plt.subplots(1, 2, figsize=(6.4, 2.1))
    titles = ["GR with one metric (Bondi 1957)", "Janus: two metrics"]
    for ax, title in zip(axes, titles):
        ax.set_xlim(0, 5)
        ax.set_ylim(0, 2)
        ax.axis("off")
        ax.set_title(title, fontsize=9)
    a = axes[0]
    a.add_patch(plt.Circle((1.6, 1.0), 0.3, color=C_LCDM))
    a.text(1.6, 1.0, "+m", color="w", ha="center", va="center", fontsize=9)
    a.add_patch(plt.Circle((0.7, 1.0), 0.3, color=C_JANUS))
    a.text(0.7, 1.0, "−m", color="w", ha="center", va="center", fontsize=9)
    a.annotate("", xy=(2.6, 1.0), xytext=(1.95, 1.0), arrowprops=dict(arrowstyle="->", lw=1.5))
    a.annotate("", xy=(1.55, 1.45), xytext=(0.7, 1.45), arrowprops=dict(arrowstyle="->", lw=1.5))
    a.text(2.6, 0.35, "both accelerate the same way:\n'runaway' pair", fontsize=7.5, ha="center")
    b = axes[1]
    b.add_patch(plt.Circle((1.4, 1.0), 0.3, color=C_LCDM))
    b.text(1.4, 1.0, "+m", color="w", ha="center", va="center", fontsize=9)
    b.add_patch(plt.Circle((3.6, 1.0), 0.3, color=C_JANUS))
    b.text(3.6, 1.0, "−m", color="w", ha="center", va="center", fontsize=9)
    b.annotate("", xy=(0.6, 1.0), xytext=(1.05, 1.0), arrowprops=dict(arrowstyle="->", lw=1.5))
    b.annotate("", xy=(4.4, 1.0), xytext=(3.95, 1.0), arrowprops=dict(arrowstyle="->", lw=1.5))
    b.text(2.5, 0.35, "they push each other apart\n(action = −reaction)", fontsize=7.5, ha="center")
    save(fig, "janus_bondi")


def fig_janus_lensing():
    # Thin-lens deflection by a smooth mass profile: positive mass converges,
    # negative mass diverges. Purely illustrative ray tracing.
    fig, axes = plt.subplots(1, 2, figsize=(6.4, 2.6), sharey=True)
    for ax, sgn, title, col in [(axes[0], 1, "positive-mass lens (converging)", C_LCDM),
                                (axes[1], -1, "negative-mass lens (diverging)", C_JANUS)]:
        ax.add_patch(plt.Circle((0, 0), 0.35, color=col, alpha=0.6))
        for b in np.linspace(-1.2, 1.2, 13):
            if abs(b) < 1e-6:
                ax.plot([-3, 3], [0, 0], color="k", lw=0.6)
                continue
            alpha = -sgn * 0.35 * b / (b * b + 0.15)
            ax.plot([-3, 0], [b, b], color="k", lw=0.6)
            ax.plot([0, 3], [b, b + 3 * alpha], color="k", lw=0.6)
        ax.set_xlim(-3, 3)
        ax.set_ylim(-2.2, 2.2)
        ax.set_title(title, fontsize=9)
        ax.set_xticks([])
        ax.set_yticks([])
        ax.grid(False)
        ax.text(-2.9, -2.0, "light from source →", fontsize=7.5)
    save(fig, "lensing_signs")


# ---------------------------------------------------------------- GU pictures


def fig_observerse():
    fig, ax = plt.subplots(figsize=(6.2, 3.3))
    ax.axis("off")
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 6)
    # base X^4
    xs = np.linspace(1, 9, 100)
    ax.plot(xs, 1 + 0.25 * np.sin(xs), color=C_LCDM, lw=2)
    ax.text(9.2, 1.0, "X⁴ (spacetime,\n no metric given)", fontsize=8, va="center")
    # fibres
    for x0 in [2.5, 5.0, 7.5]:
        y0 = 1 + 0.25 * np.sin(x0)
        ax.plot([x0, x0], [y0, y0 + 3.8], color=C_EDS, lw=1)
        ax.plot(x0, y0, "o", color=C_LCDM, ms=4)
    ax.text(5.15, 4.9, "fibre over x: every possible\nmetric at x (10 dimensions)", fontsize=8)
    # section
    ys = 1 + 0.25 * np.sin(xs) + 1.8 + 0.6 * np.sin(1.3 * xs)
    ax.plot(xs, ys, "--", color=C_JANUS, lw=1.6)
    ax.text(1.0, 3.6, "a section = a choice of metric\nat every point = 'an observation'", fontsize=8, color=C_JANUS)
    ax.text(0.2, 5.6, "Y¹⁴ = X⁴ × (10-dimensional fibres)", fontsize=9, weight="bold")
    save(fig, "observerse")


def main():
    fig_hubble()
    fig_scale_factor()
    fig_densities()
    fig_cmb()
    fig_rotation()
    fig_h0()
    fig_timeline()
    fig_janus_forces()
    fig_janus_bondi()
    fig_janus_lensing()
    fig_observerse()


if __name__ == "__main__":
    main()
