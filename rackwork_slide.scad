// Rackwork magic lantern slide
// Needs BOSL2 for the gears.
// Origin = aperture axis. Z: 0 = back face (lamp side), +Z towards lens.

include <BOSL2/std.scad>
include <BOSL2/gears.scad>

// part selector
part = "exploded";

explode_gap = 16;
layout_gap  = 10;
disc_angle  = 0;

$fa = $preview ? 2 : 1;
$fs = $preview ? 1 : 0.4;
$gear_steps = $preview ? 16 : 24;

// gate
gate_thickness   = 17.20;
gate_height      = 105.40;
axis_from_left   = 100.300;
axis_from_bottom = 54.500;
gate_line_x      = 167.998 - 100.300;
thickness_clear  = 0.20;

// disc
disc_diameter    = 81.00;
disc_thickness   = 1.5875;
disc_clearance   = 0.30;
disc_axial_clear = 0.15;
disc_lip         = 2.50;

// gears
gear_module       = 1.50;
carrier_teeth     = 60;
pinion_teeth      = 31;
pressure_angle    = 20;
gear_backlash     = 0.12;
gear_radial_clear = 0.40;

// carrier and retainer
lip_thickness       = 1.20;
retainer_thick      = 1.60;
snap_bump           = 0.50;
retainer_gap        = 6.00;
carrier_axial_clear = 0.40;

// plate
plate_floor_t   = 2.70;
min_wall        = 2.00;
print_tolerance = 0.30;
corner_r        = 4.00;
track_w = 2.00;
track_h = 0.40;
tail_height   = 125.0;
tail_corner_r = 6.00;

// shaft, crank, knob
shaft_diameter   = 5.00;
shaft_clearance  = 0.25;
shaft_flat_depth = 1.00;
shaft_proud      = 20.0;

crank_hub_dia    = 13.0;
crank_hub_thick  = 7.0;
crank_arm_length = 24.0;
crank_arm_width  = 10.0;
crank_arm_thick  = 4.5;
crank_handle_dia = 7.5;
crank_handle_len = 16.0;
crank_handle_cap = 1.4;

knob_dia        = 18.0;
knob_len        = 45.0;
knob_bore_depth = 19.0;
knob_flutes     = 8;
knob_flute_dia  = 6.0;
knob_flute_cut  = 1.2;
knob_dome       = 7.0;

// fasteners/screws
m3_clear_dia  = 3.40;
m3_head_dia   = 6.20;
m3_head_depth = 3.20;
insert_dia    = 4.20;
insert_depth  = 5.00;


// all derived psrameters
plate_t = gate_thickness - thickness_clear;

disc_pocket_r = disc_diameter/2 + disc_clearance;
disc_lip_r    = disc_diameter/2 - disc_lip;
aperture_d    = 2*disc_lip_r;

disc_z0     = lip_thickness;
retainer_z0 = disc_z0 + disc_thickness + disc_axial_clear;
carrier_h   = retainer_z0 + retainer_thick;
groove_z0   = retainer_z0 + 0.45;
groove_h    = retainer_thick - 0.90;
retainer_od = 2*disc_pocket_r - print_tolerance;
retainer_id = 2*disc_lip_r;

carrier_pr   = pitch_radius(mod = gear_module, teeth = carrier_teeth);
pinion_pr    = pitch_radius(mod = gear_module, teeth = pinion_teeth);
carrier_tip  = outer_radius(mod = gear_module, teeth = carrier_teeth);
pinion_tip   = outer_radius(mod = gear_module, teeth = pinion_teeth);
carrier_root = root_radius (mod = gear_module, teeth = carrier_teeth);
center_dist  = gear_dist(mod = gear_module,
                         teeth1 = carrier_teeth, teeth2 = pinion_teeth,
                         profile_shift1 = 0, profile_shift2 = 0);
gear_ratio = carrier_teeth / pinion_teeth;
pinion_x   = center_dist;

carrier_pocket_r = carrier_tip + gear_radial_clear;
pinion_pocket_r  = pinion_tip  + gear_radial_clear;
carrier_layer_h  = carrier_h + carrier_axial_clear;
back_t    = plate_floor_t + carrier_layer_h;
front_t   = plate_t - back_t;
carrier_z = plate_floor_t + carrier_axial_clear/2;

