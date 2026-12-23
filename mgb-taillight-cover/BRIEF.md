# Brief: MGB rear tail light boot cover (Lucas L.676)

## Goal

Design a 3D-printable protective cover that fits inside the boot of an MGB, behind
the rear tail light (Lucas L.676 lamp). Its only job is to stop luggage knocking the
two bulb holders and their wiring. It does not house any electronics.

Deliverables:

1. A parametric CAD model of the cover (every dimension below exposed as a named
   parameter).
2. A printable STL of the cover, plus a mirrored STL for the other side of the car.
3. A thin flat fit-test template with the same outline and stud holes, plus its
   mirror.

A working OpenSCAD reference implementation exists alongside this file as
`cover.scad`. You may rebuild from this brief in any CAD tool, or start from that
file. If the two disagree, this brief describes the intent.

## How it mounts

- The lamp is fixed to the outside of the body by three threaded studs that are part
  of the lamp. They pass through the body panel into the boot and are fastened there
  with nuts. The studs cannot turn, so everything is tightened from inside the boot.
- The cover slips over the three studs and rests on top of the existing lamp nuts.
  It is held by a second nut on each stud. The lamp's own nuts and seal are not
  disturbed.
- Because the nuts go on from inside the boot, each stud needs an open, round well
  running from the lid of the cover down to a seat, wide enough for a nut driver or
  deep socket. Do not use captive hex pockets.
- The body panel behind the lamp is flat.

## Coordinate system

- X: across the lamp. Y: along the lamp, towards its pointed (top) end. Z: out from
  the body panel into the boot.
- Origin: the midpoint between the two lower studs, on the panel surface.
- The part is symmetric about the Y axis except for the cable slot.

## Dimensions

Status tells you how far to trust each number.

### Studs

| Item | Value | Status |
|---|---|---|
| Lower studs, centre to centre | 69 mm, at (-34.5, 0) and (+34.5, 0) | Measured, confirmed by test fit |
| Top stud | 190 mm above the lower pair, on the centreline: (0, 190) | Measured, confirmed by test fit |
| Stud thread diameter | 4.8 mm | Measured |
| Stud thread type | 10-32 UNF, nut 3/8" (9.5 mm) across flats | Assumed from the diameter; not confirmed |
| Thread showing past the existing nut | 21 mm | Measured |
| Height of existing nut plus washer | 6 mm | Estimated |
| Studs are square to the lamp back | yes | Seen in photos |

One lower stud also carries a P-clip that holds the wiring harness, under the
existing nut.

### Bulb holders (the things being protected)

| Item | Value | Status |
|---|---|---|
| Number of holders | 2, both on the centreline | Seen |
| Diameter at widest (rubber boot) | 32 mm | Measured |
| Centre to centre | 86 mm | Measured |
| Lower holder centre | about 60 mm above the lower studs | From a scan |
| Upper holder centre | about 146 mm above the lower studs | From a scan |
| Gap from lower stud line to near edge of lower holder | 37.9 mm | Measured (caliper) |
| Furthest protrusion from the panel | 56 mm | Measured |
| Lean | both holders lean towards the top end | Seen; angle not measured |
| Upper rubber boot | stops roughly 18 mm short of the top stud | Estimated from a photo |

Loose bullet connectors and wire loops hang beside and below the lower holder.

### Outline (plan view)

The cover's outline follows the lamp's flat back plate: full width for most of its
length, narrowing near the top, ending in a blunt flat top. It must not come to a
point.

Inside half-widths, measured from a photo of the first test template lying on the
lamp (scaled from the 69 mm stud spacing; expect a few millimetres of error):

| Height above lower studs (Y) | Inside half-width |
|---|---|
| -25 mm (bottom edge) to 88 mm | 45.5 mm |
| 132 mm | 41 mm |
| 155 mm | 37 mm |
| 177 mm | 31 mm |
| 200.5 mm (flat top edge) | 15 mm |

- Bottom edge: 25 mm below the lower studs, with 12 mm corner radii. The lamp plate
  itself extends about 50 mm below the studs, but there is a step in the boot panel
  down there, so the cover stops short. The room actually available is not measured.
