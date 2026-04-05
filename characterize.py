#!/usr/bin/env python3

import os, re, json, subprocess, argparse
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed

SKY130_LIB = os.environ.get(
    "SKY130_LIB",
    "/Users/tonygerges/.volare/volare/sky130/versions/"
    "0fe599b2afb6708d281543108caf8310912f54af/"
    "sky130A/libs.tech/ngspice/sky130.lib.spice"
)
CELLS_SP = str(Path(__file__).parent.resolve() / "cells.sp")
VDD    = 1.8
TEMP   = 25
CORNER = "tt"

INPUT_TRANSITIONS = [0.0100, 0.0231, 0.0531, 0.1225, 0.2823, 0.6507, 1.5000]
LOAD_CAPS         = [0.0005, 0.0013, 0.0035, 0.0094, 0.0249, 0.0662, 0.1758]

VLO  = round(0.2 * VDD, 4)
VMID = round(0.5 * VDD, 4)
VHI  = round(0.8 * VDD, 4)

WORK_DIR = Path("sim_work")

CELLS = {
    "invx1":   dict(ports=["A","Y","VDD","VSS"], toggle="A", static={},            out="Y", inv=True),
    "invx2":   dict(ports=["A","Y","VDD","VSS"], toggle="A", static={},            out="Y", inv=True),
    "invx4":   dict(ports=["A","Y","VDD","VSS"], toggle="A", static={},            out="Y", inv=True),
    "invx8":   dict(ports=["A","Y","VDD","VSS"], toggle="A", static={},            out="Y", inv=True),
    "nand2x1": dict(ports=["A","B","Y","VDD","VSS"], toggle="A", static={"B":VDD}, out="Y", inv=True),
    "nand2x2": dict(ports=["A","B","Y","VDD","VSS"], toggle="A", static={"B":VDD}, out="Y", inv=True),
    "nand2x4": dict(ports=["A","B","Y","VDD","VSS"], toggle="A", static={"B":VDD}, out="Y", inv=True),
    "nor2x1":  dict(ports=["A","B","Y","VDD","VSS"], toggle="A", static={"B":0},   out="Y", inv=True),
    "nor2x2":  dict(ports=["A","B","Y","VDD","VSS"], toggle="A", static={"B":0},   out="Y", inv=True),
    "nor2x4":  dict(ports=["A","B","Y","VDD","VSS"], toggle="A", static={"B":0},   out="Y", inv=True),
    "maj3x1":  dict(ports=["A","B","C","Y","VDD","VSS"], toggle="A", static={"B":VDD,"C":0}, out="Y", inv=True),
    "maj3x2":  dict(ports=["A","B","C","Y","VDD","VSS"], toggle="A", static={"B":VDD,"C":0}, out="Y", inv=True),
    "maj3x4":  dict(ports=["A","B","C","Y","VDD","VSS"], toggle="A", static={"B":VDD,"C":0}, out="Y", inv=True),
}

R_NMOS = 7190
R_PMOS = 17061


def _ns(t_ns):
    return f"{t_ns:.6f}ns"


