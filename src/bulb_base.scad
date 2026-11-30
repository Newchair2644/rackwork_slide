// Bulb screw base (male, bulb side), E26 or E27
// Needs BOSL2 for the thread.
// Z: 0 = center contact tip, +Z up towards the collar.

include <BOSL2/std.scad>
include <BOSL2/threading.scad>

// base
base          = "E26";   // ["E26", "E27"]
clearance     = 0.2;     // off the thread diameter for printing
pitch         = 3.629;   // 7 TPI, same for E26 and E27
thread_depth  = 1.0;
thread_len    = 18;

// tip and insulator
neck_d        = 18;
neck_h        = 3;
tip_d         = 10;
tip_h         = 2;
tip_pad_d     = 7;       // brass disc / solder pad
tip_pad_h     = 1;

// collar
collar_d      = 30;
collar_h      = 10;

// core and wire holes
bore_d        = 14;
tip_wire_d    = 2.5;
shell_wire_d  = 1.6;

// fasteners/screws (#4 wood screws for the holder)
pilot_r       = 11;
pilot_d       = 2.2;
pilot_depth   = 10;

$fn = 96;


// derived stuff
bulb_major   = (base == "E26") ? 26.05 : 26.45;
thread_major = bulb_major - clearance;
thread_minor = thread_major - 2*thread_depth;

z_neck   = tip_h;
z_thread = tip_h + neck_h;
z_collar = z_thread + thread_len;
total_h  = z_collar + collar_h;

// rounded knuckle thread profile
depth_frac = thread_depth / pitch;
N = 20;
knuckle = [for (i = [0:N]) let(x = -0.5 + i/N)
           [x, -depth_frac * (1 - cos(360*x)) / 2]];


// ---- all parts ----

// screw base, tip at the bottom
module bulb_base() {
  difference() {
    union() {
      // center contact tip
      cyl(d = tip_d, h = tip_h + 0.01, anchor = BOT);
      // insulator neck, tapers up to the thread root
      up(z_neck)
        cyl(d1 = neck_d, d2 = thread_minor, h = neck_h + 0.01, anchor = BOT);
      // threaded shell
      up(z_thread)
        generic_threaded_rod(d = thread_major, l = thread_len,
                             pitch = pitch, profile = knuckle,
                             bevel1 = true, bevel2 = false,
                             anchor = BOT);
      // top collar
      up(z_collar - 0.01)
        cyl(d = collar_d, h = collar_h + 0.01, anchor = BOT);
    }
    // hollow core, stops above the tip so the tip stays solid
    up(z_neck + 1)
      cyl(d = bore_d, h = total_h, anchor = BOT);
    // contact pad recess + wire hole
    down(0.01) cyl(d = tip_pad_d, h = tip_pad_h + 0.01, anchor = BOT);
    down(0.01) cyl(d = tip_wire_d, h = z_neck + 1.1, anchor = BOT);
    // shell wire hole at the thread root under the collar,
    // bare wire winds into the groove
    up(z_collar - pitch/2)
      xrot(90) cyl(d = shell_wire_d, h = thread_major, anchor = BOT);
    // pilot holes for the holder screws, on X so they miss the shell wire hole
    for (a = [0, 180])
      zrot(a) right(pilot_r)
        up(total_h - pilot_depth)
          cyl(d = pilot_d, h = pilot_depth + 0.01, anchor = BOT);
  }
}


// ---- selector ----
bulb_base();
