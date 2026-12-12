# LTspice Simulation Notes

## Version 1: Basic circuit

Schem_v1 is the basic proof-of-concept circuit. The H21A1 is modeled as two
separate parts: an IR LED (D3) through a 220 Ω resistor, and a 2N3904 standing
in for the phototransistor. The "light" is a pulsed current source (I1) driving the transistor's base: `PULSE(0 20u 10m 2m
2m 8m 83m)`, which simulates the slot passing about 12 times per second with 2
ms edges. The sensor node feeds a 74HC14, which drives a logic-level MOSFET
switching two red LEDs through 100 Ω resistors.

### Choosing the inverter

![Inverter comparison, hysteresis](docs/inverter_comparison.png)

This comparison was done with a Python model written by Claude rather than in LTspice,
using approximate thresholds (2.5 V for the 74HC04, and about 2.9 V and 1.8 V
for the 74HC14). Over three slot passes with slow 20 ms edges and a little
noise, the 74HC04 model switched 212 times, meaning the LED would flicker at
every edge, while the 74HC14 model switched only 6 times, exactly once per
edge. From this result, the 74HC14 is the better pick.
![Version 1 schematic](docs/v1_schem.png)

![Version 1 traces: sensor node, inverter output, phototransistor base](docs/v1_graph.png)

When light reaches the receiver, the sensor node (green) drops from about 5 V
to about 0.05 V and the inverter output (blue) rises to 5 V, turning the MOSFET
and LEDs on. The base voltage (red) decays slowly between pulses because the
base floats when I1 is zero. A real phototransistor does not behave this way,
and it does not affect switching.

## Version 2: Op-amp constant-current sink

![Version 2 schematic](docs/v2_schem.png)

Version 2 replaces the red LEDs and their resistors with a model of the Cree
XP-L star (`.model XPL D(Is=9e-16 N=3 Rs=0.25)`, about 2.95 V at 1.05 A), with
no series resistor. The 74HC14 output now feeds a 13 kΩ / 1 kΩ divider that
sets a reference of about 0.36 V. The op-amp adjusts the MOSFET gate until the voltage across the 0.33 Ω sense
resistor matches that reference, which holds the LED at about 1.08 A. R9 (1
kΩ) and C2 (10 nF) keep the feedback loop stable.

R4 (1 MΩ, from VDD to the inverting input) adds about 5 mV of bias. Without
it, the op-amp stopped the gate at about 1.75 V between flashes, just under the
MOSFET's threshold, and a real op-amp's input offset would probably leave the LED
glowing faintly. With it, the gate drops to near 0 V and the MOSFET turns fully
off.

![Version 2 traces](docs/v2_graphs.png)

![Version 2 LED current](docs/v2_working.png)

The LED current is a flat pulse of about 1.07 A during each flash and zero between flashes, with clean edges and no ringing. A Working result!

![Version 2 turn-off edge](docs/v2_switching_time.png)

At turn-off, the current falls most of the way almost instantly, then tails off to zero in about 0.1 ms, roughly 1% of a 10 ms flash.

### MOSFET power

Measured with `.meas` over 0 to 250 ms (three flashes):

| Measurement | Value |
|---|---|
| Peak | 1.80 W |
| Average | 0.254 W |

The peak matches the estimate of about 1.7 V across the MOSFET at about 1.07 A. The average matches the duty cycle of about 14% (a roughly 12 ms flash every 83 ms). If the disc stopped with the slot open, the MOSFET would dissipate the full 1.8 W continuously, so it needs a small heatsink.
