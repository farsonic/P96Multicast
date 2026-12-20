// MGB rear lamp (Lucas L.676) boot-side protective cover
//
// Sits over the three lamp studs inside the boot, on top of the existing lamp nuts,
// and is held by a second nut on each stud:
// all three studs are inside the cover; each nut goes down a well in the lid and
// is tightened with a deep socket / nut driver.
// The outline follows the lamp's own profile: widest at the bottom, tapering all
// the way up to a point.
//
// part = "template" gives a thin flat plate with the same outline and stud holes
// for a quick fit test on the car before printing the full cover.
//
// Coordinates: X across, Y up, Z out from the boot panel.
// Origin = midpoint between the two lower studs, at the panel surface.
// Dimensions: owner's measurements where marked, otherwise from a 600 dpi flatbed
// scan of the lamp back (lamp is bent, so values are normalised to be symmetric).

part = "cover";            // "cover" or "template"
mirror_for_other_side = false;

/* [Studs] */
stud_pair_spacing = 69;   // centre-to-centre of the two lower studs (measured)
top_stud_y        = 190;  // height of the upper stud above the lower pair (measured ~19 cm)
stud_hole_d       = 5.4;  // clearance for 4.8 mm (10-32 UNF) stud (measured)
stud_slot         = 3;    // extra slot length for tolerance
standoff          = 6;    // height of existing nut + washer (+ P-clip) the cover sits on
stud_spare        = 21;   // thread showing past the existing nut (measured)

/* [Cavity] */
cavity_w    = 90;   // inside width at the bottom (lamp back plate is ~90 wide)
below_studs = 25;   // how far the cover extends below the lower studs (lamp plate: ~50)
apex_past   = 16;   // inside point of the cover sits this far above the top stud
taper_exp   = 4;    // taper fullness: higher = fuller sides, blunter point
depth      = 64;   // inside depth: 56 mm measured protrusion + 8 mm clearance
corner_r   = 12;
// for reference: bulb holders are 32 dia, centred 60 and 146 above the lower studs,
// leaning towards the pointed end

/* [Shell] */
wall     = 2.0;
lid_t    = 2.0;
// the sides curve inwards towards the lid (domed), which saves material and
// leaves no hard edge for luggage to catch on
dome_inset = 22;   // how far the sides have come in by the time they reach the lid (0 = straight box)
dome_exp   = 2.5;  // curve shape: 2 = elliptical, higher = stays upright longer
rim_gap  = 1.5;  // walls stop this far short of the panel (foam strip / uneven panel)

/* [Stud nut wells] */
well_d       = 17;  // inside diameter: 3/8" AF deep socket (~13.5 OD) + slot travel
well_wall    = 1.6;
column_d     = 12;  // slim column under the well that bears on the existing nut
thread_above = 8;   // thread left showing in the well for washer + nut

/* [Lowered bottom end] */
// below the lower bulb holder there are only wires, so the lid ramps down there
low_depth  = 30;   // outside height of the lowered end (0 or >= depth to disable)
ramp_top_y = 40;   // full height above this point (lower holder base starts ~47)

/* [Vents in the lid] */
vents        = true;
vent_w       = 3;     // slot width (narrow enough to keep luggage out)
vent_len     = 20;
vent_pitch   = 6;
vent_n       = 3;     // slots per group; two groups, one each side of centre
vent_gap     = 9;     // gap between the two groups
vent_y       = 115;   // centre of the slots above the lower studs (between the bulbs)

/* [Harness slot, bottom wall] */
notch_x = -15;  // slot centre, sideways from the midpoint of the lower studs
notch_w = 18;
notch_h = 16;

$fn = 64;

y0     = -below_studs;             // inner bottom edge
y_apex = top_stud_y + apex_past;   // inner point
well_floor = standoff + stud_spare - thread_above;   // top surface the nut clamps on

