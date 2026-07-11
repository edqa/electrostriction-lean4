import numpy as np
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch

plt.rcParams.update({
    "font.family": "serif",
    "font.size": 8,
    "mathtext.fontset": "cm",
    "axes.linewidth": 0.7,
})

fig = plt.figure(figsize=(3.4, 5.6))

# ---------------- Panel (a): feedback loop schematic ----------------
ax1 = fig.add_axes([0.02, 0.56, 0.96, 0.42])
ax1.set_xlim(-0.3, 10.3)
ax1.set_ylim(0, 10)
ax1.axis("off")
ax1.text(0.1, 9.6, "(a)", fontsize=9, fontweight="bold")

# Nodes arranged on a circle
nodes = [
    (5.0, 8.6, "density fluctuation\n" + r"$\delta\rho > 0$"),
    (8.3, 6.3, "permittivity rises\n" + r"$\epsilon_m\uparrow$ (Clausius-Mossotti)"),
    (8.1, 3.0, "LSPR red-shifts\n" + r"$\Delta_\omega\uparrow$ (blue-detuned)"),
    (5.0, 0.9, "field collapses\n" + r"$|\mathbf{E}|^2\downarrow$"),
    (1.8, 3.0, "confinement drops\n" + r"$p_{\mathrm{es}}\downarrow$"),
    (1.4, 6.3, "modulus softens\n" + r"$K_T \rightarrow 0$"),
]

for (x, y, label) in nodes:
    box = FancyBboxPatch((x - 1.55, y - 0.62), 3.1, 1.24,
                         boxstyle="round,pad=0.08",
                         linewidth=0.8, edgecolor="0.25",
                         facecolor="0.94")
    ax1.add_patch(box)
    ax1.text(x, y, label, ha="center", va="center", fontsize=6.8)

# Arrows between consecutive nodes (loop)
def arrow(p, q, rad=0.25):
    a = FancyArrowPatch(p, q, connectionstyle=f"arc3,rad={rad}",
                        arrowstyle="-|>", mutation_scale=9,
                        linewidth=0.9, color="0.15", shrinkA=1, shrinkB=1)
    ax1.add_patch(a)

for a_p, a_q in [((6.3, 8.15), (7.5, 7.05)),
                 ((8.5, 5.6), (8.4, 3.72)),
                 ((7.1, 2.25), (6.1, 1.45)),
                 ((3.9, 1.45), (2.7, 2.3)),
                 ((1.6, 3.72), (1.4, 5.6)),
                 ((2.3, 7.05), (3.7, 8.15))]:
    arrow(a_p, a_q, 0.18)

ax1.text(5.0, 4.8, "destabilizing\nfeedback loop", ha="center", va="center",
         fontsize=7.5, style="italic", color="0.3")

# ---------------- Panel (b): stability phase diagram ----------------
ax2 = fig.add_axes([0.14, 0.065, 0.82, 0.42])
eps = 1.77
eta = (eps - 1.0) * (eps + 2.0) / (3.0 * (1.0 + 2.0 * eps))

x = np.linspace(0.02, 6.0, 800)          # blue-detuned side, x = Delta/Gamma
Qb = (2 * eps + 1) * (1 + x**2) / (12.0 * eta * x)

ax2.plot(x, Qb, color="black", lw=1.2)
ax2.fill_between(x, Qb, 60, color="#c7d9ee", alpha=0.9)
ax2.fill_between(x, 0, Qb, color="#f2e3d5", alpha=0.9)
ax2.axvspan(-3, 0, color="#f2e3d5", alpha=0.9)

# NPoM band
ax2.axhspan(10, 20, color="0.45", alpha=0.18, lw=0)
ax2.text(-2.8, 14.2, "typical NPoM $Q$", fontsize=6.8, color="0.25")

# minimum marker
Qmin = (2 * eps + 1) ** 2 / (2 * (eps - 1) * (eps + 2))
ax2.plot([1.0], [Qmin], marker="o", ms=3.5, color="black")
ax2.annotate(r"$Q_{\min}\approx 3.6$ at $\Delta_\omega=\Gamma$",
             xy=(1.0, Qmin), xytext=(1.7, 1.8),
             fontsize=6.8,
             arrowprops=dict(arrowstyle="-", lw=0.6, color="0.3"))

ax2.text(1.15, 38, "UNSTABLE\n(spinodal cavitation)", fontsize=7.5,
         ha="left", color="#1f4e79")
ax2.text(-2.8, 40, "STABLE", fontsize=7.5, color="#7a4a1f")
ax2.text(4.0, 6.0, "STABLE", fontsize=7.5, color="#7a4a1f")
ax2.text(-1.6, 5.5, "red-detuned:\npositive feedback,\nalways stable",
         fontsize=6.5, ha="center", color="0.3")

ax2.axvline(0, color="0.4", lw=0.7, ls=":")
ax2.set_xlim(-3, 6)
ax2.set_ylim(0, 55)
ax2.set_xlabel(r"detuning $\Delta_\omega/\Gamma$", fontsize=8)
ax2.set_ylabel(r"cavity quality factor $Q$", fontsize=8)
ax2.text(-2.95, 51, "(b)", fontsize=9, fontweight="bold")
ax2.tick_params(labelsize=7)

fig.savefig("fig1.pdf")
print("written")