plate_x0 = -axis_from_left;
plate_z0 = -axis_from_bottom;
plate_z1 = gate_height - axis_from_bottom;
plate_x1 = pinion_x + pinion_pocket_r + min_wall;

shaft_bore_d = shaft_diameter + 2*shaft_clearance;
shaft_len    = plate_t + shaft_proud + 1.0;

pinion_phase = 180/pinion_teeth - disc_angle*gear_ratio;

// screw holes: four round the carrier, two either side of the pinion
fast_r = carrier_pocket_r + m3_clear_dia/2 + min_wall;
screw_pos = [
  [fast_r*cos(40),  fast_r*sin(40)],
  [fast_r*cos(140), fast_r*sin(140)],
  [fast_r*cos(220), fast_r*sin(220)],
  [fast_r*cos(320), fast_r*sin(320)],
  [pinion_x, -(pinion_pocket_r + m3_clear_dia/2 + min_wall)],
  [pinion_x,  (pinion_pocket_r + m3_clear_dia/2 + min_wall)]
];


// ---- some basic fit checks, not comprehensive ----
assert(plate_t <= gate_thickness,
  str("Plate is ", plate_t, " thick, gate is ", gate_thickness, "."));
assert(carrier_pocket_r + min_wall <= plate_z1 + 1e-6,
  str("Rotating assembly needs ", carrier_pocket_r + min_wall,
      " mm of radius but only ", plate_z1, " is available above the axis."));
assert(carrier_root - disc_pocket_r >= min_wall - 1e-6,
  str("Carrier rim is only ", carrier_root - disc_pocket_r,
      " mm at the tooth root."));
assert(pinion_x >= gate_line_x,
  str("Pinion shaft at ", pinion_x, " is inside the gate line at ",
      gate_line_x, "."));
assert(aperture_d < disc_diameter,
  "Aperture must be smaller than the disc so the disc has a lip to sit on.");

echo(str("plate        ", plate_x1 - plate_x0, " x ", gate_height, " x ", plate_t));
echo(str("aperture     ", aperture_d, " (gate offers 84.00)"));
echo(str("ratio        ", carrier_teeth, "/", pinion_teeth, " = ", gear_ratio));
echo(str("centre dist  ", center_dist, ", shaft at x = ", pinion_x));
echo(str("radius used  ", carrier_pocket_r + min_wall, " of ", plate_z1));
echo(str("layers       back ", back_t, " + front ", front_t, " = ", plate_t));


// ---- all parts ----

// lamp side, prints back face down
module back_plate() {
  difference() {
    union() {
      // plate: gate section plus wider tail
      linear_extrude(height = back_t) union() {
        translate([(plate_x0 + gate_line_x)/2, (plate_z0 + plate_z1)/2])
          offset(r = corner_r) offset(delta = -corner_r)
            square([gate_line_x - plate_x0, plate_z1 - plate_z0], center = true);
        translate([(gate_line_x + plate_x1)/2, (plate_z0 + plate_z1)/2])
          offset(r = tail_corner_r) offset(delta = -tail_corner_r)
            square([plate_x1 - gate_line_x, tail_height], center = true);
      }
      // rubbing track for the carrier
      translate([0, 0, plate_floor_t - 0.01]) difference() {
        cylinder(h = track_h, r = (disc_lip_r + carrier_root)/2 + track_w/2);
        translate([0, 0, -0.1])
          cylinder(h = track_h + 0.3, r = (disc_lip_r + carrier_root)/2 - track_w/2);
      }
    }
    // carrier pocket
    translate([0, 0, plate_floor_t])
      cylinder(h = carrier_layer_h + 0.1, r = carrier_pocket_r);
    // pinion pocket
    translate([pinion_x, 0, plate_floor_t])
      cylinder(h = carrier_layer_h + 0.1, r = pinion_pocket_r);
    // aperture with the chamfer
    translate([0, 0, -0.01]) cylinder(h = back_t + 0.02, d = aperture_d);
    translate([0, 0, -0.01]) cylinder(h = 0.91, d1 = aperture_d + 1.8, d2 = aperture_d);
    // shaft hole + chamfer
    translate([pinion_x, 0, -0.01]) cylinder(h = back_t + 0.02, d = shaft_bore_d);
    translate([pinion_x, 0, -0.01]) cylinder(h = 0.41, d1 = shaft_bore_d + 0.8, d2 = shaft_bore_d);
    // screw holes, chamfers, head countersinks
    for (p = screw_pos) translate([p[0], p[1], 0]) {
      translate([0, 0, -0.01]) cylinder(h = back_t + 0.02, d = m3_clear_dia);
      translate([0, 0, -0.01]) cylinder(h = 0.61, d1 = m3_clear_dia + 1.2, d2 = m3_clear_dia);
      translate([0, 0, -0.01]) cylinder(h = m3_head_depth + 0.01, d = m3_head_dia);
    }
  }
}

