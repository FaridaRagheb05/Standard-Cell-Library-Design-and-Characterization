* Testbench: maj3x4  tin=0.2823ns  cload=0.0249pF
* IMPORTANT: scale=1 must come BEFORE .lib to override the library's scale=1e-6
.option scale=1
.lib "/Users/tonygerges/.volare/volare/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.tech/ngspice/sky130.lib.spice" tt
.temp 25
.include "/Users/tonygerges/Documents/Spring 2026/DD2/Project1/cells.sp"

VDD VDD 0 DC 1.8
V_B net_B 0 DC 1.8
V_C net_C 0 DC 0

VIN IN 0 PWL(
+ 0                   0
+ 1.000000ns  0
+ 1.282300ns    1.8
+ 3.282300ns  1.8
+ 3.564600ns    0
+ )

XDUT IN net_B net_C OUT VDD 0 maj3x4
CLOAD OUT 0 0.0249pF

.measure tran cell_fall
+ TRIG v(IN)  VAL=0.9 RISE=1
+ TARG v(OUT) VAL=0.9 FALL=1

.measure tran cell_rise
+ TRIG v(IN)  VAL=0.9 FALL=1
+ TARG v(OUT) VAL=0.9 RISE=1

.measure tran fall_transition
+ TRIG v(OUT) VAL=1.44 FALL=1
+ TARG v(OUT) VAL=0.36 FALL=1

.measure tran rise_transition
+ TRIG v(OUT) VAL=0.36 RISE=1
+ TARG v(OUT) VAL=1.44 RISE=1

.print tran v(IN) v(OUT)
.tran 1ps 5.564600ns

.end
