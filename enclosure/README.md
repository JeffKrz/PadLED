# Fence-mount enclosure

A printed rear shell for the 64x32 P5 panel (320 x 160 mm) that hangs on the
**outside** of a padel court's welded-mesh fence (50 x 50 mm), LEDs facing
the court through the mesh. The panel keeps its own plastic frame: the shell
slips over it and is screwed to the frame's six M3 threaded inserts.
Everything is parametric in `padled_enclosure.scad` (OpenSCAD 2021.01 or
newer); `./export.sh` writes the STLs to `stl/`.

![Seen from the court](images/court.png)
![Seen from outside](images/outside.png)
![Exploded](images/exploded.png)
![Section through a hook](images/section.png)

Outer size 327 x 167 x 51 mm. Every part fits a 255 x 210 mm bed.

## Design

- **Shell** (2 parts, joined at x = -40 mm): a tray that covers the panel's
  sides flush with the LED face and closes the back. Six posts sit on the
  frame's threaded inserts; M3 screws go in from the back through counterbores
  in the posts. The panel itself ties the two halves together. 33 mm of room
  behind the frame: 10 mm for the Interstate 75W and the power plug, plus the
  power bank.
- **Power bank cradle**: screwed across the shell joint (also the splice
  plate). Fits a 150 x 72 x 16 mm power bank (`pb_*`) and holds it with a
  hook-and-loop strap through the rail windows.
- **Hooks** (2x, top): a plate screwed onto the top of the shell, an arm that
  reaches forward through a mesh opening and a tip that drops 20 mm on the
  court side of a horizontal wire. The 13 mm throat takes both wire layers. A
  pad under the arm keeps the LED face 10 mm off the mesh (`standoff`) and
  covers only the 3.5 mm shell rim. Hooks are 250 mm apart (5 mesh pitches)
  and the top wall has slots for ±5 mm sideways adjustment.
- **Feet** (2x, bottom): the same stand-off pad, plus a cable-tie channel to
  lash the bottom to a mesh wire so a ball hitting the fence cannot bounce the
  display off its hooks (and it is harder to walk off with).
- Vents in the rear wall and the bottom; Ø12 mm hole in the bottom for a
  charging cable or a USB-C panel-mount extension.

The hooked wire sits in front of the shell's top rim. The wires further down
run across the LEDs; a 5 mm wire hides about one pixel row or column.

## Panel data (measured)

From a 1:1 scan of the frame's back (rib pitch 80.2 mm = 320 / 4 confirms
the scale): six M3 inserts at x = -151.9 / 0 / +151.9 mm along the long
axis and y = ±72 mm, relative to the panel centre. The middle pair sits on
the centre rib. The frame is 15 mm deep from the LED face and about
157 mm wide. If a post doesn't meet its insert, adjust `inserts`; the
Ø3.8 mm holes allow about ±0.4 mm.

## Printing

PETG or (better, for UV and summer heat) ASA. 0.2 mm layers, 4 walls,
20-25 % infill; hooks and feet 100 % or 6 walls.

| Part | Qty | Orientation |
| --- | --- | --- |
| `rear_left`, `rear_right` | 1 each | rear wall down |
| `cradle` | 1 | plate down |
| `hook` | 2 | on its side (as exported) |
| `foot` | 2 | on its side (as exported) |

No supports needed.

## Hardware

| Item | Qty |
| --- | --- |
| M3 x 8 cylinder head screws, ISO 4762 (shell to the frame inserts) | 6 |
| M3 x 8 screws + M3 nuts (cradle) | 8 |
| M4 x 12 screws + washers + M4 nuts (hooks and feet) | 8 |
| Hook-and-loop strap 20 mm, cable ties ≤ 5 mm | |
| 2.5 mm hex key, at least 40 mm long (counterbores are 32 mm deep) | |

Check how deep the inserts are threaded: M3 x 8 goes 4 mm in. For a
different length, change `post_floor`.

## Assembly

1. Unscrew the magnet feet from the frame's inserts.
2. Mount the hooks (top) and feet (bottom) on the shell halves: screw heads
   inside, nuts in the traps on the outside. Screw the cradle across the
   joint and strap in the power bank.
3. Plug the Interstate 75W onto the panel and connect panel power and USB-C.
4. Lay the panel LEDs down, put both shell halves over it and screw the six
   M3 x 8 through the posts into the inserts.

## Hanging it up

From outside the court: tilt the top towards the fence, pass both hook arms
through mesh openings (hooks mid-opening), drop the tips over a horizontal
wire and let the display swing down against the mesh. Lash both feet to a
mesh wire with cable ties.

The LED face is open towards the mesh. The 10 mm stand-off keeps the wires
off the LEDs, but a hard hit can push the fence further than that; raise
`standoff` if the fence is slack. The housing is splash-resistant, not
waterproof: take it down in heavy rain, and keep the power bank out of
direct summer sun for long periods.
