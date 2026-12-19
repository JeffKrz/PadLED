// PadLED enclosure: replaces the panel's original frame with a two-shell
// housing that hangs on the welded-mesh fence of a padel court with hooks.
//
// Coordinates (assembly): x = width (centred), y = height (centred, up),
// z = depth: z = 0 is the front face, +z points back towards the fence.
//
// Render one part:  openscad -D 'part="front_left"' -o front_left.stl padled_enclosure.scad
// Parts: assembly, front_left, front_right, rear_left, rear_right, hook,
//        foot, cradle   (export.sh builds all of them)

part = "assembly";

/* ---------- LED panel (64x32, P5) -- measure yours ---------- */
panel_w = 320;      // panel width
panel_h = 160;      // panel height
panel_t = 15;       // panel thickness incl. plastic back frame (measure!)

/* ---------- front window (polycarbonate, cut to win_w x win_h) ---------- */
win_t      = 2;     // sheet thickness; 0 = no window
win_margin = 3;     // window is this much larger than the panel on each side

/* ---------- housing ---------- */
tol         = 0.6;  // clearance per side around panel and window
wall        = 4.5;  // outer wall beside the window
lip_t       = 2.5;  // front lip thickness
lip_overlap = 1.0;  // lip covers this much of the panel edge (P5 LEDs start ~1.5 mm in)
shell_extra = 2;    // free depth behind the panel in the front shell (pressing noses + foam)
rear_d      = 42;   // depth of the rear shell (electronics + power bank)
back_t      = 3;    // rear wall thickness
corner_r    = 6;    // outer corner radius
rear_split  = -40;  // x of the rear shell joint (front shell splits at x = 0)

/* ---------- screws ---------- */
screw_pilot_d = 2.6;    // pilot in the front shell for M3 (use 4.0 for heat-set inserts)
screw_pilot_l = 15;
screw_clear_d = 3.4;
tube_d        = 9;      // screw tubes in the rear shell
// M3x50 screws from the back: x positions along top/bottom, y positions on the sides
screws_x = [-155, -90, -25, 25, 90, 155];
screws_y = [-45, 45];

/* ---------- fence mesh (welded mesh 50x50) ---------- */
mesh_pitch = 50;
mesh_wire  = 5;               // wire diameter
mesh_thick = 2 * mesh_wire;   // horizontal + vertical wire layers

/* ---------- hooks and feet ---------- */
hook_x       = 125;   // hooks/feet at +-hook_x: 2*hook_x must be a multiple of mesh_pitch
hook_w       = 30;    // width of hook and foot
hook_foot_t  = 8;     // stand-off between rear wall and mesh (same for hook and foot)
hook_foot_h  = 54;    // foot height (both)
hook_arm_t   = 8;     // arm thickness (rests on the wire)
hook_tip_t   = 6;
hook_tip_len = 20;    // how far the tip reaches down behind the wire
hook_throat_clear = 3;
mount_dy     = 15;    // the two M4 screws are at +-mount_dy from the mount centre
mount_slot   = 5;     // rear-wall slots allow +-mount_slot sideways adjustment
pad_t        = 3;     // rear wall reinforcement behind each mount
m4_clear_d   = 4.5;
m4_nut_af    = 7.4;   // across flats incl. clearance
m4_nut_depth = 5.2;   // nut trap depth from the mesh side

/* ---------- power bank cradle ---------- */
pb_len  = 150;        // power bank length (x)
pb_wid  = 72;         // width (y)
pb_cx   = -20;        // cradle centre; it also splices the rear shell joint
pb_cy   = -20;
cradle_t     = 5;
cradle_rail  = 14;
cradle_wall  = 4;
cradle_len   = 160;
cradle_screws = [[-92, -25], [-92, 25], [-55, -25], [-55, 25], [-25, -25], [-25, 25], [52, -25], [52, 25]]; // absolute x, y relative to pb_cy

/* ---------- openings ---------- */
cable_d  = 12;        // grommet hole in the bottom (charging cable / USB-C extension)
cable_x  = 0;

$fn = 48;
eps = 0.01;