// lens side, inner face at z=0. Not symmetric, flip it in the slicer.
module front_body() {
  difference() {
    // plate outline again
    linear_extrude(height = front_t) union() {
      translate([(plate_x0 + gate_line_x)/2, (plate_z0 + plate_z1)/2])
        offset(r = corner_r) offset(delta = -corner_r)
          square([gate_line_x - plate_x0, plate_z1 - plate_z0], center = true);
      translate([(gate_line_x + plate_x1)/2, (plate_z0 + plate_z1)/2])
        offset(r = tail_corner_r) offset(delta = -tail_corner_r)
          square([plate_x1 - gate_line_x, tail_height], center = true);
    }
    // aperture + outer chamfer
    translate([0, 0, -0.01]) cylinder(h = front_t + 0.02, d = aperture_d);
    translate([0, 0, front_t - 0.9])
      cylinder(h = 0.91, d1 = aperture_d, d2 = aperture_d + 1.8);
    // shaft hole + outer chamfer
    translate([pinion_x, 0, -0.01]) cylinder(h = front_t + 0.02, d = shaft_bore_d);
    translate([pinion_x, 0, front_t - 0.4])
      cylinder(h = 0.41, d1 = shaft_bore_d, d2 = shaft_bore_d + 0.8);
    // insert holes
    for (p = screw_pos) translate([p[0], p[1], -0.01])
      cylinder(h = insert_depth + 0.01, d = insert_dia);
  }
}

// big gear with the disc pocket, prints lip face down
module carrier() {
  difference() {
    spur_gear(mod = gear_module, teeth = carrier_teeth,
              thickness = carrier_h, pressure_angle = pressure_angle,
              backlash = gear_backlash/2, profile_shift = 0, anchor = BOTTOM);
    // through hole
    translate([0, 0, -0.01]) cylinder(h = carrier_h + 0.02, r = disc_lip_r);
    // disc pocket
    translate([0, 0, disc_z0]) cylinder(h = carrier_h, r = disc_pocket_r);
    // retainer groove
    translate([0, 0, groove_z0]) cylinder(h = groove_h, r = disc_pocket_r + snap_bump);
    // top lead-in
    translate([0, 0, carrier_h - 0.5])
      cylinder(h = 0.51, r1 = disc_pocket_r, r2 = disc_pocket_r + 0.5);
    // bottom chamfer
    translate([0, 0, -0.01])
      cylinder(h = 0.6, r1 = disc_lip_r + 0.6, r2 = disc_lip_r);
  }
}

// the disc retainer has a small gap so we can more easily remove it
module disc_retainer() {
  difference() {
    union() {
      // flat ring
      difference() {
        cylinder(h = retainer_thick, r = retainer_od/2);
        translate([0, 0, -0.1]) cylinder(h = retainer_thick + 0.2, r = retainer_id/2);
      }
      // snap bump
      translate([0, 0, (retainer_thick - groove_h)/2 + 0.05]) difference() {
        union() {
          cylinder(h = groove_h - 0.1, r = retainer_od/2 + snap_bump - 0.1);
          translate([0, 0, -snap_bump])
            cylinder(h = snap_bump, r1 = retainer_od/2, r2 = retainer_od/2 + snap_bump - 0.1);
          translate([0, 0, groove_h - 0.1])
            cylinder(h = snap_bump, r1 = retainer_od/2 + snap_bump - 0.1, r2 = retainer_od/2);
        }
        translate([0, 0, -snap_bump - 0.1])
          cylinder(h = groove_h + 2*snap_bump + 0.3, r = retainer_id/2);
      }
    }
    // gap
    translate([0, -retainer_gap/2, -0.1])
      cube([retainer_od, retainer_gap, retainer_thick + 0.2]);
    // pick notch opposite the gap
    rotate([0, 0, 180]) translate([retainer_id/2 - 0.3, 0, retainer_thick/2])
      rotate([0, 90, 0]) cylinder(h = 4, d = 2.6, center = true);
  }
}

