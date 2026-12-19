// PadLED enclosure: a rear shell that screws onto the threaded inserts of the
// panel's own plastic frame and hangs on the outside of a padel court's
// welded-mesh fence, LEDs facing the court through the mesh.
//
// Coordinates (assembly): x = width (centred), y = height (centred, up),
// z = depth: z = 0 is the LED face, +z points away from the fence.
//
// Render one part:  openscad -D 'part="rear_left"' -o rear_left.stl padled_enclosure.scad
// Parts: assembly, exploded, section, rear_left, rear_right, hook, foot, cradle
// (export.sh builds the printable ones)

part = "assembly";

/* ---------- LED panel (64x32, P5) ---------- */
panel_w = 320;      // LED face width
panel_h = 160;      // LED face height
panel_t = 15;       // LED face to the back of the plastic frame
back_clear = 10;    // parts behind the frame (Interstate 75W, power plug)
// M3 threaded inserts in the frame, measured from a 1:1 scan, relative to the centre
inserts = [for (x = [-151.9, 0, 151.9], y = [-72, 72]) [x, y]];

/* ---------- shell ---------- */
tol      = 0.5;     // clearance per side around the panel
wall     = 3;
back_t   = 3;
corner_r = 4;
rear_split = -40;   // the shell is printed in two parts, joined at this x

/* ---------- posts onto the inserts (M3x8 from the back) ---------- */
post_d     = 10;
post_floor = 4;     // thickness under the screw head; M3 length = post_floor + thread depth
post_hole  = 3.8;   // generous, absorbs measuring tolerance
post_cbore = 6.5;   // head counterbore, reached through the rear wall

/* ---------- fence mesh (welded mesh 50x50, display hangs on the outside) ---------- */
mesh_pitch = 50;
mesh_wire  = 5;
mesh_thick = 2 * mesh_wire;   // horizontal + vertical wire layers

/* ---------- hooks (top) and feet (bottom) ---------- */
hook_x       = 125;   // at +-hook_x: 2*hook_x must be a multiple of mesh_pitch
hook_w       = 30;
hook_t       = 8;     // plate on top of / under the shell
standoff     = 10;    // gap between the LED face and the mesh
hook_tip_t   = 6;
hook_tip_len = 20;    // reaches down on the court side of the wire
hook_throat_clear = 3;
pad_h        = wall + tol;   // stand-off pads cover only the shell rim, not the LEDs
mount_slot   = 5;     // slots allow +-mount_slot sideways adjustment
pad_t        = 3;     // wall reinforcement under each mount
m4_clear_d   = 4.5;
m4_nut_af    = 7.4;
m4_nut_depth = 5.2;

/* ---------- power bank cradle ---------- */
pb_len  = 150;
pb_wid  = 72;
pb_t    = 16;
pb_cx   = -20;        // cradle centre; it also splices the shell joint
pb_cy   = 0;
cradle_t     = 5;
cradle_rail  = 14;
cradle_wall  = 4;
cradle_len   = 160;
cradle_screws = [[-92, -25], [-92, 25], [-55, -25], [-55, 25], [-25, -25], [-25, 25], [52, -25], [52, 25]]; // absolute x, y relative to pb_cy

/* ---------- openings ---------- */
cable_d = 12;         // grommet hole in the bottom (charging cable / USB-C extension)
cable_x = 0;

$fn = 48;
eps = 0.01;

/* ---------- derived ---------- */
in_w = panel_w + 2 * tol;
in_h = panel_h + 2 * tol;
W = in_w + 2 * wall;
H = in_h + 2 * wall;
cavity = back_clear + 2 + pb_t + cradle_t;     // free depth behind the frame
D = panel_t + cavity + back_t;                 // LED face to back face
Zi = D - back_t;                               // inner face of the rear wall
mount_z = [Zi - 20, Zi - 6];                   // M4 screws of hooks/feet
throat = mesh_thick + hook_throat_clear;
z_tip0 = -standoff - throat - hook_tip_t;

echo(str("Outer size: ", W, " x ", H, " x ", D, " mm"));
echo(str("Post screws: M3 x ", post_floor + 4, " (4 mm into the inserts)"));

/* ---------- helpers ---------- */
module rrect(w, h, r) { offset(r = r) square([w - 2 * r, h - 2 * r], center = true); }

