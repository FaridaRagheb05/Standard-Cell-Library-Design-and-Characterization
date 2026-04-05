

.subckt invx1 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.42000u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=0.99624u l=0.15u
.ends invx1

.subckt invx2 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=1.99248u l=0.15u
.ends invx2

.subckt invx4 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=3.98496u l=0.15u
.ends invx4

.subckt invx8 A Y VDD VSS
XMN Y A VSS VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMP Y A VDD VDD sky130_fd_pr__pfet_01v8 w=7.96992u l=0.15u
.ends invx8

.subckt nand2x1 A B Y VDD VSS
XMN1 Y    A mid1 VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMN2 mid1 B VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMP1 Y A VDD VDD sky130_fd_pr__pfet_01v8 w=0.99624u l=0.15u
XMP2 Y B VDD VDD sky130_fd_pr__pfet_01v8 w=0.99624u l=0.15u
.ends nand2x1

.subckt nand2x2 A B Y VDD VSS
XMN1 Y    A mid1 VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMN2 mid1 B VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMP1 Y A VDD VDD sky130_fd_pr__pfet_01v8 w=1.99248u l=0.15u
XMP2 Y B VDD VDD sky130_fd_pr__pfet_01v8 w=1.99248u l=0.15u
.ends nand2x2

.subckt nand2x4 A B Y VDD VSS
XMN1 Y    A mid1 VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMN2 mid1 B VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMP1 Y A VDD VDD sky130_fd_pr__pfet_01v8 w=3.98496u l=0.15u
XMP2 Y B VDD VDD sky130_fd_pr__pfet_01v8 w=3.98496u l=0.15u
.ends nand2x4

.subckt nor2x1 A B Y VDD VSS
XMN1 Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.42000u l=0.15u
XMN2 Y B VSS VSS sky130_fd_pr__nfet_01v8 w=0.42000u l=0.15u
XMP1 mid1 A VDD  VDD sky130_fd_pr__pfet_01v8 w=1.99248u l=0.15u
XMP2 Y    B mid1 VDD sky130_fd_pr__pfet_01v8 w=1.99248u l=0.15u
.ends nor2x1

.subckt nor2x2 A B Y VDD VSS
XMN1 Y A VSS VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMN2 Y B VSS VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMP1 mid1 A VDD  VDD sky130_fd_pr__pfet_01v8 w=3.98496u l=0.15u
XMP2 Y    B mid1 VDD sky130_fd_pr__pfet_01v8 w=3.98496u l=0.15u
.ends nor2x2

.subckt nor2x4 A B Y VDD VSS
XMN1 Y A VSS VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMN2 Y B VSS VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMP1 mid1 A VDD  VDD sky130_fd_pr__pfet_01v8 w=7.96992u l=0.15u
XMP2 Y    B mid1 VDD sky130_fd_pr__pfet_01v8 w=7.96992u l=0.15u
.ends nor2x4

.subckt maj3x1 A B C Y VDD VSS
XMN_AB1 Y    A   mAB  VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMN_AB2 mAB  B   VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMN_BC1 Y    B   mBC  VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMN_BC2 mBC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMN_AC1 Y    A   mAC  VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMN_AC2 mAC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=0.84000u l=0.15u
XMP_A1  p1   A   VDD  VDD sky130_fd_pr__pfet_01v8 w=2.49060u l=0.15u
XMP_B1  p1   B   VDD  VDD sky130_fd_pr__pfet_01v8 w=2.49060u l=0.15u
XMP_B2  p2   B   p1   VDD sky130_fd_pr__pfet_01v8 w=2.49060u l=0.15u
XMP_C1  p2   C   p1   VDD sky130_fd_pr__pfet_01v8 w=2.49060u l=0.15u
XMP_A2  Y    A   p2   VDD sky130_fd_pr__pfet_01v8 w=2.49060u l=0.15u
XMP_C2  Y    C   p2   VDD sky130_fd_pr__pfet_01v8 w=2.49060u l=0.15u
.ends maj3x1

.subckt maj3x2 A B C Y VDD VSS
XMN_AB1 Y    A   mAB  VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMN_AB2 mAB  B   VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMN_BC1 Y    B   mBC  VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMN_BC2 mBC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMN_AC1 Y    A   mAC  VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMN_AC2 mAC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=1.68000u l=0.15u
XMP_A1  p1   A   VDD  VDD sky130_fd_pr__pfet_01v8 w=4.98120u l=0.15u
XMP_B1  p1   B   VDD  VDD sky130_fd_pr__pfet_01v8 w=4.98120u l=0.15u
XMP_B2  p2   B   p1   VDD sky130_fd_pr__pfet_01v8 w=4.98120u l=0.15u
XMP_C1  p2   C   p1   VDD sky130_fd_pr__pfet_01v8 w=4.98120u l=0.15u
XMP_A2  Y    A   p2   VDD sky130_fd_pr__pfet_01v8 w=4.98120u l=0.15u
XMP_C2  Y    C   p2   VDD sky130_fd_pr__pfet_01v8 w=4.98120u l=0.15u
.ends maj3x2

.subckt maj3x4 A B C Y VDD VSS
XMN_AB1 Y    A   mAB  VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMN_AB2 mAB  B   VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMN_BC1 Y    B   mBC  VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMN_BC2 mBC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMN_AC1 Y    A   mAC  VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMN_AC2 mAC  C   VSS  VSS sky130_fd_pr__nfet_01v8 w=3.36000u l=0.15u
XMP_A1  p1   A   VDD  VDD sky130_fd_pr__pfet_01v8 w=9.96240u l=0.15u
XMP_B1  p1   B   VDD  VDD sky130_fd_pr__pfet_01v8 w=9.96240u l=0.15u
XMP_B2  p2   B   p1   VDD sky130_fd_pr__pfet_01v8 w=9.96240u l=0.15u
XMP_C1  p2   C   p1   VDD sky130_fd_pr__pfet_01v8 w=9.96240u l=0.15u
XMP_A2  Y    A   p2   VDD sky130_fd_pr__pfet_01v8 w=9.96240u l=0.15u
XMP_C2  Y    C   p2   VDD sky130_fd_pr__pfet_01v8 w=9.96240u l=0.15u
.ends maj3x4
