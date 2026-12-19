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

Outer size 327 x 167 x 32 mm. Three printed parts (two shell halves, two hooks),
all within a 255 x 210 mm bed.

## Design

- **Shell** (2 parts, joined at x = +40 mm): a tray that covers the panel's
  sides flush with the LED face and closes the back. Six posts sit on the
  frame's threaded inserts; M3 screws go in from the back through counterbores
  in the posts. The panel itself ties the two halves together. 14 mm of room
  behind the frame: enough for the Interstate 75W and the power plug (10 mm)
  and for the power bank.
- **Power bank** (Intenso XS5000, 93 x 63 x 12.6 mm): taped with double-sided
  tape to the rear wall behind the frame's second window, seen from the back
  (the one next to the window with the Interstate 75W). Four corners on the
  rear wall locate it.
- **Hooks** (2x, top): a plate screwed onto the top of the shell, an arm that
  reaches forward through a mesh opening and a tip that drops 20 mm on the
  court side of a horizontal wire, all 3 mm thick (`hook_t`, `hook_tip_t`)
  and 24 mm wide. The 8.5 mm throat just takes two 4 mm wire layers, the
  FIP maximum. The LED face rests directly on the mesh; nothing holds the
  bottom. Hooks are 219 mm apart, which fits every FIP mesh (see below).
  Each is held by two M3 screws with nuts in traps inside the top wall.
- Vents in the rear wall and the bottom; Ø10 mm hole in the bottom, under
  the power bank, for the charging cable.

The hooked wire sits in front of the shell's top rim. The wires further down
run across the LEDs; a 4 mm wire hides most of one pixel row or column.

## Fence mesh

FIP rules ask for a square welded mesh (rhomboid only if woven) with
openings of 50 to 70.8 mm, wires of at most 4 mm (1.6-3 mm recommended),
horizontal wires on the court side and vertical wires outside. Hanging from
outside, the display rests on the vertical wires and the hook catches a
horizontal wire on the court side; the throat is sized for 2 x 4 mm wire.
Measure the wire first: a thicker one does not fit (raise `mesh_wire`).

**Hook spacing for any FIP mesh.** Both hooks have to pass through openings
at the same time. With wire pitch p, wire diameter d, hook spacing S and
hook width w, the second hook is offset from the first by
e = |S - p·round(S/p)| relative to the grid, so both fit when

    w + e ≤ p - d

Worst for a given S is a pitch where S/p is a half-integer (e = p/2). For
S = 219 mm the only such pitch in range is 62.6 mm; the other limit is
p = 50 mm, where e = 19 mm. Checking every pitch from 50 to 70.8 mm and
every wire from 1.6 to 4 mm (reading 50-70.8 both as pitch and as clear
opening) leaves at least 3.0 mm to spare with w = 24 mm. The same check
gives w ≤ 23.8 mm for the old 250 mm spacing, and w ≤ 33.5 mm for a narrow
112.5 mm spacing; among spacings above 200 mm, 219 mm allows the widest hooks.
`mesh_pitch` and `mesh_offset` only place
the wires in the preview.

## Panel data (measured)

From a 1:1 scan of the frame's back (rib pitch 80.2 mm = 320 / 4 confirms
the scale): six M3 inserts at x = -151.9 / 0 / +151.9 mm along the long
axis and y = ±72 mm, relative to the panel centre. The middle pair sits on
the centre rib. The frame is 15 mm deep from the LED face and about
157 mm wide. If a post doesn't meet its insert, adjust `inserts`; the
Ø3.8 mm holes allow about ±0.4 mm.

The windows in the frame measure about 60.5 x 135.5 mm in the scan (67 mm
long in a 40 mm wide strip in the middle). The power bank is 63 mm long, so
it cannot drop into its window and lies on the frame ribs:
`pb_into_frame = 0`. If it does drop in by 2.6 mm on the real panel, set
`pb_into_frame = 2.6` and the shell gets 2.6 mm thinner.

## Charging

The power bank has USB-C (in and out), Micro-USB (in) and USB-A (out). Run
a short USB-C extension (male to female, 15-20 cm) from the power bank's
input through the hole in the bottom and plug the charger in there; or fit a
USB-C panel-mount socket in place of the hole. Whether the display keeps
running while the power bank charges depends on its pass-through support:
try it before relying on it.

## Printing

PETG or (better, for UV and summer heat) ASA. 0.2 mm layers, 4 walls,
20-25 % infill; hooks 100 %.

| Part | Qty | Orientation |
| --- | --- | --- |
| `rear_left`, `rear_right` | 1 each | rear wall down |
| `hook` | 2 | on its side (as exported) |

No supports needed.

## Hardware

| Item | Qty |
| --- | --- |
| M3 x 8 cylinder head screws, ISO 4762 (shell to the frame inserts) | 6 |
| M3 x 10 screws + M3 nuts (hooks) | 4 |
| Double-sided foam tape (power bank) | |
| 2.5 mm hex key, at least 20 mm long (counterbores are 13 mm deep) | |

Check how deep the inserts are threaded: M3 x 8 goes 4 mm in. For a
different length, change `post_floor`.

## Assembly

1. Unscrew the magnet feet from the frame's inserts.
2. Mount the hooks on top of the shell halves: screw heads on the hook,
   nuts in the traps inside. Tape the power bank between its corners.
3. Plug the Interstate 75W onto the panel and connect panel power and USB-C.
4. Lay the panel LEDs down, put both shell halves over it and screw the six
   M3 x 8 through the posts into the inserts.

## Hanging it up

From outside the court: tilt the top towards the fence, pass both hook arms
through mesh openings (hooks mid-opening), drop the tips over a horizontal
wire and let the display swing down against the mesh.

The LED face rests on the mesh wires; balls hitting the fence act on the
LEDs through the wires. The housing is splash-resistant, not
waterproof: take it down in heavy rain, and keep the power bank out of
direct summer sun for long periods.
