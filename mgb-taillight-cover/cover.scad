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
wall     = 2.4;
lid_t    = 2.4;
chamfer  = 5;    // softened outer edge so luggage slides off
rim_gap  = 1.5;  // walls stop this far short of the panel (foam strip / uneven panel)

/* [Stud nut wells] */
well_d       = 17;  // inside diameter: 3/8" AF deep socket (~13.5 OD) + slot travel
well_wall    = 2;
thread_above = 8;   // thread left showing in the well for washer + nut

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

module shell() {
    ztop = depth + lid_t;
    difference() {
        hull() {
            translate([0,0,rim_gap]) linear_extrude(ztop-chamfer-rim_gap) outline(wall);
            translate([0,0,ztop-0.01]) linear_extrude(0.01) outline(wall-chamfer);
        }
        hull() {
            translate([0,0,-1]) linear_extrude(depth-chamfer+1) outline(0);
            translate([0,0,depth-0.01]) linear_extrude(0.01) outline(-chamfer);
        }
        // harness slot in bottom wall
        translate([notch_x-notch_w/2, y0-wall-1, -1]) cube([notch_w, wall+2, notch_h+1]);
        translate([notch_x, y0+1, notch_h]) rotate([90,0,0]) cylinder(d=notch_w, h=wall+2);
    }
}

// stud post: column that sits on the existing nut, with a nut well down from the lid
module post(p) {
    translate([p[0], p[1], standoff])
        cylinder(d=well_d+2*well_wall, h=depth+lid_t-standoff-0.01);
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
                linear_extrude(depth+lid_t) outline(wall);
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