def make_netlist(cell_name, info, tin_ns, cload_pf, sim_dir):
    settle = max(2.0, 5.0 * tin_ns)

    t_rise_start = 1.0
    t_rise_end   = t_rise_start + tin_ns
    t_fall_start = t_rise_end   + settle
    t_fall_end   = t_fall_start + tin_ns
    t_stop       = t_fall_end   + settle

    conn = []
    for p in info["ports"]:
        if   p == info["toggle"]: conn.append("IN")
        elif p == info["out"]:    conn.append("OUT")
        elif p == "VDD":          conn.append("VDD")
        elif p == "VSS":          conn.append("0")
        else:                     conn.append(f"net_{p}")

    static_lines = "".join(
        f"V_{pin} net_{pin} 0 DC {val}\n"
        for pin, val in info["static"].items()
    )

    if info["inv"]:
        measures = f"""\
.measure tran cell_fall
+ TRIG v(IN)  VAL={VMID} RISE=1
+ TARG v(OUT) VAL={VMID} FALL=1

.measure tran cell_rise
+ TRIG v(IN)  VAL={VMID} FALL=1
+ TARG v(OUT) VAL={VMID} RISE=1

.measure tran fall_transition
+ TRIG v(OUT) VAL={VHI} FALL=1
+ TARG v(OUT) VAL={VLO} FALL=1

.measure tran rise_transition
+ TRIG v(OUT) VAL={VLO} RISE=1
+ TARG v(OUT) VAL={VHI} RISE=1
"""
    else:
        measures = f"""\
.measure tran cell_rise
+ TRIG v(IN)  VAL={VMID} RISE=1
+ TARG v(OUT) VAL={VMID} RISE=1

.measure tran cell_fall
+ TRIG v(IN)  VAL={VMID} FALL=1
+ TARG v(OUT) VAL={VMID} FALL=1

.measure tran rise_transition
+ TRIG v(OUT) VAL={VLO} RISE=1
+ TARG v(OUT) VAL={VHI} RISE=1

.measure tran fall_transition
+ TRIG v(OUT) VAL={VHI} FALL=1
+ TARG v(OUT) VAL={VLO} FALL=1
"""

    netlist = f"""\
* Testbench: {cell_name}  tin={tin_ns}ns  cload={cload_pf}pF
.option scale=1
.lib "{SKY130_LIB}" {CORNER}
.temp {TEMP}
.include "{CELLS_SP}"

VDD VDD 0 DC {VDD}
{static_lines}
VIN IN 0 PWL(
+ 0                   0
+ {_ns(t_rise_start)}  0
+ {_ns(t_rise_end)}    {VDD}
+ {_ns(t_fall_start)}  {VDD}
+ {_ns(t_fall_end)}    0
+ )

XDUT {" ".join(conn)} {cell_name}
CLOAD OUT 0 {cload_pf}pF

{measures}
.print tran v(IN) v(OUT)
.tran 1ps {_ns(t_stop)}

.end
"""
    sp_path = sim_dir / f"{cell_name}_tin{tin_ns}_cl{cload_pf}.sp"
    sp_path.write_text(netlist)
    return sp_path


def run_ngspice(sp_path):
    result = subprocess.run(
        ["ngspice", "-b", str(sp_path)],
        capture_output=True, text=True, timeout=120
    )
    return result.stdout + result.stderr


def parse_measure(output, name):
    m = re.search(rf"{re.escape(name)}\s*=\s*([-+]?[\d.]+(?:[eE][-+]?\d+)?)",
                  output, re.IGNORECASE)
    if not m:
        return None
    val = float(m.group(1))
    if val < 0 or val > 100e-9:
        return None
    return val


TABLE_NAMES = ["cell_rise", "cell_fall", "rise_transition", "fall_transition"]
NI = len(INPUT_TRANSITIONS)
NC = len(LOAD_CAPS)


def _empty_tables():
    return {t: [[None]*NC for _ in range(NI)] for t in TABLE_NAMES}


def _run_point(args):
    cell_name, info, i, j, sim_dir = args
    tin   = INPUT_TRANSITIONS[i]
    cload = LOAD_CAPS[j]
    sp    = make_netlist(cell_name, info, tin, cload, sim_dir)
    out   = run_ngspice(sp)
    vals  = {}
    for name in TABLE_NAMES:
        v = parse_measure(out, name)
        vals[name] = round(v * 1e9, 6) if v is not None else None
    return i, j, vals


def characterize_cell(cell_name, info, workers=4, verbose=False):
    sim_dir = WORK_DIR / cell_name
    sim_dir.mkdir(parents=True, exist_ok=True)

    tables = _empty_tables()
    jobs = [(cell_name, info, i, j, sim_dir)
            for i in range(NI) for j in range(NC)]
    done  = 0
    total = NI * NC

    with ThreadPoolExecutor(max_workers=workers) as ex:
        futures = {ex.submit(_run_point, job): job for job in jobs}
        for fut in as_completed(futures):
            i, j, vals = fut.result()
            for name in TABLE_NAMES:
                tables[name][i][j] = vals[name]
            done += 1
            if verbose:
                tin   = INPUT_TRANSITIONS[i]
                cload = LOAD_CAPS[j]
                status = {k: (f"{v:.4f}" if v else "---") for k, v in vals.items()}
                print(f"  [{done:2d}/{total}] tin={tin}ns cload={cload}pF  "
                      + "  ".join(f"{k}={v}" for k, v in status.items()))

    return tables


def save_results(all_results, path="nldm_results.json"):
    with open(path, "w") as f:
        json.dump(all_results, f, indent=2)
    print(f"\n[saved] {path}")


def load_results(path="nldm_results.json"):
    with open(path) as f:
        return json.load(f)