/* ---------- shell ---------- */
module mount_slots(x, top) {
  s = top ? 1 : -1;
  for (z = mount_z)
    hull() for (dx = [-mount_slot, mount_slot])
      translate([x + dx, s * (H / 2 - wall - pad_t - 1), z]) rotate([s * -90, 0, 0])
        cylinder(d = m4_clear_d, h = wall + pad_t + 2);
}

module shell() {
  difference() {
    union() {
      difference() {
        linear_extrude(D) rrect(W, H, corner_r);
        translate([0, 0, -eps]) linear_extrude(Zi + eps) square([in_w, in_h], center = true);
      }
      // posts from the rear wall onto the inserts
      for (p = inserts) translate([p[0], p[1], panel_t]) cylinder(d = post_d, h = cavity + eps);
      // reinforcement under hooks and feet
      for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * hook_x - (hook_w + 6) / 2, sy > 0 ? H / 2 - wall - pad_t : -H / 2 + wall - eps, mount_z[0] - 8])
          cube([hook_w + 6, pad_t + eps, Zi - mount_z[0] + 8 + eps]);
    }
    for (p = inserts) translate([p[0], p[1], 0]) {
      cylinder(d = post_hole, h = D + 1);
      translate([0, 0, panel_t + post_floor]) cylinder(d = post_cbore, h = D);
    }
    for (sx = [-1, 1]) { mount_slots(sx * hook_x, true); mount_slots(sx * hook_x, false); }
    // cradle screws (M3x8, heads outside)
    for (p = cradle_screws) translate([p[0], pb_cy + p[1], Zi - 1]) cylinder(d = 3.4, h = back_t + 2);
    // vents: rear wall above the cradle, bottom
    for (x = [-80 : 16 : 80]) hull() for (y = [48, 60]) translate([x, y, Zi - 1]) cylinder(d = 4, h = back_t + 2);
    for (x = [-60, 60]) hull() for (dx = [-10, 10])
      translate([x + dx, -H / 2 - 1, panel_t + cavity / 2]) rotate([-90, 0, 0]) cylinder(d = 5, h = wall + 2);
    translate([cable_x, -H / 2 - 1, panel_t + cavity / 2]) rotate([-90, 0, 0]) cylinder(d = cable_d, h = wall + 2);
  }
}

/* ---------- hook and foot: 2D profiles in (z, y), extruded along x ---------- */
module hook_profile() {
  t = H / 2;
  union() {
    // tip, arm through the mesh and the stand-off pad, rounded
    offset(r = 1.5) offset(delta = -1.5) offset(r = -3) offset(delta = 3) difference() {
      union() {
        translate([z_tip0, t]) square([-z_tip0, hook_t]);
        translate([z_tip0, t - hook_tip_len]) square([hook_tip_t, hook_tip_len + hook_t]);
        translate([-standoff, t - pad_h]) square([standoff, pad_h + eps]);
      }
      translate([z_tip0 + hook_tip_t, t - hook_tip_len]) polygon([[1, -1], [-3, -1], [1, 6]]);   // lead-in
    }
    // plate on the shell (sharp inside corner at the shell edge)
    translate([-standoff, t]) square([D + standoff, hook_t]);
  }
}

module foot_profile() {
  t = H / 2;
  difference() {
    union() {
      offset(r = 1.5) offset(delta = -1.5) translate([-standoff, -t - hook_t]) square([standoff, hook_t + pad_h]);
      translate([-eps, -t - hook_t]) square([D + eps, hook_t]);
    }
    // cable-tie channel (ties up to 5 mm) to lash the bottom to a mesh wire
    translate([-standoff + 2, -t - hook_t + 2]) square([standoff - 4, 4]);
  }
}

// mount holes along y with nut traps on the outer face; top = hook, else foot
module mount_holes_3d(top) {
  s = top ? 1 : -1;
  for (z = mount_z) translate([z, s * (H / 2 + hook_t), hook_w / 2]) {
    rotate([s * 90, 0, 0]) translate([0, 0, -1]) cylinder(d = m4_clear_d, h = hook_t + 2);
    rotate([s * 90, 0, 0]) translate([0, 0, -1]) rotate([0, 0, 30]) cylinder(d = m4_nut_af / cos(30), h = m4_nut_depth + 1, $fn = 6);
  }
}