- Top edge: flat, 10.5 mm above the top stud, corners rounded about 5 mm. This is
  about 6 mm above the lamp plate's own top edge, because the nut well around the
  top stud needs the room.
- Blend the sides smoothly between the listed points.
- Overall size comes out at about 95 mm wide, 230 mm long and 66 mm tall.

### Shell

| Item | Value |
|---|---|
| Inside depth (Z) over the bulb holders | 64 mm (56 mm protrusion plus 8 mm clearance) |
| Wall thickness | 2.0 mm |
| Lid thickness | 2.0 mm |
| Gap between wall rim and panel | 1.5 mm (for a foam strip; walls do not bear on the panel) |

- Domed sides: the walls curve inwards from the panel to the lid to save filament
  and avoid a hard edge. By the lid they have come in 14 mm. The curve stays nearly
  upright near the panel and turns in near the lid (superellipse, exponent 2.5).
- Lowered bottom end: below the lower bulb holder there are only wires, so the lid
  drops. It is at full height for Y above 40 mm, ramps down at 45 degrees, and is
  30 mm tall (outside) over the two lower studs. This leaves about 28 mm inside for
  the connectors.

### Nut wells (one per stud)

| Item | Value |
|---|---|
| Well inside diameter | 17 mm |
| Well wall | 1.6 mm |
| Nut seat height above the panel | 19 mm (leaves 8 mm of thread for washer and nut) |
| Column under the seat | 12 mm diameter, from 6 mm above the panel up to the seat, flaring at 45 degrees into the well |
| Stud hole through the column | 5.4 mm, slotted 3 mm along Y for tolerance |

- Each well is open at the lid surface. The two lower wells are about 11 mm deep
  (low end of the cover); the top well is about 47 mm deep.
- At the top stud, keep a solid full-height round boss around the well so the domed
  nose never cuts into it and leaves no thin spike.

### Vents

Six slots through the lid, between the two bulb holders:

- Each 3 mm wide, 20 mm long, running along Y, with rounded ends.
- Two groups of three, 6 mm pitch, 9 mm gap between the groups, symmetric about the
  centreline.
- Centred at Y = 115 mm.

### Cable slot

- In the bottom wall, open to the rim so the cover drops over the wiring without
  unplugging anything.
- 18 mm wide, 16 mm tall with a rounded top.
- Offset 15 mm from the centreline towards the side with the P-clip. This is the
  only handed feature; the mirrored part is for the other side of the car.

## Fit-test template

A 1.6 mm flat plate with:

- The cover's outside outline (inside outline grown by the wall thickness).
- The three slotted stud holes.
- A long window (42 mm wide, from Y = 40 to Y = 154, rounded ends) so it drops over
  both bulb holders.
- An 18 mm slit from the window to the bottom edge at the cable slot position, so
  it passes over the wiring.

## Printing

- Material: PETG or ASA (a boot gets hot; avoid PLA).
- Orientation: open side down, lid up.
- Supports: under the three columns (they start 6 mm above the bed) and under the
  flat parts of the lid inside. The 45 degree ramp and flares need none.
- Current reference model is about 108 cm3.

## What has and hasn't been checked

- Checked on the lamp: the first flat template dropped onto all three studs
  correctly, so the stud positions are confirmed.
- Not yet checked: the revised outline (the first template was too narrow higher up
  and came to a point; the outline above is the correction and has not been
  re-printed).
- Not yet checked: any full cover print. In particular the clearance around the
  leaning upper bulb holder near the top stud, the 28 mm of room at the lowered end,
  nut-driver fit in the wells, and the room available on the boot panel around and
  below the outline.

## Acceptance checks

1. The model is a single closed solid with no thin slivers or spikes.
2. Stud holes are at (-34.5, 0), (+34.5, 0) and (0, 190).
3. A 32 mm cylinder leaning towards +Y from each holder position, 56 mm tall, fits
   inside the cavity with clearance.
4. A 16 mm rod can reach each nut seat straight down its well.
5. The outline has a flat top and matches the half-width table.
6. Mirrored versions of cover and template are exported.