def _req(cell_name):
    base = {
        "invx1":   (R_PMOS,       R_NMOS),
        "invx2":   (R_PMOS/2,     R_NMOS/2),
        "invx4":   (R_PMOS/4,     R_NMOS/4),
        "invx8":   (R_PMOS/8,     R_NMOS/8),
        "nand2x1": (R_PMOS,       2*R_NMOS),
        "nand2x2": (R_PMOS/2,     R_NMOS),
        "nand2x4": (R_PMOS/4,     R_NMOS/2),
        "nor2x1":  (2*R_PMOS,     R_NMOS),
        "nor2x2":  (R_PMOS,       R_NMOS/2),
        "nor2x4":  (R_PMOS/2,     R_NMOS/4),
        "maj3x1":  (2.5*R_PMOS,   2*R_NMOS),
        "maj3x2":  (2.5*R_PMOS/2, R_NMOS),
        "maj3x4":  (2.5*R_PMOS/4, R_NMOS/2),
    }
    return base.get(cell_name)


def rc_delay(cell_name, cload_pf):
    req = _req(cell_name)
    if req is None:
        return None
    c = cload_pf * 1e-12
    return {
        "cell_rise_rc": round(0.69 * req[0] * c * 1e9, 6),
        "cell_fall_rc": round(0.69 * req[1] * c * 1e9, 6),
    }


def _fmt_table(mat, title):
    hdr = f"{'tin\\cload':>10}" + "".join(f"{c:>9.4f}" for c in LOAD_CAPS)
    rows = [f"\n── {title} (ns) ──", hdr]
    for i, tin in enumerate(INPUT_TRANSITIONS):
        row = f"{tin:>10.4f}"
        for j in range(NC):
            v = mat[i][j]
            row += f"{v:>9.4f}" if v is not None else f"{'---':>9}"
        rows.append(row)
    return "\n".join(rows)


def print_report(all_results):
    MID_I, MID_J = 3, 3
    for cell, tables in all_results.items():
        print(f"\n{'='*70}\n  {cell}\n{'='*70}")
        for tname in TABLE_NAMES:
            print(_fmt_table(tables[tname], tname))

        rc = rc_delay(cell, LOAD_CAPS[MID_J])
        if rc:
            cr = tables["cell_rise"][MID_I][MID_J]
            cf = tables["cell_fall"][MID_I][MID_J]
            print(f"\n  RC vs SPICE  @ tin=0.1225ns, cload=0.0094pF")
            print(f"  {'':22s} {'SPICE':>10} {'RC Model':>10} {'Error':>9}")
            for label, spice, rc_val in [
                ("cell_rise", cr, rc["cell_rise_rc"]),
                ("cell_fall", cf, rc["cell_fall_rc"]),
            ]:
                if spice is not None:
                    err = abs(rc_val - spice) / spice * 100
                    print(f"  {label:22s} {spice:>10.4f} {rc_val:>10.4f} {err:>8.1f}%")


def write_markdown(all_results, path="report.md"):
    MID_I, MID_J = 3, 3

    def md_table(mat):
        header = "| tin \\ cload |" + "|".join(f" {c:.4f} " for c in LOAD_CAPS) + "|"
        sep    = "| :--- |" + "|".join([" :---: "]*NC) + "|"
        rows   = [header, sep]
        for i, tin in enumerate(INPUT_TRANSITIONS):
            cells = [f" {mat[i][j]:.4f} " if mat[i][j] is not None else " --- "
                     for j in range(NC)]
            rows.append(f"| {tin:.4f} |" + "|".join(cells) + "|")
        return "\n".join(rows)

    lines = [
        "# Standard Cell NLDM Characterization Report",
        "",
        "**Process:** SKY130 | **Corner:** TT | **Temp:** 25 °C | **VDD:** 1.8 V",
        "",
        "**Input transition vector (ns):** " + ", ".join(str(t) for t in INPUT_TRANSITIONS),
        "",
        "**Load capacitance vector (pF):** " + ", ".join(str(c) for c in LOAD_CAPS),
        "",
        "---",
    ]

    for cell, tables in all_results.items():
        lines += [f"", f"## {cell}", ""]
        for tname in TABLE_NAMES:
            lines += [f"### {tname} (ns)", "", md_table(tables[tname]), ""]

        rc = rc_delay(cell, LOAD_CAPS[MID_J])
        if rc:
            cr = tables["cell_rise"][MID_I][MID_J]
            cf = tables["cell_fall"][MID_I][MID_J]
            lines += ["### RC Model vs SPICE (tin=0.1225ns, cload=0.0094pF)", "",
                      "| Metric | SPICE (ns) | RC Model (ns) | Error |",
                      "| :--- | :---: | :---: | :---: |"]
            for label, spice, rc_val in [
                ("cell_rise", cr, rc["cell_rise_rc"]),
                ("cell_fall", cf, rc["cell_fall_rc"]),
            ]:
                if spice is not None:
                    err = abs(rc_val - spice) / spice * 100
                    lines.append(f"| {label} | {spice:.4f} | {rc_val:.4f} | {err:.1f}% |")
            lines.append("")
        lines.append("---")

    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")
    print(f"[saved] {path}")