module pinion() {
  difference() {
    spur_gear(mod = gear_module, teeth = pinion_teeth,
              thickness = carrier_h, pressure_angle = pressure_angle,
              backlash = gear_backlash/2, profile_shift = 0, anchor = BOTTOM);
    // D bore
    translate([0, 0, -0.01]) linear_extrude(height = carrier_h + 0.02)
      offset(delta = print_tolerance/2) intersection() {
        circle(d = shaft_diameter);
        translate([-shaft_diameter, -shaft_diameter])
          square([shaft_diameter + shaft_diameter/2 - shaft_flat_depth, 2*shaft_diameter]);
      }
    // bore chamfers
    translate([0, 0, -0.01])
      cylinder(h = 0.5, d1 = shaft_diameter + 1.2, d2 = shaft_diameter);
    translate([0, 0, carrier_h - 0.49])
      cylinder(h = 0.5, d1 = shaft_diameter, d2 = shaft_diameter + 1.2);
  }
}

// D-flat shaft, probably better to get a metal one instead
module shaft() {
  difference() {
    linear_extrude(height = shaft_len) intersection() {
      circle(d = shaft_diameter);
      translate([-shaft_diameter, -shaft_diameter])
        square([shaft_diameter + shaft_diameter/2 - shaft_flat_depth, 2*shaft_diameter]);
    }
    // end chamfers
    translate([0, 0, -0.01])
      cylinder(h = 0.7, d1 = shaft_diameter + 1.2, d2 = shaft_diameter - 0.4);
    translate([0, 0, shaft_len - 0.69])
      cylinder(h = 0.7, d1 = shaft_diameter - 0.4, d2 = shaft_diameter + 1.2);
  }
}

// crank arm, swings sideways (doesn't clear the projector)
module crank() {
  difference() {
    union() {
      // arm
      hull() {
        cylinder(h = crank_arm_thick, d = crank_hub_dia);
        translate([crank_arm_length, 0, 0])
          cylinder(h = crank_arm_thick, d = crank_arm_width);
      }
      // hub
      cylinder(h = crank_hub_thick, d = crank_hub_dia);
      // handle with cap
      translate([crank_arm_length, 0, crank_arm_thick - 0.01]) {
        cylinder(h = crank_handle_len, d = crank_handle_dia);
        translate([0, 0, crank_handle_len - 0.01])
          cylinder(h = crank_handle_cap, d1 = crank_handle_dia,
                   d2 = crank_handle_dia + 2*crank_handle_cap);
        translate([0, 0, crank_handle_len + crank_handle_cap - 0.01])
          cylinder(h = 0.9, d1 = crank_handle_dia + 2*crank_handle_cap,
                   d2 = crank_handle_dia);
      }
    }
    // D bore
    translate([0, 0, -0.01]) linear_extrude(height = crank_hub_thick + 0.1 + 0.02)
      offset(delta = print_tolerance/2) intersection() {
        circle(d = shaft_diameter);
        translate([-shaft_diameter, -shaft_diameter])
          square([shaft_diameter + shaft_diameter/2 - shaft_flat_depth, 2*shaft_diameter]);
      }
    // top chamfer
    translate([0, 0, crank_hub_thick - 0.5])
      cylinder(h = 0.51, d1 = shaft_diameter, d2 = shaft_diameter + 1.2);
    // pin hole
    translate([0, 0, crank_hub_thick - 2.8])
      rotate([0, 90, 0]) cylinder(h = crank_hub_dia, d = 2.5);
  }
}