// inner outline: lamp profile, tapering from the bottom corners to a point
function hw(y) = cavity_w/2 * (1 - pow((y-y0)/(y_apex-y0), taper_exp));
module outline(grow=0) {
    n = 60;
    right = [for (i=[0:n]) let(y = y0+corner_r + (y_apex-y0-corner_r)*i/n) [hw(y), y]];
    left  = [for (i=[n:-1:0]) let(y = y0+corner_r + (y_apex-y0-corner_r)*i/n) [-hw(y), y]];
    offset(r=grow) union() {
        polygon(concat(right, left));
        hull() for (x=[-1,1]) translate([x*(hw(y0+corner_r)-corner_r), y0+corner_r]) circle(corner_r);
    }
}

studs = [[-stud_pair_spacing/2, 0], [stud_pair_spacing/2, 0], [0, top_stud_y]];

// domed body: stack of outline slices that shrink towards the top
function inset(t) = dome_inset * (1 - pow(1 - pow(t, dome_exp), 1/dome_exp));
module body(grow, zb, zt) {
    n = 24;
    for (i=[0:n-1]) hull() for (j=[i, i+1]) {
        t = j/n;
        translate([0, 0, zb + (zt-zb)*t - (j==n ? 0.01 : 0)])
            linear_extrude(0.01) outline(grow - inset(t));
    }
}

// height envelope: full depth at the top, 45 degree ramp down to low_depth at the bottom
module envelope(shrink=0) {
    zt = depth + lid_t;
    zl = (low_depth > 0 && low_depth < zt) ? low_depth : zt;
    rotate([90,0,90]) linear_extrude(300, center=true) offset(delta=-shrink)
        polygon([[-200,-50], [400,-50], [400,zt], [ramp_top_y,zt],
                 [ramp_top_y-(zt-zl),zl], [-200,zl]]);
}
module outer() { intersection() { body(wall, rim_gap, depth+lid_t); envelope(0); } }
module inner() { intersection() { body(0, -1, depth); envelope(lid_t); } }

module shell() {
    difference() {
        outer();
        inner();
        // vent slots
        if (vents) for (sx=[-1,1], i=[0:vent_n-1])
            translate([sx*(vent_gap/2 + vent_w/2 + i*vent_pitch), vent_y, depth-12])
                hull() for (dy=[-1,1]) translate([0, dy*(vent_len-vent_w)/2, 0])
                    cylinder(d=vent_w, h=30, $fn=16);
        // harness slot in bottom wall
        translate([notch_x-notch_w/2, y0-wall-1, -1]) cube([notch_w, wall+2, notch_h+1]);
        translate([notch_x, y0+1, notch_h]) rotate([90,0,0]) cylinder(d=notch_w, h=wall+2);
    }
}

// stud post: column that sits on the existing nut, with a nut well down from the lid
module post(p) {
    od = well_d + 2*well_wall;
    flare = (od - column_d)/2;              // 45 degree flare from column to well tube
    translate([p[0], p[1], standoff]) {
        cylinder(d=column_d, h=well_floor-standoff);
        translate([0,0,well_floor-standoff-flare]) cylinder(d1=column_d, d2=od, h=flare);
        translate([0,0,well_floor-standoff]) cylinder(d=od, h=depth+lid_t-well_floor-0.01);
    }
}
module post_cuts(p) {
    hull() for (d=[-stud_slot/2, stud_slot/2])
        translate([p[0], p[1]+d, standoff-1]) cylinder(d=stud_hole_d, h=well_floor-standoff+2);
    translate([p[0], p[1], well_floor]) cylinder(d=well_d, h=depth+lid_t);
}

module cover() {
    difference() {
        union() {
            shell();
            intersection() {
                union() for (p=studs) post(p);
                outer();
            }
        }
        for (p=studs) post_cuts(p);
    }
}

// flat fit-test plate: cover footprint, stud slots, and an open window so it
// drops over the bulb holders and wiring
module template(t=1.6) {
    linear_extrude(t) difference() {
        outline(wall);
        for (p=studs) hull() for (d=[-stud_slot/2, stud_slot/2])
            translate([p[0], p[1]+d]) circle(d=stud_hole_d);
        hull() for (y=[40, top_stud_y-36]) translate([0,y]) circle(d=42);
        hull() { translate([0,40]) circle(d=notch_w); translate([notch_x, y0-wall-5]) circle(d=notch_w); }
    }
}

mirror([mirror_for_other_side ? 1 : 0, 0, 0])
    if (part == "template") template(); else cover();
