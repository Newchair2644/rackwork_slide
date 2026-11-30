// Heatsink holder for the bulb base (side-facing LED)
// 40x40x20 heatsink slides in the front, fins first, fin tips sit on a ledge
// the heatsink was purchased here: https://www.amazon.com/dp/B0G91BSZ7J?ref=ppx_yo2ov_dt_b_fed_asin_title&th=1
// at the back. Star PCB on the front face, light goes out the front.

include <BOSL2/std.scad>

// heatsink
hs_w          = 40;
hs_h          = 20;      // becomes the depth, along Y
hs_plate_t    = 4;       // vent stays behind the plate
fit_clear     = 0.4;
pcb_slack     = 3;       // room for the star

// holder
wall          = 2.4;
floor_t       = 5;       // room for the countersinks
back_t        = 4;
ledge_w       = 3;       // frame the fin tips rest on
wire_slot_w   = 4;
wire_slot_d   = 1.5;

// vents
top_vent      = true;
vent_margin   = 5;

// mount to the edison base (must match edison_base.scad)
bore_d        = 14;
spigot_clear  = 0.3;
spigot_h      = 6;
spigot_id     = 8;
screw_r       = 11;      // = pilot_r (same thing)
screw_d       = 3.0;     // some #4 clearance
head_d        = 6.5;
head_h        = 2.5;

$fn = 64;


// derived params
pocket_w = hs_w + fit_clear;
open_w   = pocket_w - 2*ledge_w;
outer_w  = pocket_w + 2*wall;            // X
outer_h  = floor_t + pocket_w + wall;    // Z
depth    = pcb_slack + hs_h + back_t;    // Y
zc       = floor_t + pocket_w/2;
y_front  = -depth/2;
y_ledge  =  depth/2 - back_t;


// ---- all parts ----

// holder, sits on top of the edison base
module heatsink_holder() {
  difference() {
    union() {
      // body
      cuboid([outer_w, depth, outer_h], rounding = 2,
             edges = "Y", except = BOT, anchor = BOT);
      // spigot into the base bore
      down(spigot_h)
        cyl(d = bore_d - spigot_clear, h = spigot_h + 0.01, anchor = BOT);
    }
    // heatsink pocket, open at the front
    translate([0, y_front - 0.01, floor_t])
      cuboid([pocket_w, y_ledge - y_front + 0.01, pocket_w],
             anchor = BOT + FRONT);
    // back opening, leaves the ledge frame
    translate([0, 0, zc])
      cuboid([open_w, depth + 1, open_w]);
    // wire hole through spigot and floor
    down(spigot_h + 0.01)
      cyl(d = spigot_id, h = spigot_h + floor_t + 0.02, anchor = BOT);
    // wire groove in the pocket floor, hole to the front
    translate([0, y_front - 0.01, floor_t - wire_slot_d])
      cuboid([wire_slot_w, depth/2 + 0.01, wire_slot_d + 0.01],
             anchor = BOT + FRONT);
    // screw holes + counterbores, heads sit below the pocket floor
    for (a = [0, 180])
      zrot(a) right(screw_r) {
        down(0.01) cyl(d = screw_d, h = floor_t + 0.02, anchor = BOT);
        up(floor_t - head_h) cyl(d = head_d, h = head_h + 0.01, anchor = BOT);
      }
    // top vent, over the fins only
    if (top_vent) {
      fin_start = y_front + pcb_slack + hs_plate_t;
      translate([0, fin_start, floor_t + pocket_w - 0.01])
        cuboid([pocket_w - 2*vent_margin, y_ledge - fin_start, wall + 0.02],
               anchor = BOT + FRONT);
    }
  }
}


// ---- selector ----
heatsink_holder();