module hook_local() { difference() { linear_extrude(hook_w) hook_profile(); mount_holes_3d(true); } }
module foot_local() { difference() { linear_extrude(hook_w) foot_profile(); mount_holes_3d(false); } }

// profile frame (X = z, Y = y, Z = width) to the assembly, centred on x
module at_x(x) { translate([x, 0, 0]) rotate([0, -90, 0]) translate([0, 0, -hook_w / 2]) children(); }

/* ---------- power bank cradle (local: plate on z = 0, rails up) ---------- */
module cradle() {
  iw = pb_wid + 1;
  ow = iw + 2 * cradle_wall;
  difference() {
    union() {
      translate([-cradle_len / 2, -ow / 2, 0]) cube([cradle_len, ow, cradle_t]);
      for (s = [-1, 1])
        translate([-cradle_len / 2, s > 0 ? iw / 2 : -ow / 2, 0]) cube([cradle_len, cradle_wall, cradle_t + cradle_rail]);
    }
    for (p = cradle_screws) translate([p[0] - pb_cx, p[1], -1]) {
      cylinder(d = 3.4, h = cradle_t + 2);
      translate([0, 0, cradle_t + 1 - 2.6 - 1]) cylinder(d = 6.4 / cos(30), h = 3, $fn = 6);
    }
    for (x = [-45, 45], s = [-1, 1])
      translate([x - 12.5, s * (iw / 2 + cradle_wall / 2) - cradle_wall, cradle_t + 3]) cube([25, 2 * cradle_wall, 4]);
  }
}

module cradle_in_place() { translate([pb_cx, pb_cy, Zi]) mirror([0, 0, 1]) cradle(); }

/* ---------- preview helpers ---------- */
module panel_dummy() {
  color("#222") translate([-panel_w / 2, -panel_h / 2, 0]) cube([panel_w, panel_h, 2]);
  color("#333") translate([-panel_w / 2, -78.5, 2]) cube([panel_w, 157, panel_t - 2]);
  color("#c8a040") for (p = inserts) translate([p[0], p[1], panel_t - 1]) cylinder(d = 5, h = 1.2);
}

module mesh_dummy() {
  zf = -standoff;
  color("#8a8") {
    for (i = [-4 : 1]) translate([-W / 2 - 40, H / 2 - mesh_wire / 2 + i * mesh_pitch, zf - mesh_wire * 1.5])
      rotate([0, 90, 0]) cylinder(d = mesh_wire, h = W + 80, $fn = 12);
    for (i = [-4 : 4]) translate([i * mesh_pitch, -H / 2 - 40, zf - mesh_wire / 2])   // hooks sit mid-opening
      rotate([-90, 0, 0]) cylinder(d = mesh_wire, h = H + 80, $fn = 12);
  }
}

module assembly(explode = 0) {
  panel_dummy();
  translate([0, 0, explode]) {
    color("#4a7bd0") shell();
    color("#e08a2a") translate([0, 0, explode]) cradle_in_place();
  }
  color("#e0c02a") translate([0, explode / 2, explode]) for (s = [-1, 1]) at_x(s * hook_x) hook_local();
  color("#e0c02a") translate([0, -explode / 2, explode]) for (s = [-1, 1]) at_x(s * hook_x) foot_local();
}

module half(xmin, xmax) {
  intersection() { children(); translate([xmin, -H, -1]) cube([xmax - xmin, 2 * H, D + 2]); }
}

// previews are turned so that up is +z (OpenSCAD's view convention), LEDs towards -y
module upright() { rotate([90, 0, 180]) children(); }

if (part == "assembly") upright() { assembly(); mesh_dummy(); }
else if (part == "exploded") upright() assembly(40);
else if (part == "section") upright() intersection() {
  union() { assembly(); mesh_dummy(); }
  translate([hook_x, -H, -60]) cube([W, 2 * H, D + 120]);
}
else if (part == "rear_left")  translate([0, 0, D]) mirror([0, 0, 1]) half(-W, rear_split) shell();
else if (part == "rear_right") translate([0, 0, D]) mirror([0, 0, 1]) half(rear_split, W) shell();
else if (part == "hook")   translate([-z_tip0, -(H / 2 - hook_tip_len), 0]) hook_local();
else if (part == "foot")   translate([standoff, H / 2 + hook_t, 0]) foot_local();
else if (part == "cradle") cradle();
