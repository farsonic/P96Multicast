// MGB rear lamp (Lucas L.676) boot-side protective cover
// Sits over the three lamp studs inside the boot, on top of the existing nuts,
// held by a second nut on each stud.
// Coordinates: X across, Y up, Z out from the boot panel.
// Origin = midpoint between the two lower studs, at the panel surface.
// Dimensions: owner's measurements where marked, otherwise taken from a 600 dpi
// flatbed scan of the lamp back (lamp is bent, so values are normalised to be
// symmetric about the centreline). Symmetric, so one part fits both sides.

/* [Studs] */
stud_pair_spacing = 69;   // centre-to-centre of the two lower studs (measured)
top_stud_y        = 190;  // height of the upper stud above the lower pair (measured ~19 cm)
top_stud_x        = 0;    // sideways offset of the upper stud from centre
stud_hole_d       = 5.4;  // clearance for 4.8 mm (3/16") stud (measured)
stud_slot         = 3;    // extra slot length for tolerance
standoff          = 6;    // height of existing nut + washer (+ P-clip) the ear sits on

/* [Cavity] */
cavity_w        = 90;   // inside width at the bottom (lamp back plate is ~90 wide)
cavity_top_w    = 60;   // inside width of the rounded top (tapers like the lamp)
cavity_x_offset = 0;    // sideways shift of the cavity
// for reference: bulb holders are 32 dia, centred 60 and 146 above the lower studs
stud_gap        = 13;   // gap between stud centres and the box wall (spanner room)
depth           = 64;   // inside depth: 56 mm measured protrusion + 8 mm clearance
corner_r        = 14;
// The bulb holders lean ~28 deg towards the top of the lamp, so the upper holder's
// rubber boot overhangs the top stud. The top of the cover steps out over the stud
// above this height to make room for it.
bulge_z0        = 25;   // height above the panel where the top starts leaning out
bulge           = 30;   // how far the top leans out past the top stud (45 deg ramp)

/* [Shell] */
wall     = 2.4;
lid_t    = 2.4;
chamfer  = 6;    // softened outer edge so luggage slides off
rim_gap  = 1.5;  // walls stop this far short of the panel (foam strip / uneven panel)
ear_t    = 4;
ear_r    = 10;

/* [Harness notch] */
// slot in the bottom wall, open to the rim so the cover drops over the wiring
notch_x = 0;    // slot centre, sideways from the midpoint of the lower studs
notch_w = 18;
notch_h = 16;

/* [Other] */
mirror_for_other_side = false;
$fn = 64;

y0 = stud_gap;                    // inner bottom edge
y1 = top_stud_y - stud_gap;       // inner top edge
x0 = cavity_x_offset - cavity_w/2;
x1 = cavity_x_offset + cavity_w/2;

module outline(grow=0) {
    offset(r=grow) hull() {
        for (x=[x0+corner_r, x1-corner_r]) translate([x, y0+corner_r]) circle(corner_r);
        translate([cavity_x_offset, y1-cavity_top_w/2]) circle(d=cavity_top_w);
    }
}

yc = y1 - cavity_top_w/2;         // centre of the rounded top

module stadium(grow=0) {
    hull() for (dy=[0, bulge]) translate([cavity_x_offset, yc+dy]) circle(d=cavity_top_w+2*grow);
}

// body volume: main prism plus the leaning top, with a chamfered lid edge.
// grow = sideways growth, zb = bottom z, zt = top z, zs = z where the lean starts
module body(grow, zb, zt, zs, ch) {
    // main prism
    hull() {
        translate([0,0,zb]) linear_extrude(zt-ch-zb) outline(grow);
        translate([0,0,zt-0.01]) linear_extrude(0.01) outline(grow-ch);
    }
    // leaning top
    hull() {
        translate([cavity_x_offset, yc, zs]) cylinder(d=cavity_top_w+2*grow, h=0.01);
        translate([0,0,zs+bulge]) linear_extrude(zt-ch-zs-bulge) stadium(grow);
        translate([0,0,zt-0.01]) linear_extrude(0.01) offset(delta=-ch) stadium(grow);
    }
}

module shell() {
    difference() {
        body(wall, rim_gap, depth+lid_t, bulge_z0-wall, chamfer);
        body(0, -1, depth, bulge_z0, chamfer);
        // harness slot in bottom wall
        translate([notch_x-notch_w/2, y0-wall-1, -1]) cube([notch_w, wall+2, notch_h+1]);
        translate([notch_x, y0+1, notch_h]) rotate([90,0,0]) cylinder(d=notch_w, h=wall+2);
    }
}

// ear: plate at stud, gusseted back to the wall. dir = +1 wall is above stud, -1 below
module ear(sx, sy, dir, zmax=1000) {
    wy = dir > 0 ? y0 - wall : y1 + wall;   // outer wall face
    reach = min(abs(wy - sy) + ear_r, zmax - standoff - ear_t);
    difference() {
        hull() {
            translate([sx, sy, standoff]) cylinder(r=ear_r, h=ear_t);
            translate([sx-ear_r, wy - (dir>0?0:0.1), standoff]) cube([2*ear_r, 0.1, ear_t + reach]);
        }
        // stud slot
        hull() for (d=[-stud_slot/2, stud_slot/2])
            translate([sx, sy+d, standoff-1]) cylinder(d=stud_hole_d, h=ear_t+2);
        // nut / socket clearance above the ear
        translate([sx, sy, standoff+ear_t]) cylinder(d=17, h=min(reach+10, zmax-standoff-ear_t));
        translate([sx-8.5, sy - (dir>0?20:0), standoff+ear_t]) cube([17, 20, min(reach+10, zmax-standoff-ear_t)]);
    }
}

module cover() {
    shell();
    ear(-stud_pair_spacing/2, 0, 1);
    ear( stud_pair_spacing/2, 0, 1);
    ear(top_stud_x, top_stud_y, -1, bulge_z0-wall);
}

if (mirror_for_other_side) mirror([1,0,0]) cover(); else cover();
