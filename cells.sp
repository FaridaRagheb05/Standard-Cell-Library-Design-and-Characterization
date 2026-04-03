* Standard Cell Library - SKY130 Process
* Typical-Typical (TT) Corner, 25C, VDD=1.8V
* ============================================================
* Cells included:
*   INV: invx1, invx2, invx4, invx8
*   NAND2: nand2x1, nand2x2, nand2x4
*   NOR2: nor2x1, nor2x2, nor2x4
*   MAJ3: maj3x1, maj3x2, maj3x4
* ============================================================
* Sizing Reference (from SKY130 Tutorial 2):
*   R_NMOS = 7190 ohm (W=0.42um)
*   R_PMOS = 17061 ohm (W=0.42um)
*   Kp = 2.39
*   C_gate_NMOS = 0.352 fF (W=0.42um)
* ============================================================

.lib "$SKY130_ROOT/libs.tech/ngspice/sky130.lib.spice" tt
.temp 25

* ============================================================
* INVERTERS
* Sizing: NMOS W=0.42*x, PMOS W=1.00*x (x = drive strength)
* PDN: 1 NMOS, R_eq = R_NMOS_base
* PUN: 1 PMOS, R_eq = R_PMOS_base (sized by Kp)
* ============================================================

* ------------------------------------------------------------
* INVx1
* NMOS: W=0.42um
* PMOS: W=1.00um
* ------------------------------------------------------------
.subckt invx1 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.42u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=1.00u l=0.15u
.ends invx1

* ------------------------------------------------------------
* INVx2
* NMOS: W=0.84um
* PMOS: W=2.00um
* ------------------------------------------------------------
.subckt invx2 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=2.00u l=0.15u
.ends invx2

* ------------------------------------------------------------
* INVx4
* NMOS: W=1.68um
* PMOS: W=4.00um
* ------------------------------------------------------------
.subckt invx4 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=4.00u l=0.15u
.ends invx4

* ------------------------------------------------------------
* INVx8
* NMOS: W=3.36um
* PMOS: W=8.00um
* ------------------------------------------------------------
.subckt invx8 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=8.00u l=0.15u
.ends invx8

* ============================================================
* NAND2
* PDN: 2 NMOS in series -> each W=2*0.42*x to keep R_eq=R_base
* PUN: 2 PMOS in parallel -> worst case 1 on -> each W=1.00*x
* Worst case PDN: both inputs high (A=B=1)
* Worst case PUN: only one input low (one PMOS on)
* ============================================================

* ------------------------------------------------------------
* NAND2x1
* NMOS: W=0.84um
* PMOS: W=1.00um
* ------------------------------------------------------------
.subckt nand2x1 A B Y VDD VSS
* PDN: A-series-B (A on top connected to Y, B on bottom)
XMN1 Y   A mid1 VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMN2 mid1 B VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
* PUN: A and B in parallel
XMP1 Y A VDD VDD sky130_fd_pr__pfet_01v8 w=1.00u l=0.15u
XMP2 Y B VDD VDD sky130_fd_pr__pfet_01v8 w=1.00u l=0.15u
.ends nand2x1

* ------------------------------------------------------------
* NAND2x2
* NMOS: W=1.68um
* PMOS: W=2.00um
* ------------------------------------------------------------
.subckt nand2x2 A B Y VDD VSS
XMN1 Y    A mid1 VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMN2 mid1 B VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMP1 Y A VDD VDD sky130_fd_pr__pfet_01v8 w=2.00u l=0.15u
XMP2 Y B VDD VDD sky130_fd_pr__pfet_01v8 w=2.00u l=0.15u
.ends nand2x2

* ------------------------------------------------------------
* NAND2x4
* NMOS: W=3.36um
* PMOS: W=4.00um
* ------------------------------------------------------------
.subckt nand2x4 A B Y VDD VSS
XMN1 Y    A mid1 VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMN2 mid1 B VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMP1 Y A VDD VDD sky130_fd_pr__pfet_01v8 w=4.00u l=0.15u
XMP2 Y B VDD VDD sky130_fd_pr__pfet_01v8 w=4.00u l=0.15u
.ends nand2x4

* ============================================================
* NOR2
* PDN: 2 NMOS in parallel -> each W=0.42*x (no series penalty)
* PUN: 2 PMOS in series -> each W=2*1.00*x to keep R_eq=R_base
* Worst case PDN: only one input high (one NMOS on)
* Worst case PUN: both inputs low (A=B=0), both on but in series
* ============================================================

* ------------------------------------------------------------
* NOR2x1
* NMOS: W=0.42um
* PMOS: W=2.00um
* ------------------------------------------------------------
.subckt nor2x1 A B Y VDD VSS
* PDN: A and B in parallel
XMN1 Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.42u l=0.15u
XMN2 Y B VSS VSS sky130_fd_pr__nfet_01v8 w=0.42u l=0.15u
* PUN: A-series-B (A on top connected to VDD, B on bottom)
XMP1 mid1 A VDD  VDD sky130_fd_pr__pfet_01v8 w=2.00u l=0.15u
XMP2 Y    B mid1 VDD sky130_fd_pr__pfet_01v8 w=2.00u l=0.15u
.ends nor2x1

* ------------------------------------------------------------
* NOR2x2
* NMOS: W=0.84um
* PMOS: W=4.00um
* ------------------------------------------------------------
.subckt nor2x2 A B Y VDD VSS
XMN1 Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMN2 Y B VSS VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMP1 mid1 A VDD  VDD sky130_fd_pr__pfet_01v8 w=4.00u l=0.15u
XMP2 Y    B mid1 VDD sky130_fd_pr__pfet_01v8 w=4.00u l=0.15u
.ends nor2x2