/* ---------- derived ---------- */
pocket_w = panel_w + 2 * tol;
pocket_h = panel_h + 2 * tol;
win_w    = panel_w + 2 * win_margin;       // cut size of the window
win_h    = panel_h + 2 * win_margin;
recess_w = win_w + 2 * tol;
recess_h = win_h + 2 * tol;
W = recess_w + 2 * wall;
H = recess_h + 2 * wall;
band    = (W - pocket_w) / 2;              // solid band around the panel
screw_d = band / 2;                        // screw centre from the outer edge
shell_d = lip_t + win_t + panel_t + shell_extra;
Zb = shell_d + rear_d;                     // back face
open_w = panel_w - 2 * lip_overlap;
open_h = panel_h - 2 * lip_overlap;
mount_y = H / 2 - 40;                      // hook mount centre (top); feet at -mount_y

echo(str("Outer size: ", W, " x ", H, " x ", Zb, " mm"));
echo(str("Window cut size: ", win_w, " x ", win_h, " x ", win_t, " mm"));
echo(str("Screw length (M3): ", rear_d + 8, " mm"));

/* ---------- helpers ---------- */
module rrect(w, h, r) {
  offset(r = r) square([w - 2 * r, h - 2 * r], center = true);
}

module rbox(w, h, d, r) {
  linear_extrude(d) rrect(w, h, r);
}

function screw_points() = concat(
  [for (x = screws_x) [x,  H / 2 - screw_d]],
  [for (x = screws_x) [x, -H / 2 + screw_d]],
  [for (y = screws_y) [ W / 2 - screw_d, y]],
  [for (y = screws_y) [-W / 2 + screw_d, y]]
);

/* ---------- front shell ---------- */
module front_shell() {
  difference() {
    rbox(W, H, shell_d, corner_r);
    // viewing opening with 45 degree chamfer to the front
    hull() {
      translate([0, 0, lip_t]) linear_extrude(eps) square([open_w, open_h], center = true);
      translate([0, 0, -eps]) linear_extrude(eps) square([open_w + 2 * lip_t, open_h + 2 * lip_t], center = true);
    }
    // window recess
    translate([0, 0, lip_t - eps]) linear_extrude(win_t + 2 * eps) square([recess_w, recess_h], center = true);
    // 45 degree step from window recess to panel pocket (printable)
    hull() {
      translate([0, 0, lip_t + win_t]) linear_extrude(eps) square([recess_w, recess_h], center = true);
      translate([0, 0, lip_t + win_t + (recess_w - pocket_w) / 2]) linear_extrude(eps) square([pocket_w, pocket_h], center = true);
    }
    // panel pocket
    translate([0, 0, lip_t + win_t]) linear_extrude(shell_d) square([pocket_w, pocket_h], center = true);
    // screw pilots from the back
    for (p = screw_points())
      translate([p[0], p[1], shell_d - screw_pilot_l]) cylinder(d = screw_pilot_d, h = screw_pilot_l + eps);
    // alignment pins (1.75 mm filament) across the centre joint
    for (s = [-1, 1])
      translate([0, s * (H / 2 - band / 2), shell_d - 8]) rotate([0, 90, 0]) cylinder(d = 2.0, h = 24, center = true, $fn = 16);
  }
}

/* ---------- rear shell ---------- */
// noses press the panel forward; local frame: e along edge, d inward from the outer edge
module nose_local(len = 16) {
  // base block with 45 degree gusset towards the rear wall (printable upside down)
  hull() {
    translate([-len / 2, wall - eps, 0]) cube([len, band + 6 - wall, 6]);
    translate([-len / 2, wall - eps, 0]) cube([len, 0.5, band + 6 - wall + 6]);
  }
  // nose reaching forward into the panel pocket
  translate([-len / 2, band + 0.4, -shell_extra]) cube([len, 6 - 0.4, shell_extra + eps]);
}

module noses() {
  translate([0, 0, shell_d]) {
    for (x = [-122, -57, 57, 122]) {
      translate([x,  H / 2, 0]) mirror([0, 1, 0]) nose_local();
      translate([x, -H / 2, 0]) nose_local();
    }
    translate([ W / 2, 0, 0]) rotate([0, 0, 90]) nose_local();
    translate([-W / 2, 0, 0]) rotate([0, 0, -90]) nose_local();
  }
}

module mount_slots(x, y) {
  for (dy = [-mount_dy, mount_dy])
    hull()
      for (dx = [-mount_slot, mount_slot])
        translate([x + dx, y + dy, Zb - back_t - pad_t - 1]) cylinder(d = m4_clear_d, h = back_t + pad_t + 2);
}

