// PadLED enclosure: a rear shell that screws onto the threaded inserts of the
// panel's own plastic frame and hangs on the outside of a padel court's
// welded-mesh fence, LEDs facing the court through the mesh.
//
// Coordinates (assembly): x = width (centred), y = height (centred, up),
// z = depth: z = 0 is the LED face, +z points away from the fence.
//
// Render one part:  openscad -D 'part="rear_left"' -o rear_left.stl padled_enclosure.scad
// Parts: assembly, exploded, section, rear_left, rear_right, hook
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
rear_split = 40;    // the shell is printed in two parts, joined at this x

/* ---------- posts onto the inserts (M3x8 from the back) ---------- */
post_d     = 10;
post_floor = 4;     // thickness under the screw head; M3 length = post_floor + thread depth
post_hole  = 3.8;   // generous, absorbs measuring tolerance
post_cbore = 6.5;   // head counterbore, reached through the rear wall

/* ---------- fence mesh (welded mesh 50x50, display hangs on the outside) ---------- */
// FIP: square mesh, 50 to 70.8 mm openings, wires up to 4 mm
mesh_wire  = 4;               // the throat is sized for the thickest FIP wire
mesh_thick = 2 * mesh_wire;   // horizontal + vertical wire layers
mesh_pitch  = 50;             // preview only (our court)
mesh_offset = 25;             // preview only: where a vertical wire sits

/* ---------- hooks (the LED face rests directly on the mesh) ---------- */
// Spacing 219 mm and width 24 mm fit every FIP mesh: for any pitch from 50 to
// 70.8 mm (and wires up to 4 mm) both hooks find an opening at the same time,
// with at least 3 mm to spare (see README).
hook_x       = 109.5; // hooks at +-hook_x
hook_w       = 24;
hook_t       = 3;     // material thickness: plate on the shell and arm through the mesh
hook_tip_t   = 3;     // material thickness of the tip
hook_tip_len = 20;    // reaches down on the court side of the wire
hook_throat_clear = 0.5;  // throat = 2 x 4 mm wire + this
hook_screw_dx = 6;    // two M3 x 10 per hook, side by side at +-hook_screw_dx
pad_t        = 3;     // wall reinforcement under each hook, with M3 nut traps
m3_clear_d   = 3.4;
m3_nut_af    = 5.8;   // across flats incl. clearance
m3_nut_depth = 2.6;

/* ---------- power bank (Intenso XS5000), taped to the rear wall ---------- */
pb_x  = 63;           // along the panel's long axis
pb_y  = 93;           // across
pb_t  = 12.6;
pb_cx = -40;          // centre of the frame's 2nd window (seen from the back: the
pb_cy = 0;            // window next to the one with the Interstate 75W)
tape_t = 1;           // double-sided tape
// How far the power bank may reach into the frame window. The scan shows the
// window as about 60.5 x 135.5 mm, too short for 63 mm: so 0 by default. If
// the power bank does drop into the window, set 2.6 and the shell gets thinner.
pb_into_frame = 0;
pb_rib   = 2;         // locating corners around the power bank
pb_rib_h = 5;

/* ---------- openings ---------- */
cable_d = 10;         // hole in the bottom for the charging cable
cable_x = pb_cx;

$fn = 48;
eps = 0.01;

/* ---------- derived ---------- */
in_w = panel_w + 2 * tol;
in_h = panel_h + 2 * tol;
W = in_w + 2 * wall;
H = in_h + 2 * wall;
cavity = max(back_clear + 1, pb_t + tape_t - pb_into_frame + 0.4);   // free depth behind the frame
D = panel_t + cavity + back_t;                 // LED face to back face
Zi = D - back_t;                               // inner face of the rear wall
mount_z = panel_t + cavity / 2;                // M3 screws of the hooks
throat = mesh_thick + hook_throat_clear;
z_tip0 = -throat - hook_tip_t;

echo(str("Outer size: ", W, " x ", H, " x ", D, " mm"));
echo(str("Post screws: M3 x ", post_floor + 4, " (4 mm into the inserts)"));

/* ---------- helpers ---------- */
module rrect(w, h, r) { offset(r = r) square([w - 2 * r, h - 2 * r], center = true); }

/* ---------- shell ---------- */
// M3 holes through the top wall, nut traps in the pad inside
module mount_holes(x) {
  for (dx = [-hook_screw_dx, hook_screw_dx]) translate([x + dx, H / 2 - wall - pad_t, mount_z]) {
    translate([0, -1, 0]) rotate([-90, 0, 0]) cylinder(d = m3_clear_d, h = wall + pad_t + 2);
    translate([0, -1, 0]) rotate([-90, 0, 0]) rotate([0, 0, 30]) cylinder(d = m3_nut_af / cos(30), h = m3_nut_depth + 1, $fn = 6);
  }
}