* ------------------------------------------------------------
* NOR2x4
* NMOS: W=1.68um
* PMOS: W=8.00um
* ------------------------------------------------------------
.subckt nor2x4 A B Y VDD VSS
XMN1 Y A VSS VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMN2 Y B VSS VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMP1 mid1 A VDD  VDD sky130_fd_pr__pfet_01v8 w=8.00u l=0.15u
XMP2 Y    B mid1 VDD sky130_fd_pr__pfet_01v8 w=8.00u l=0.15u
.ends nor2x4

* ============================================================
* MAJ3
*
* PDN: 3 parallel branches, each = 2 NMOS in series
*   Branch AB: A-series-B
*   Branch BC: B-series-C
*   Branch AC: A-series-C
*   Worst case: 1 branch on -> R_eq = 2*R_NMOS -> W=2*0.42*x
*
* PUN: 3 series groups, each = 2 PMOS in parallel
*   Group 1: (A || B)  - connected between VDD and p1
*   Group 2: (B || C)  - connected between p1 and p2
*   Group 3: (A || C)  - connected between p2 and Y
*   Worst case:
*     Group1: only B(PMOS) on -> R_p
*     Group2: both B,C on -> R_p/2
*     Group3: only C(PMOS) on -> R_p
*     R_total = R_p + R_p/2 + R_p = 5*R_p/2
*   To match R_base: R_p = (2/5)*R_base -> W = (5/2)*1.00*x = 2.50*x
* =============================================================

* ------------------------------------------------------------
* MAJ3x1
* NMOS: W=0.84um
* PMOS: W=2.50um
* ------------------------------------------------------------
.subckt maj3x1 A B C Y VDD VSS
* PDN: 3 parallel branches of 2-series NMOS
XMN_AB1 Y    A   mAB  VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMN_AB2 mAB  B   VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMN_BC1 Y    B   mBC  VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMN_BC2 mBC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMN_AC1 Y    A   mAC  VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
XMN_AC2 mAC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84u l=0.15u
* PUN: 3 series groups of 2-parallel PMOS
* Group 1 (A||B): VDD -> p1
XMP_A1  p1   A   VDD  VDD sky130_fd_pr__pfet_01v8 w=2.50u l=0.15u
XMP_B1  p1   B   VDD  VDD sky130_fd_pr__pfet_01v8 w=2.50u l=0.15u
* Group 2 (B||C): p1 -> p2
XMP_B2  p2   B   p1   VDD sky130_fd_pr__pfet_01v8 w=2.50u l=0.15u
XMP_C1  p2   C   p1   VDD sky130_fd_pr__pfet_01v8 w=2.50u l=0.15u
* Group 3 (A||C): p2 -> Y
XMP_A2  Y    A   p2   VDD sky130_fd_pr__pfet_01v8 w=2.50u l=0.15u
XMP_C2  Y    C   p2   VDD sky130_fd_pr__pfet_01v8 w=2.50u l=0.15u
.ends maj3x1

* ------------------------------------------------------------
* MAJ3x2
* NMOS: W=1.68um
* PMOS: W=5.00um
* ------------------------------------------------------------
.subckt maj3x2 A B C Y VDD VSS
* PDN
XMN_AB1 Y    A   mAB  VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMN_AB2 mAB  B   VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMN_BC1 Y    B   mBC  VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMN_BC2 mBC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMN_AC1 Y    A   mAC  VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
XMN_AC2 mAC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68u l=0.15u
* PUN
XMP_A1  p1   A   VDD  VDD sky130_fd_pr__pfet_01v8 w=5.00u l=0.15u
XMP_B1  p1   B   VDD  VDD sky130_fd_pr__pfet_01v8 w=5.00u l=0.15u
XMP_B2  p2   B   p1   VDD sky130_fd_pr__pfet_01v8 w=5.00u l=0.15u
XMP_C1  p2   C   p1   VDD sky130_fd_pr__pfet_01v8 w=5.00u l=0.15u
XMP_A2  Y    A   p2   VDD sky130_fd_pr__pfet_01v8 w=5.00u l=0.15u
XMP_C2  Y    C   p2   VDD sky130_fd_pr__pfet_01v8 w=5.00u l=0.15u
.ends maj3x2

* ------------------------------------------------------------
* MAJ3x4
* NMOS: W=3.36um
* PMOS: W=10.00um
* ------------------------------------------------------------
.subckt maj3x4 A B C Y VDD VSS
* PDN
XMN_AB1 Y    A   mAB  VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMN_AB2 mAB  B   VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMN_BC1 Y    B   mBC  VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMN_BC2 mBC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMN_AC1 Y    A   mAC  VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
XMN_AC2 mAC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36u l=0.15u
* PUN
XMP_A1  p1   A   VDD  VDD sky130_fd_pr__pfet_01v8 w=10.00u l=0.15u
XMP_B1  p1   B   VDD  VDD sky130_fd_pr__pfet_01v8 w=10.00u l=0.15u
XMP_B2  p2   B   p1   VDD sky130_fd_pr__pfet_01v8 w=10.00u l=0.15u
XMP_C1  p2   C   p1   VDD sky130_fd_pr__pfet_01v8 w=10.00u l=0.15u
XMP_A2  Y    A   p2   VDD sky130_fd_pr__pfet_01v8 w=10.00u l=0.15u
XMP_C2  Y    C   p2   VDD sky130_fd_pr__pfet_01v8 w=10.00u l=0.15u
.ends maj3x4

* ============================================================
* END OF LIBRARY
* 