module rear_shell() {
  difference() {
    union() {
      difference() {
        translate([0, 0, shell_d]) rbox(W, H, rear_d, corner_r);
        translate([0, 0, shell_d - eps]) linear_extrude(rear_d - back_t + eps) rrect(W - 2 * wall, H - 2 * wall, max(corner_r - wall, 0.5));
      }
      // screw tubes, clipped to the outline
      intersection() {
        translate([0, 0, shell_d]) rbox(W, H, rear_d, corner_r);
        for (p = screw_points()) translate([p[0], p[1], shell_d]) cylinder(d = tube_d, h = rear_d);
      }
      noses();
      // reinforcement pads behind hooks and feet
      for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * hook_x - (hook_w + 6) / 2, sy * mount_y - (2 * mount_dy + 24) / 2, Zb - back_t - pad_t])
          cube([hook_w + 6, 2 * mount_dy + 24, pad_t + eps]);
    }
    for (p = screw_points())
      translate([p[0], p[1], shell_d - 1]) cylinder(d = screw_clear_d, h = rear_d + 2);
    for (sx = [-1, 1], sy = [-1, 1]) mount_slots(sx * hook_x, sy * mount_y);
    // cradle screws (M3x8, heads on the fence side)
    for (p = cradle_screws) translate([p[0], pb_cy + p[1], Zb - back_t - 1]) cylinder(d = screw_clear_d, h = back_t + 2);
    // vents in the rear wall (upper area, behind the panel) and the bottom
    for (x = [-80 : 16 : 80]) hull() for (y = [30, 62]) translate([x, y, Zb - back_t - 1]) cylinder(d = 4, h = back_t + 2);
    for (x = [-125, -60, 60, 125]) hull() for (dx = [-10, 10])
      translate([x + dx, -H / 2 - 1, shell_d + rear_d / 2]) rotate([-90, 0, 0]) cylinder(d = 5, h = wall + 2);
    // cable grommet hole in the bottom
    translate([cable_x, -H / 2 - 1, shell_d + (rear_d - back_t) / 2]) rotate([-90, 0, 0]) cylinder(d = cable_d, h = wall + 2);
  }
}

/* ---------- hook and foot (local frame: u = depth from rear wall, v = up, extruded along w) ---------- */
hook_throat = mesh_thick + hook_throat_clear;
tip_u0 = hook_foot_t + hook_throat;
tip_u1 = tip_u0 + hook_tip_t;
arm_v0 = hook_foot_h - hook_arm_t;          // underside of the arm = top of the wire

module hook_profile() {
  offset(r = 2) offset(delta = -2) offset(r = -3) offset(delta = 3)
    difference() {
      union() {
        square([hook_foot_t, hook_foot_h]);
        translate([0, arm_v0]) square([tip_u1, hook_arm_t]);
        translate([tip_u0, arm_v0 - hook_tip_len]) square([hook_tip_t, hook_tip_len + hook_arm_t]);
      }
      // lead-in chamfer at the inside of the tip
      translate([tip_u0, arm_v0 - hook_tip_len]) polygon([[-1, -1], [3, -1], [-1, 6]]);
    }
}

module mount_holes_local(cable_tie = false) {
  for (dv = [-mount_dy, mount_dy]) {
    translate([-1, hook_foot_h / 2 + dv, hook_w / 2]) rotate([0, 90, 0]) cylinder(d = m4_clear_d, h = hook_foot_t + 2);
    translate([hook_foot_t - m4_nut_depth, hook_foot_h / 2 + dv, hook_w / 2]) rotate([0, 90, 0])
      rotate([0, 0, 30]) cylinder(d = m4_nut_af / cos(30), h = m4_nut_depth + 1, $fn = 6);
  }
}

module hook() {
  difference() {
    linear_extrude(hook_w) hook_profile();
    mount_holes_local();
  }
}

module foot() {
  difference() {
    linear_extrude(hook_w) offset(r = 2) offset(delta = -2) square([hook_foot_t, hook_foot_h]);
    mount_holes_local();
    // cable-tie channel (ties up to 5 mm wide) to lash the bottom to a mesh wire
    translate([2.5, hook_foot_h / 2 - 3.25, -1]) cube([3, 6.5, hook_w + 2]);
  }
}