def write_liberty(all_results, path="cells.lib"):
    tin_str = ", ".join(str(t) for t in INPUT_TRANSITIONS)
    cld_str = ", ".join(str(c) for c in LOAD_CAPS)

    def mat_block(mat, indent=10):
        sp = " " * indent
        rows = []
        for i in range(NI):
            vals = ", ".join(
                f"{mat[i][j]:.6f}" if mat[i][j] is not None else "0.000000"
                for j in range(NC)
            )
            comma = "," if i < NI - 1 else ""
            rows.append(f'{sp}"{vals}"{comma}')
        return "\n".join(rows)

    with open(path, "w") as f:
        f.write(f"""\
library(cells) {{
  technology(cmos);
  delay_model : table_lookup;
  time_unit : "1ns";
  voltage_unit : "1V";
  current_unit : "1uA";
  capacitive_load_unit(1, pf);
  nom_voltage : {VDD};
  nom_temperature : {TEMP};
  nom_process : 1.0;

  lu_table_template(nldm_7x7) {{
    variable_1 : input_net_transition;
    variable_2 : total_output_net_capacitance;
    index_1("{tin_str}");
    index_2("{cld_str}");
  }}

""")
        for cell, tables in all_results.items():
            if   cell.startswith("inv"):   inputs = ["A"]
            elif cell.startswith("nand2"): inputs = ["A", "B"]
            elif cell.startswith("nor2"):  inputs = ["A", "B"]
            else:                          inputs = ["A", "B", "C"]

            f.write(f"  cell({cell}) {{\n    area : 1.0;\n")
            for p in inputs:
                f.write(f"    pin({p}) {{ direction : input; capacitance : 0.0004; }}\n")
            f.write(f"    pin(Y) {{\n      direction : output;\n")
            f.write(f"      timing() {{\n        related_pin : \"A\";\n")
            for tname in TABLE_NAMES:
                f.write(f"        {tname}(nldm_7x7) {{\n")
                f.write(f"          values(\n{mat_block(tables[tname])});\n")
                f.write(f"        }}\n")
            f.write(f"      }}\n    }}\n  }}\n\n")
        f.write("}\n")
    print(f"[saved] {path}")


def main():
    parser = argparse.ArgumentParser(description="SKY130 standard cell NLDM characterization")
    parser.add_argument("--cells",   nargs="+", default=list(CELLS.keys()))
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--load",    metavar="JSON")
    parser.add_argument("--save",    default="nldm_results.json", metavar="JSON")
    parser.add_argument("--report",  default="report.md", metavar="MD")
    parser.add_argument("--lib",     default="cells.lib",  metavar="LIB")
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()

    if args.load:
        print(f"Loading results from {args.load} ...")
        all_results = load_results(args.load)
    else:
        WORK_DIR.mkdir(exist_ok=True)
        all_results = {}
        for cell_name in args.cells:
            if cell_name not in CELLS:
                print(f"[skip] unknown cell '{cell_name}'")
                continue
            n = NI * NC
            print(f"\n>> Characterizing {cell_name}  ({NI}x{NC}={n} sims, {args.workers} workers) ...")
            all_results[cell_name] = characterize_cell(
                cell_name, CELLS[cell_name],
                workers=args.workers, verbose=args.verbose)
            ok = sum(
                1 for t in TABLE_NAMES
                for row in all_results[cell_name][t]
                for v in row if v is not None
            )
            print(f"   Done — {ok}/{n*len(TABLE_NAMES)} values extracted.")

        save_results(all_results, args.save)

    print_report(all_results)
    write_markdown(all_results, args.report)
    write_liberty(all_results, args.lib)


if __name__ == "__main__":
    main()
