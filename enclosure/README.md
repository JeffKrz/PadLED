# Fence-mount enclosure

A printed housing for the 64x32 P5 panel (320 x 160 mm) that replaces the
panel's original frame and hangs on the welded mesh (50 x 50 mm) of a padel
court with two hooks. Everything is parametric in `padled_enclosure.scad`
(OpenSCAD 2021.01 or newer); `./export.sh` writes the STLs to `stl/`.

![Front](images/front.png)
![Back with hooks](images/back.png)
![Exploded](images/exploded.png)

Outer size 336 x 175 x 64 mm. Every part fits a 255 x 210 mm bed.

## Design

- **Front shell** (2 parts, split at the centre): slim bezel with a 45°
  chamfered opening, a recess for a 2 mm polycarbonate window (ball
  protection) and the panel pocket. The lip covers only 1 mm of the panel
  edge, so the outer LED rows stay visible.
- **Rear shell** (2 parts, split at x = -40 mm): offset from the front joint
  so each shell bridges the other's seam. Noses at the rim press the panel
  against the window. 30 mm of room behind the panel for the Interstate 75W,
  cables and the power bank.
- **Power bank cradle**: screwed across the rear joint, so it is also the
  splice plate. Fits a 150 x 72 x 16 mm power bank (`pb_*` parameters) and
  holds it with a hook-and-loop strap through the rail windows.
- **Hooks** (2x): printed flat, so the layers run around the bend. The arm
  passes through a mesh opening and the tip drops 20 mm behind a horizontal
  wire; the 13 mm throat takes both wire layers of the mesh. Hooks are
  250 mm apart (5 mesh pitches) and the rear wall has slots for ±5 mm
  sideways adjustment.
- **Feet** (2x): same 8 mm stand-off as the hooks, so the case hangs plumb.
  A cable-tie channel lashes the bottom to a mesh wire so a ball hit cannot
  lift the display off the hooks (and makes it harder to walk off with).
- Vents in the bottom and the upper rear wall; Ø12 mm hole in the bottom
  for a charging cable or a USB-C panel-mount extension.

## Before printing

Measure the panel and adjust the parameters at the top of the `.scad` file:

| Parameter | Default | |
| --- | --- | --- |
| `panel_w`, `panel_h` | 320, 160 | panel outline |
| `panel_t` | 15 | thickness incl. plastic back frame |
| `win_t` | 2 | window sheet thickness (0 = no window) |
| `pb_len`, `pb_wid` | 150, 72 | power bank |
| `mesh_wire` | 5 | fence wire diameter |
| `hook_x` | 125 | hook position; 2 x `hook_x` must be a multiple of 50 |

`openscad padled_enclosure.scad` shows the assembly with a mesh; set
`part = "section"` to check the hook throat against the wires.

## Printing

PETG or (better, for UV and summer heat) ASA. 0.2 mm layers, 4 walls,
20-25 % infill; hooks and feet 100 % or 6 walls.

| Part | Qty | Orientation |
| --- | --- | --- |
| `front_left`, `front_right` | 1 each | front face down |
| `rear_left`, `rear_right` | 1 each | rear wall down |
| `cradle` | 1 | plate down |
| `hook` | 2 | on its side (as exported) |
| `foot` | 2 | on its side (as exported) |

No supports needed.

## Hardware

| Item | Qty |
| --- | --- |
| Polycarbonate sheet 326 x 166 x 2 mm (clear or smoked) | 1 |
| M3 x 50 cylinder head screws (rear shell to front shell) | 16 |
| M3 x 8 screws + M3 nuts (cradle) | 8 |
| M4 x 12 screws + washers + M4 nuts (hooks and feet) | 8 |
| 1.75 mm filament, 2 x 24 mm (alignment pins) | 2 |
| Foam tape 1-2 mm (on the pressing noses) | ~0.5 m |
| Hook-and-loop strap 20 mm, cable ties ≤ 5 mm | |

The M3 screws cut their own thread in the Ø2.6 mm pilots; for frequent
opening set `screw_pilot_d = 4.0` and use M3 heat-set inserts.

## Assembly

1. Remove the panel's original frame/magnets if they stick out beyond
   `panel_t`.
2. Push the filament pins into the front shell halves and glue the joint
   (CA or epoxy) on a flat surface.
3. Front face down: insert the window, then the panel (LEDs to the window,
   HUB75 *input* the right way up).
4. Mount the hooks and feet on the rear halves (screw heads inside, nuts in
   the traps on the mesh side), screw the cradle across the rear joint and
   strap in the power bank.
5. Plug the Interstate 75W onto the panel, connect panel power and USB-C,
   stick foam tape on the noses and screw the rear shell on.

## Hanging it up

Tilt the top towards the fence, pass both hook arms through mesh openings,
drop the tips behind a horizontal wire and let the case swing down against
the mesh. Lash both feet to a mesh wire with cable ties.

The housing is splash-resistant, not waterproof: take it down in heavy rain,
and keep the power bank out of direct summer sun for long periods.