// corners that locate the power bank on the rear wall (it is held by tape)
module pb_corners() {
  ox = pb_x / 2 + 0.5; oy = pb_y / 2 + 0.5; l = 12;
  for (sx = [-1, 1], sy = [-1, 1]) translate([pb_cx + sx * ox, pb_cy + sy * oy, Zi - pb_rib_h]) {
    translate([sx > 0 ? 0 : -pb_rib, sy > 0 ? -l + pb_rib : -pb_rib, 0]) cube([pb_rib, l, pb_rib_h + eps]);
    translate([sx > 0 ? -l + pb_rib : -pb_rib, sy > 0 ? 0 : -pb_rib, 0]) cube([l, pb_rib, pb_rib_h + eps]);
  }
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
      // reinforcement under the hooks
      for (sx = [-1, 1])
        translate([sx * hook_x - (hook_w + 6) / 2, H / 2 - wall - pad_t, panel_t])
          cube([hook_w + 6, pad_t + eps, cavity + eps]);
      pb_corners();
    }
    for (p = inserts) translate([p[0], p[1], 0]) {
      cylinder(d = post_hole, h = D + 1);
      translate([0, 0, panel_t + post_floor]) cylinder(d = post_cbore, h = D);
    }
    for (sx = [-1, 1]) mount_holes(sx * hook_x);
    // vents: rear wall above the power bank, bottom
    for (x = [-80 : 16 : 80]) hull() for (y = [54, 62]) translate([x, y, Zi - 1]) cylinder(d = 4, h = back_t + 2);
    for (x = [-60, 60]) hull() for (dx = [-10, 10])
      translate([x + dx, -H / 2 - 1, panel_t + cavity / 2]) rotate([-90, 0, 0]) cylinder(d = 5, h = wall + 2);
    translate([cable_x, -H / 2 - 1, panel_t + cavity / 2]) rotate([-90, 0, 0]) cylinder(d = cable_d, h = wall + 2);
  }
}

/* ---------- hook: 2D profile in (z, y), extruded along x ---------- */
module hook_profile() {
  t = H / 2;
  union() {
    // tip and arm through the mesh, rounded
    offset(r = 1) offset(delta = -1) offset(r = -3) offset(delta = 3) difference() {
      union() {
        translate([z_tip0, t]) square([-z_tip0, hook_t]);
        translate([z_tip0, t - hook_tip_len]) square([hook_tip_t, hook_tip_len + hook_t]);
      }
      translate([z_tip0 + hook_tip_t, t - hook_tip_len]) polygon([[1, -1], [-hook_tip_t / 2, -1], [1, 4]]);   // lead-in
    }
    // plate on the shell (sharp inside corner at the shell edge)
    translate([-eps, t]) square([D + eps, hook_t]);
  }
}

// M3 holes along y (screw heads on top, nuts inside the shell)
module mount_holes_3d() {
  for (dw = [-hook_screw_dx, hook_screw_dx]) translate([mount_z, H / 2 + hook_t, hook_w / 2 + dw])
    rotate([90, 0, 0]) translate([0, 0, -1]) cylinder(d = m3_clear_d, h = hook_t + 2);
}

module hook_local() { difference() { linear_extrude(hook_w) hook_profile(); mount_holes_3d(); } }

// profile frame (X = z, Y = y, Z = width) to the assembly, centred on x
module at_x(x) { translate([x, 0, 0]) rotate([0, -90, 0]) translate([0, 0, -hook_w / 2]) children(); }

module pb_dummy() { color("#e08a2a") translate([pb_cx - pb_x / 2, pb_cy - pb_y / 2, Zi - tape_t - pb_t]) cube([pb_x, pb_y, pb_t]); }

/* ---------- preview helpers ---------- */
module panel_dummy() {
  color("#222") translate([-panel_w / 2, -panel_h / 2, 0]) cube([panel_w, panel_h, 2]);
  color("#333") translate([-panel_w / 2, -78.5, 2]) cube([panel_w, 157, panel_t - 2]);
  color("#c8a040") for (p = inserts) translate([p[0], p[1], panel_t - 1]) cylinder(d = 5, h = 1.2);
}

module mesh_dummy() {
  zf = 0;
  color("#8a8") {
    for (i = [-4 : 1]) translate([-W / 2 - 40, H / 2 - mesh_wire / 2 + i * mesh_pitch, zf - mesh_wire * 1.5])
      rotate([0, 90, 0]) cylinder(d = mesh_wire, h = W + 80, $fn = 12);
    for (i = [-4 : 3]) translate([mesh_offset + i * mesh_pitch, -H / 2 - 40, zf - mesh_wire / 2])
      rotate([-90, 0, 0]) cylinder(d = mesh_wire, h = H + 80, $fn = 12);
  }
}

module assembly(explode = 0) {
  panel_dummy();
  translate([0, 0, explode]) {
    color("#4a7bd0") shell();
    translate([0, 0, explode]) pb_dummy();
  }
  color("#e0c02a") translate([0, explode / 2, explode]) for (s = [-1, 1]) at_x(s * hook_x) hook_local();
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
