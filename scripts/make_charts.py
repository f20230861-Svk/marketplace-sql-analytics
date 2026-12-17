"""Build the README charts from results/*.csv (static PNGs)."""
import pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager
fam = "Liberation Sans" if any("Liberation Sans" in f.name for f in font_manager.fontManager.ttflist) else "DejaVu Sans"
plt.rcParams.update({"font.family": fam, "font.size": 10, "axes.edgecolor": "#cccccc", "axes.labelcolor": "#666666",
                     "xtick.color": "#666666", "ytick.color": "#666666", "axes.spines.top": False, "axes.spines.right": False,
                     "axes.grid": True, "grid.color": "#ececec", "grid.linewidth": 0.8, "axes.axisbelow": True})
BLUE, ORANGE, INK, MUTED = "#257de0", "#f47230", "#191919", "#666666"
R = lambda n: pd.read_csv(f"results/{n}.csv")
import os; os.makedirs("charts", exist_ok=True)

def title(ax, t, sub):
    ax.set_title(t, loc="left", fontsize=13, fontweight="bold", color=INK, pad=22)
    ax.text(0, 1.02, sub, transform=ax.transAxes, fontsize=9.5, color=MUTED)

# 1 Delivery vs reviews
d = R("04_delivery_vs_reviews"); d["label"] = d.delivery_bucket.str[3:]
fig, ax = plt.subplots(figsize=(8, 4.2), dpi=150)
cols = [BLUE if "late" not in l else ORANGE for l in d.label]
b = ax.bar(d.label, d.avg_review, color=cols, width=0.55)
for r, v, p in zip(b, d.avg_review, d.pct_1_2_star):
    ax.text(r.get_x()+r.get_width()/2, v+0.06, f"{v:.2f}", ha="center", fontsize=9.5, color=INK, fontweight="bold")
    ax.text(r.get_x()+r.get_width()/2, 0.12, f"{p:.0f}% gave\n1–2 stars", ha="center", fontsize=8, color="white")
ax.set_ylim(0, 5); ax.set_ylabel("Average review (1–5)"); ax.tick_params(axis="x", labelsize=8.5)
title(ax, "Late deliveries destroy ratings", "Average review score by delivery date vs the promised date · 95,560 delivered orders · orange = late")
fig.tight_layout(); fig.savefig("charts/01_delivery_vs_reviews.png"); plt.close(fig)

# 2 Monthly GMV and late %, small multiples (no dual axis)
m = R("02_monthly_trend"); x = range(len(m)); lab = [s[2:].replace("-", "/") for s in m.purchase_month]
fig, (a1, a2) = plt.subplots(2, 1, figsize=(8, 5.2), dpi=150, sharex=True, gridspec_kw={"height_ratios": [3, 2]})
a1.bar(x, m.gmv_brl/1e3, color=BLUE, width=0.6)
nov = list(m.purchase_month).index("2017-11")
a1.annotate("Nov-17 (Black Friday)\nGMV +52% MoM", (nov, m.gmv_brl[nov]/1e3), xytext=(nov-7.5, 780), fontsize=8.5, color=INK,
            arrowprops=dict(arrowstyle="-", color=MUTED, lw=0.8))
a1.set_ylabel("GMV (BRL '000)")
a2.plot(x, m.late_pct, color=ORANGE, lw=2, marker="o", ms=3.5)
for i in [nov, list(m.purchase_month).index("2018-03")]:
    a2.text(i, m.late_pct[i]+1.4, f"{m.late_pct[i]:.0f}%", ha="center", fontsize=8.5, color=INK, fontweight="bold")
a2.set_ylabel("Late deliveries (%)"); a2.set_ylim(0, 24)
a2.set_xticks(list(x)); a2.set_xticklabels(lab, rotation=90, fontsize=8)
title(a1, "Late deliveries spike when volume jumps", "Monthly GMV (top) and share of orders delivered after the estimated date (bottom) · Jan-2017 to Aug-2018")
fig.tight_layout(); fig.savefig("charts/02_monthly_gmv_late.png"); plt.close(fig)

# 3 Seller concentration
s = R("07_seller_concentration")
fig, ax = plt.subplots(figsize=(8, 3.8), dpi=150)
b = ax.bar(s.decile.astype(str), s.gmv_share_pct, color=BLUE, width=0.55)
for r, v in zip(b, s.gmv_share_pct):
    ax.text(r.get_x()+r.get_width()/2, v+1, f"{v:.1f}%", ha="center", fontsize=9, color=INK)
ax.set_xlabel("Seller decile by GMV (1 = top 10% of sellers, ~303 each)"); ax.set_ylabel("Share of GMV (%)"); ax.set_ylim(0, 78)
title(ax, "Top 10% of sellers make two-thirds of GMV", "Share of marketplace GMV by seller decile · 3,029 sellers with at least one completed order")
fig.tight_layout(); fig.savefig("charts/03_seller_concentration.png"); plt.close(fig)

# 4 Instalments and order value
p = R("08_payments"); p["label"] = p.apply(lambda r: f"Card, {r.installment_band} instalment{'s' if r.installment_band!='1 (full payment)' else ''}" if r.main_method=="credit_card" else r.main_method.replace("_"," ").title(), axis=1)
p["label"] = p["label"].str.replace("Card, 1 (full payment) instalment", "Card, paid in full")
p = p.sort_values("avg_paid_brl")
fig, ax = plt.subplots(figsize=(8, 3.8), dpi=150)
b = ax.barh(p.label, p.avg_paid_brl, color=BLUE, height=0.55)
for r, v, sh in zip(b, p.avg_paid_brl, p.order_share_pct):
    ax.text(v+4, r.get_y()+r.get_height()/2, f"BRL {v:.0f}  ·  {sh:.0f}% of orders", va="center", fontsize=8.5, color=INK)
ax.set_xlabel("Average amount paid per order (BRL)"); ax.set_xlim(0, 450); ax.grid(axis="y", visible=False)
title(ax, "Bigger baskets are paid in instalments", "Average order value by payment method and number of card instalments")
fig.tight_layout(); fig.savefig("charts/04_payments_aov.png"); plt.close(fig)
print("charts done")
