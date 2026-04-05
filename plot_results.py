#!/usr/bin/env python3

import json
import matplotlib.pyplot as plt
import matplotlib.ticker as ticker

RESULTS_FILE = "nldm_results.json"

INPUT_TRANSITIONS = [0.0100, 0.0231, 0.0531, 0.1225, 0.2823, 0.6507, 1.5000]
LOAD_CAPS         = [0.0005, 0.0013, 0.0035, 0.0094, 0.0249, 0.0662, 0.1758]

TIN_IDX   = 3
TIN_LABEL = "0.1225 ns"

INVERTERS = ["invx1", "invx2", "invx4", "invx8"]

COLORS = {
    "invx1": "#1f77b4",
    "invx2": "#ff7f0e",
    "invx4": "#2ca02c",
    "invx8": "#d62728",
}


def load():
    with open(RESULTS_FILE) as f:
        return json.load(f)


def get_row(results, cell, table):
    return results[cell][table][TIN_IDX]


def plot_delay_vs_load(results):
    fig, axes = plt.subplots(1, 2, figsize=(12, 5), sharey=False)
    fig.suptitle(
        f"Propagation Delay vs Output Load — Inverter Family\n"
        f"(SKY130 TT, 25 °C, VDD = 1.8 V, t$_{{in}}$ = {TIN_LABEL})",
        fontsize=13
    )

    for ax, table, title in zip(
        axes,
        ["cell_rise", "cell_fall"],
        ["Cell Rise Delay (t$_{in}$↓ → Y↑)", "Cell Fall Delay (t$_{in}$↑ → Y↓)"]
    ):
        for cell in INVERTERS:
            row = get_row(results, cell, table)
            xs = [LOAD_CAPS[j] for j, v in enumerate(row) if v is not None]
            ys = [v             for v in row             if v is not None]
            ax.plot(xs, ys, marker="o", label=cell, color=COLORS[cell], linewidth=2)

        ax.set_xlabel("Output Load Capacitance (pF)", fontsize=11)
        ax.set_ylabel("Delay (ns)", fontsize=11)
        ax.set_title(title, fontsize=11)
        ax.legend(fontsize=10)
        ax.grid(True, linestyle="--", alpha=0.5)
        ax.xaxis.set_major_formatter(ticker.FormatStrFormatter("%.4f"))

    plt.tight_layout()
    out = "delay_vs_load_inverters.png"
    plt.savefig(out, dpi=150)
    print(f"[saved] {out}")
    plt.close()


if __name__ == "__main__":
    results = load()
    plot_delay_vs_load(results)