// compact knob, replaces the crank
module knob() {
  difference() {
    union() {
      cylinder(h = knob_len - knob_dome, d = knob_dia);
      // domed end
      translate([0, 0, knob_len - knob_dome])
        resize([knob_dia, knob_dia, 2*knob_dome]) sphere(d = knob_dia);
    }
    // grip flutes
    for (i = [0 : knob_flutes - 1])
      rotate([0, 0, i*360/knob_flutes])
        translate([knob_dia/2 + knob_flute_dia/2 - knob_flute_cut, 0, -0.01])
          cylinder(h = knob_len - knob_dome + 0.02, d = knob_flute_dia);
    // D bore
    translate([0, 0, -0.01]) linear_extrude(height = knob_bore_depth + 0.02)
      offset(delta = print_tolerance/2) intersection() {
        circle(d = shaft_diameter);
        translate([-shaft_diameter, -shaft_diameter])
          square([shaft_diameter + shaft_diameter/2 - shaft_flat_depth, 2*shaft_diameter]);
      }
    // bore chamfer
    translate([0, 0, -0.01])
      cylinder(h = 0.8, d1 = shaft_diameter + 1.6, d2 = shaft_diameter);
    // pin hole
    translate([0, 0, knob_bore_depth/2])
      rotate([0, 90, 0]) cylinder(h = knob_dia, d = 2.5);
  }
}

module disc_placeholder() { cylinder(h = disc_thickness, d = disc_diameter); }


// ---- views ----

// e = 0 assembled, e > 0 exploded
module place_assembly(e = 0) {
  color("#8d99ae") translate([0, 0, -e]) back_plate();
  color("#c89f5c") translate([0, 0, carrier_z]) rotate([0, 0, disc_angle]) carrier();
  color("#bfe6f2", 0.35) translate([0, 0, carrier_z + disc_z0 + e*0.6])
    rotate([0, 0, disc_angle]) disc_placeholder();
  color("#d6d6d6") translate([0, 0, carrier_z + retainer_z0 + e*1.0])
    rotate([0, 0, disc_angle]) disc_retainer();
  color("#b5553a") translate([pinion_x, 0, carrier_z])
    rotate([0, 0, pinion_phase]) pinion();
  color("#4a4e69") translate([pinion_x, 0, -0.5 + e*0.4])
    rotate([0, 0, pinion_phase]) shaft();
  color("#8d99ae") translate([0, 0, back_t + e*1.6]) front_body();
  color("#2b2d42") translate([pinion_x, 0, plate_t + 0.5 + e*2.2])
    rotate([0, 0, pinion_phase]) knob();
}

module print_layout() {
  back_plate();
  translate([0, -(gate_height + layout_gap), front_t])
    rotate([180, 0, 0]) front_body();
  translate([plate_x1 + layout_gap + carrier_tip, carrier_tip + layout_gap, 0])
    carrier();
  translate([plate_x1 + layout_gap + carrier_tip,
             -(retainer_od/2 + layout_gap + carrier_tip), 0])
    disc_retainer();
  translate([plate_x1 + layout_gap + 2*carrier_tip + layout_gap + pinion_tip,
             pinion_tip + layout_gap, 0])
    pinion();
  translate([plate_x1 + layout_gap + 2*carrier_tip + layout_gap + pinion_tip,
             -(pinion_tip + layout_gap + knob_dia), 0])
    knob();
  translate([plate_x1 + layout_gap + 2*carrier_tip + layout_gap
             + 2*pinion_tip + layout_gap, pinion_tip + layout_gap, 0])
    shaft();
}


// ---- selector ----
if      (part == "assembly")         place_assembly(0);
else if (part == "exploded")         place_assembly(explode_gap);
else if (part == "print_layout")     print_layout();
else if (part == "back_plate")       back_plate();
else if (part == "front_body")       front_body();
else if (part == "carrier")          carrier();
else if (part == "disc_retainer")    disc_retainer();
else if (part == "pinion")           pinion();
else if (part == "shaft")            shaft();
else if (part == "crank")            crank();
else if (part == "knob")             knob();
else if (part == "disc_placeholder") disc_placeholder();
else assert(false, str("Unknown part: ", part));

// Some printing and assmebly Notes:
// no need for supports
// assembly needs inserts in front body, disc + circlip in carrier, carrier in
// back plate, pinion on shaft, front body on with six M3. Snug only.
// Use an strobed LED or print with heat resistant filament (ideally pbt??????)