// place a local hook/foot on the back face, centred on mount (x, y)
module at_mount(x, y) {
  translate([x, y - hook_foot_h / 2, Zb]) rotate([0, -90, 0]) translate([0, 0, -hook_w / 2]) children();
}

/* ---------- power bank cradle (local: plate on z = 0, rails up) ---------- */
module cradle() {
  in_w = pb_wid + 1;
  out_w = in_w + 2 * cradle_wall;
  difference() {
    union() {
      translate([-cradle_len / 2, -out_w / 2, 0]) cube([cradle_len, out_w, cradle_t]);
      for (s = [-1, 1])
        translate([-cradle_len / 2, s > 0 ? in_w / 2 : -out_w / 2, 0]) cube([cradle_len, cradle_wall, cradle_t + cradle_rail]);
    }
    // M3 holes + nut traps on the power bank side (flush)
    for (p = cradle_screws) translate([p[0] - pb_cx, p[1], -1]) {
      cylinder(d = screw_clear_d, h = cradle_t + 2);
      translate([0, 0, cradle_t - 2.6]) cylinder(d = 6.4 / cos(30), h = 3, $fn = 6);
    }
    // strap windows in the rails (hook-and-loop strap around the power bank)
    for (x = [-45, 45], s = [-1, 1])
      translate([x - 12.5, s * (in_w / 2 + cradle_wall / 2) - cradle_wall, cradle_t + 3]) cube([25, 2 * cradle_wall, 4]);
  }
}

module cradle_in_place() {
  translate([pb_cx, pb_cy, Zb - back_t]) mirror([0, 0, 1]) cradle();
}

/* ---------- splitting ---------- */
module half(xmin, xmax) {
  intersection() {
    children();
    translate([xmin, -H, -1]) cube([xmax - xmin, 2 * H, Zb + 100]);
  }
}

/* ---------- preview helpers ---------- */
module panel_dummy() {
  color("#222") translate([-panel_w / 2, -panel_h / 2, lip_t + win_t]) cube([panel_w, panel_h, panel_t]);
  if (win_t > 0)
    color([0.7, 0.85, 1, 0.35]) translate([-win_w / 2, -win_h / 2, lip_t]) cube([win_w, win_h, win_t]);
}

module mesh_dummy() {
  wire_top = mount_y - hook_foot_h / 2 + arm_v0;      // hook arm rests here
  z0 = Zb + hook_foot_t;
  color("#8a8") {
    for (i = [-4 : 2]) translate([-W / 2 - 40, wire_top - mesh_wire / 2 + i * mesh_pitch, z0 + mesh_wire * 1.5])
      rotate([0, 90, 0]) cylinder(d = mesh_wire, h = W + 80, $fn = 12);
    for (i = [-4 : 4]) translate([i * mesh_pitch + mesh_pitch / 2, -H / 2 - 40, z0 + mesh_wire / 2])
      rotate([-90, 0, 0]) cylinder(d = mesh_wire, h = H + 80, $fn = 12);
  }
}

module assembly(explode = 0) {
  color("#d9d9d9") front_shell();
  panel_dummy();
  translate([0, 0, explode]) {
    color("#4a7bd0") rear_shell();
    color("#e08a2a") cradle_in_place();
    color("#e0c02a") translate([0, 0, explode]) {
      for (s = [-1, 1]) at_mount(s * hook_x, mount_y) hook();
      for (s = [-1, 1]) at_mount(s * hook_x, -mount_y) foot();
    }
  }
}

/* ---------- part selection (print orientation) ---------- */
// previews are turned so that up is +z (OpenSCAD's view convention), front towards -y
module upright() { rotate([90, 0, 180]) children(); }

if (part == "assembly") upright() { assembly(); mesh_dummy(); }
else if (part == "exploded") upright() assembly(40);
else if (part == "section") upright() intersection() {
  assembly();
  translate([hook_x, -H, -10]) cube([W, 2 * H, Zb + 60]);
}
else if (part == "front_left")  half(-W, 0) front_shell();
else if (part == "front_right") half(0, W) front_shell();
else if (part == "rear_left")   translate([0, 0, Zb]) mirror([0, 0, 1]) half(-W, rear_split) rear_shell();
else if (part == "rear_right")  translate([0, 0, Zb]) mirror([0, 0, 1]) half(rear_split, W) rear_shell();
else if (part == "hook")   hook();
else if (part == "foot")   foot();
else if (part == "cradle") cradle();
