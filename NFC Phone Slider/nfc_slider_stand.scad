// =====================================================================
//  NFC 3-position slider phone stand  -  LANDSCAPE  (Pixel 6a default)
//
//  Three printable parts:
//    1. cradle  - landscape cradle: phone rests on a bottom ledge, leans
//                 back on a plate, and butts against a left end stop so
//                 the antenna is always in the same place. A channel in
//                 the plate runs left-right directly behind the antenna.
//    2. slider  - PRINTED IN PLACE inside the cradle (one part). Its edges are
//                 a shallow hexagon running in matching grooves, so it can't
//                 come out of the front or back or twist. Every gap is
//                 vertical or at 45 deg, so nothing prints in mid-air.
//                 Bar with two 25 mm NFC tags (ON / OFF)
//                 in threaded pockets, each closed by a coin-screw cap, and
//                 an empty zone between them. A thumb tab
//                 rises above the top edge of the phone. ON and OFF are
//                 momentary: slide to a hard end stop and let go; two rubber
//                 bands (pins on the cradle, peg on the slider) pull it back
//                 to center, so no tag is ever left on the antenna.
//    3. stand   - desk base holding the cradle tilted back.
//    4. cap     - coin-slot screw cap (print 2). Unscrew with a coin to
//                 swap a tag; the cap sits flush with the slider face.
//
//  Phone orientation: screen facing you, phone TOP (camera end) on the
//  LEFT, buttons on the top edge, USB-C on the right end (low end stop leaves the port clear).
//
//  The channel is open toward the phone, so only the cap (cap_h) plus
//  ~0.65 mm of air separates each tag from the phone back.
//
//  Render one part:  openscad -D 'part="slider"' -o slider.stl nfc_slider_stand.scad
//
//  Cradle coordinates: X = along the phone's length (+X = right, seen from
//  the front), Y = up (0 = bottom edge of the phone), Z = 0 is the
//  cradle back (on the print bed), +Z points toward the phone/screen.
// =====================================================================

part = "print";   // "cradle" (with its slider) | "slider" | "cap" | "stand" | "oontz"
                     // | "oontz_bar" | "wall" | "assembly"
                     // | "print" (plate 1: cradle with slider, caps, desk stand)
                     // | "print_oontz" (plate 2: two OontZ speaker brackets + two crossbars)
                     // | "wall_frame" | "print_wall" (plate 3: wall mount + front frame)
                     // | "wall_check", "frame_check" (must render EMPTY: wall mount /
                     //   front frame vs the cradle, phone and everything that moves)
                     // | "fit_check" (must render EMPTY: wall mount vs front frame)
                     // | "swing_check" (must render EMPTY: the frame swinging open on its hinge)
                     // | "knob" (thumb knob for the frame, print 2)
stand_type = "wall"; // assembly preview: "desk" stand, "oontz" speaker brackets or "wall" mount

/* ---------------- Print layout ("print" mode) ---------------- */
bed_x   = 256;       // build plate size (Bambu A1 / P1 / X1 = 256 x 256)
bed_y   = 256;
bed_gap = 8;         // spacing between parts
slider_pos = 0;      // assembly preview: -1 = OFF, 0 = neutral, 1 = ON
section_x  = 0;      // part="section": where to slice the cradle (X, mm from its center)
swing_angles = [1, 2, 3, 4, 5, 6, 8, 10, 13, 16, 20, 25, 30, 40, 50, 60, 75, 90, 105, 120, 135, 150, 165, 180, 190];

/* ---------------- Phone ---------------- */
// Bare Pixel 6a: 152.2 x 71.8 x 8.9 mm. With a case, MEASURE the phone in
// its case and enter those numbers instead.
phone_l   = 152.2;
phone_w   = 71.8;
phone_t   = 8.9;
phone_cl  = 0.6;

// NFC antenna center, measured on the BACK of the phone (see README):
//   nfc_from_top    = distance down from the phone's top (camera) edge
//   nfc_side_offset = sideways offset from the phone's long centerline;
//                     positive = toward the button side (up, in landscape)
// The Pixel 6a antenna is in the upper-center of the back, just below the
// camera bar. 50 is a starting point: CALIBRATE IT, it matters most.
nfc_from_top    = 50;
nfc_side_offset = 0;

/* ---------------- Tags (coin-screw caps) ---------------- */
tag_d    = 25;
tag_t    = 1.0;      // measure your tags
tag_cl   = 0.2;
tag_floor= 4.45;     // slider plastic behind the tag (the slider is the full
                     // plate depth: it prints on the bed inside the cradle)

// Coin-screw cap. The thread is a twisted off-center circle: a rounded,
// single-start thread that prints cleanly at 0.2 mm layers.
cap_h      = 2.0;    // cap thickness = plastic between tag and phone
thr_pitch  = 1.5;
thr_e      = 0.4;    // thread depth = 2 * thr_e
thr_cl     = 0.25;   // radial clearance; raise if the cap binds
coin_w     = 2.0;    // slot width (US quarter 1.75, nickel 1.95 mm)
coin_d     = 1.0;    // slot depth

// Slider travel between stops = how far a tag moves off the antenna. It
// must be far enough that the parked tag no longer reads (see README).
stop_pitch = 40;

/* ---------------- Structure ---------------- */
wall      = 2.6;
lip       = 0;       // overhang over the phone's front (screen) edge. Keep 0:
                     // with end stops on both sides the phone drops in from
                     // the front, and any overhang blocks it. The stand's
                     // tilt keeps the phone leaning back against the plate.
lip_t     = 2.0;     // bottom fence rises this far past the screen face
stop_h    = 18;      // height of the end stops (below the channel and the USB-C plug)
above_extra = 0;     // extra plate above the phone (the strip is sized to the
                     // minimum that fits the label row and the band row)

floor_t  = 0;        // no channel floor: the slider prints on the bed in its channel
slider_h = tag_floor + tag_t + tag_cl + cap_h;
slider_w = 35;       // slider width at its widest (the middle of its hexagonal edges)
hex_c    = 2;        // 45 deg chamfer on each slider edge, front and back: the
                     // grooves overlap it, which holds the slider in
slide_cl = 0.4;      // print-in-place clearance all round (raise to 0.5 if it fuses)
slide_zc = 0;
// Rail: the channel's upper wall continues behind the stem across the slot,
// so the slider is boxed in on both edges along its whole length and the
// bands can't twist it. The stem bridges over the rail.
rail_w   = 5;        // rail width (up the plate)
rail_h   = 3.5;      // rail height from the cradle back
rail_gap = 0.5;      // clearance between the rail top and the stem bridge
print_back = 6;      // the slider prints this far short of ON, so the stem isn't
                     // printed against the slot's end wall (that face fused at 0.4)
recess   = 0.4;      // slider face sits this far below the plate face
end_len  = 6;        // slider length past each tag pocket
mast_w   = 10;       // stem joining the slider to the thumb tab (hook version
                     // adds the notch depth on each side, so the notches
                     // still leave this much plastic)
tab_w    = 20;
tab_h    = 10;
tab_fwd  = 3;        // tab sticks out this far in front of the screen

// Return-to-center rubber bands. Each band loops around an end anchor on
// the cradle and the anchor on the slider's stem, and is just taut at
// center: sliding one way stretches the far band, which pulls it back.
band_anchor = "hook"; // only "hook" is maintained now; "pin" is kept but no longer updated
                     // "pin"  = round posts with a cone head
                     // "hook" = integral hooks, nothing sticks out: a barbed
                     //          slot cut into the cradle's top edge near each
                     //          end, and a notch in each side of the slider's
                     //          stem. Each band wraps the plate from its slot
                     //          to the stem (one strand in front, one behind).
band_flat = 72;      // MEASURE: your band lying flat, end to end (half its loop)
band_r    = 3;       // pin / peg waist radius (6 mm posts: they print upright,
                     // so bending loads go across the layer lines)
band_zone = 4;       // waist height (room for both bands on the peg)
band_head = 1.2;     // 45 deg cone head that keeps the band on
hook_gap   = 2.4;    // slot / notch width (band thickness + clearance)
hook_depth = 5;      // how far the cradle slot reaches down from the top edge
hook_slant = 20;     // slot leans INBOARD as it goes down (deg): a barb. The
                     // band's pull toward the center drives it deeper into
                     // the slot, and the slot opens upward so gravity helps.
mast_notch = 1.5;    // depth of the notches in the sides of the slider's stem

label_h   = 4;       // OFF / ON label row between the phone and the band line

// Stand
tilt      = 68;      // degrees from horizontal
stand_w   = 110;     // across the phone (X)
stand_d   = 85;      // footprint depth
lift      = 8;       // cradle's bottom-back corner height above the desk
corner_u  = 24;      // and its distance back from the stand's front
base_t    = 6;
stand_cl  = 0.4;
relief    = 0.8;     // groove in the stands behind the slider, so it slides free

// OontZ Angle 3 travel stand: the cradle leans against the speaker's plain
// back face (the stereo drivers are on the other sloped face and the bass
// radiator fires down from the bottom face; the controls are on one end).
// Two thin brackets do the work: a skin down that face for the cradle to
// rest on, a hook over the rounded top ridge, and a foot on the table that
// seats the cradle's bottom ledge. Keep them clear of the controls end.
// MEASURE your speaker: these defaults are from retail listings.
oontz_base = 71;     // width of the bottom face, edge to edge
oontz_h    = 66;     // height, table to the top ridge
oontz_r    = 8;      // corner radius of the triangular profile
oontz_l    = 135;    // length (preview only)
clip_t     = 3;      // bracket skin thickness between speaker and cradle
clip_w     = 20;     // bracket width along the speaker
clip_cl    = 0.5;    // clearance between bracket and speaker
hook_lip   = 6;      // hook wraps all the way over the ridge and this far (mm) down
                     // the driver face, so the bracket can't lift off
foot_t     = 5;      // plastic under the cradle's bottom-back corner: the neck where
                     // the foot joins the skin, so keep it thick (stiffness ~ t^3)
// The speaker's bottom isn't flat, so it sits on the brackets, not the table:
// each bracket has a base with a pad under each bottom edge of the speaker,
// and two crossbars join the brackets into one rigid frame.
oontz_lift = 10;     // speaker bottom sits this high on the bracket pads
pad_w      = 18;     // pad length under each bottom edge (the middle stays open)
strap_t    = 3;      // ground strap joining the two pads
bar_w      = 8;      // crossbar tenon section (fits through the brackets)
bar_h      = 5;
bar_mid    = 12;     // crossbar width between the brackets (shoulders set the spacing)
bar_cl     = 0.1;    // tenon clearance per side (snug; a drop of glue makes it permanent)

// Wall mount, two parts:
//  - the MOUNT, an open frame screwed flat to the wall. It holds the cradle
//    upright, a little way off the wall, and touches the cradle's back only
//    where nothing moves: a strip along the bottom (below the slider
//    channel) and two pads at the top corners (beside the stem's travel,
//    below the band strands). Everything in front of the cradle is open, so
//    the cradle (with the phone in it) goes straight in from the front.
//  - the FRONT FRAME, hinged to the mount along the bottom and held shut at
//    the top corners by two thumb screws. Upright, nothing else would hold
//    the phone: its lip covers the edge of the screen all the way round, and
//    it sits in front of the cradle's bottom ledge, end stops and top
//    corners, so neither the phone nor the cradle can come out while it's
//    shut. Undo the two knobs and it swings down and hangs from the hinge.
wall_tilt    = 90;   // cradle angle from horizontal: 90 = upright, flush to the wall
wall_gap     = 9;    // wall surface to the cradle back (at the tab's top, if tilted)
wall_plate_t = 5;    // plate against the wall
wall_foot    = 8;    // plastic under the cradle's bottom-back corner (the hinge fits below the seat)
wall_cheek_t = 9;    // end cheeks and arms past each end of the cradle (the arms take the nuts)
wall_cheek_y = 14;   // cheek height up the cradle (below the channel and the USB-C plug)
screw_d      = 4.5;  // wall screw clearance hole (#8 / 4 mm wood screw)
screw_head   = 8.5;  // countersink diameter (90 deg)
screw_x      = 30;   // screws at +/- this X
fr_overlap   = 3;    // front frame: how far its lip covers the screen's edge, all round
fr_skin      = 3;    // its thickness in front of the cradle's bottom ledge (thinnest spot)
fr_chamfer   = 3;    // 45 deg chamfer round the window (the lip is this much thinner at its tip)
fr_r         = 6;    // window corner radius
hinge_r      = 4;    // hinge barrel radius
hinge_flat   = 0.5;  // barrel flattened this much at the bottom and front (the parts print on those faces)
hinge_n      = 7;    // knuckles (odd: the mount has both end ones)
hinge_gap    = 0.5;  // between knuckles
hinge_pin    = 2.1;  // pin hole, for a length of 1.75 mm filament (blind at the left end)
fr_hole      = 3.6;  // thumb screw clearance hole in the frame
w_hole       = 3.4;  //   and in the mount arm, in front of the nut
nut_af       = 5.5;  // M3 nut across flats
nut_h        = 2.4;  //   and thickness
nut_cl       = 0.3;  //   clearance in its pockets
nut_wall     = 2.5;  // mount plastic between the frame and the nut
knob_d       = 14;   // thumb knob: diameter
knob_h       = 8;    //   height
knob_screw   = 16;   // M3 socket head screw length (under the head)
scr_head_d   = 5.5;  //   head diameter
scr_head_h   = 3;    //   head height
wall_open    = 0;    // assembly preview: front frame swung open this many degrees (0 = shut)

$fn = 64;
eps = 0.01;

/* ---------------- Derived ---------------- */
pl = phone_l + 2*phone_cl;
pw = phone_w + 2*phone_cl;
pt = phone_t + phone_cl;

nfc_x = -phone_l/2 + nfc_from_top;          // phone top is at -X
nfc_y = phone_cl + phone_w/2 + nfc_side_offset;

slider_len = 2*stop_pitch + tag_d + 2*end_len;
pocket_d   = tag_d + 2*tag_cl + 0.4;
bore_z     = tag_floor + tag_t + tag_cl;               // thread starts here
cap_r      = pocket_d/2 + thr_e + 0.2;                 // male thread mean radius
bore_od    = 2*(cap_r + thr_e + thr_cl);
plate_t    = floor_t + slide_zc + slider_h + recess;
cradle_l   = pl + 2*wall;
is_hook    = band_anchor == "hook";
head_hx    = band_r + band_head;                       // pin head half-width
head_hy    = band_r + band_head;
band_drop  = is_hook ? hook_depth : head_hy + 1.2;      // band line below the top edge
lab_gap   = is_hook ? hook_gap/2 + 0.8 : head_hy + 0.5; // label row to band line
// strip above the phone: clearance + label row + band clearance + band row
plate_top  = pw + 0.5 + label_h + lab_gap + band_drop + above_extra;
cradle_h   = plate_t + pt + lip_t;
chan_hw    = slider_w/2 + slide_cl;                    // channel half-width
stem_w     = band_anchor == "hook" ? mast_w + 2*mast_notch : mast_w;
notch_hl   = stop_pitch + stem_w/2 + slide_cl;         // mast slot half-length
ch_a       = slider_w/2 - hex_c + slide_cl*sqrt(2);  // channel opening half-width, front and back
ch_z1      = chan_hw - ch_a;                          // depth of the channel's 45 deg faces
chan_end   = nfc_x + stop_pitch + slider_len/2 + 1;   // channel's closed right end (open left)
ry0        = nfc_y + chan_hw;                          // rail, cradle Y (bottom edge)
ry1        = ry0 + rail_w;                             //       and top edge
mast_x     = -nfc_x;   // mast offset on the slider, so the slot is centered on the cradle

band_y     = plate_top - band_drop;                    // band line (cradle Y)
corner_cut = is_hook ? 3 : 10;                         // top-corner rounding (cube size)
corner_leg = corner_cut/sqrt(2);                       // how far it eats into each edge
// hook: the slot meets the top edge as far out as the corner allows, then
// leans inboard down to its bottom (where the band sits)
hook_top_x = cradle_l/2 - corner_leg - 1 - (hook_gap + 2)/2;
band_pin_x = is_hook ? hook_top_x - hook_depth*tan(hook_slant)
                     : cradle_l/2 - 11;                // anchors at +/- this X
band_z0    = plate_t + 0.6;                            // pin seat bottom (cradle Z)
// Band loop length with the slider anchor d mm from a cradle anchor.
//   pin:  loop around two round posts            = 2d + post circumference
//   hook: loop around the plate (slot -> stem)   = 2d' + plate + stem thickness,
//         where d' runs to the bottom of the stem's notch
function band_loop(d) = is_hook ? 2*(d - (stem_w/2 - mast_notch)) + plate_t + slider_h
                                : 2*d + 2*PI*band_r;
lab_y0    = pw + 0.5;                                 // label row: just above the phone
lab_y1    = lab_y0 + label_h;
lab_ym    = (lab_y0 + lab_y1)/2;
lab_px    = notch_hl + 8;                             // label X
band_c     = 2*band_flat;                             // band's relaxed loop
band_ctr   = band_loop(band_pin_x)/band_c - 1;               // stretch at center
band_max   = band_loop(band_pin_x + stop_pitch)/band_c - 1;  // at full travel

echo(str("plate ", plate_t, " | cradle ", cradle_l, " x ", plate_top + wall, " x ", cradle_h,
         " | slider ", slider_len, " x ", slider_w, " x ", slider_h,
         " | antenna at X=", nfc_x, " Y=", nfc_y,
         " | cap bore OD ", bore_od, " (side wall ", (slider_w - bore_od)/2, ")"));
echo(str("BANDS (", band_anchor, "): stretch ", round(band_ctr*100), "% at center, ", round(band_max*100),
         "% at full travel | ideal band_flat ", round(band_loop(band_pin_x)/2/1.10), "-",
         round(band_loop(band_pin_x)/2/1.03), " mm"));
assert(band_ctr >= 0, "band_flat too long: band would be slack at center; use a shorter band");
assert(band_max <= 1.0, "band_flat too short: band would stretch past 100% at full travel");
assert((slider_w - bore_od)/2 >= 1.2, "slider too narrow for the cap thread; widen slider_w");
assert(cap_r - thr_e > pocket_d/2, "cap thread minor diameter must clear the tag pocket");
assert(band_anchor == "pin" || band_anchor == "hook", "band_anchor must be \"pin\" or \"hook\"");
assert(is_hook || band_y + head_hy < plate_top - 1, "band pins run off the top of the plate; raise `above_extra`");
assert(is_hook || (cradle_l/2 - band_pin_x - head_hx) + (plate_top - band_y - head_hy) > 7.5,
       "band pin clips the cradle's rounded corner; lower band_pin_x");
assert(!is_hook || band_pin_x - hook_gap > notch_hl + 5, "hook slot too close to the slider slot");
assert(!is_hook || stem_w - 2*mast_notch >= 6, "stem notches leave too little plastic; widen mast_w");
assert(chan_end < cradle_l/2 - 4, "no solid right end left past the channel; shorten stop_pitch");
assert(slider_w - 2*hex_c >= bore_od + 1.5, "slider front too narrow for the cap bores; widen slider_w");
assert(slider_h >= 2*hex_c + 2, "slider too thin for its chamfers; lower hex_c");
assert(rail_h >= hex_c + 1, "rail must rise past the slider's back chamfer");
assert(slider_h - rail_h - rail_gap >= 2.5, "stem bridge over the rail is too thin; lower rail_h");
assert(nfc_y + chan_hw + 3 < pw, "channel runs past the top of the phone");
assert(stop_h < phone_cl + phone_w/2 - 7, "right end stop would block the USB-C plug; lower stop_h");
assert(nfc_y - chan_hw > stop_h, "end stop would block the channel; lower stop_h");
assert(print_back > 2 && print_back < stop_pitch, "print_back should leave a clear gap at the ON stop");
assert(nfc_x + stop_pitch - print_back - slider_len/2 > -cradle_l/2 + wall + 3,
       "print_back too big: the slider would print under the left end wall");

/* =====================================================================
   CRADLE  (print back-face down with the slider inside; no supports)
   ===================================================================== */
module cradle() {     // the printed part: cradle with its slider, printed near ON
    cradle_body();        // so the left end wall prints over an empty channel, and
                          // print_back short of the stop so the stem has room all round
    translate([nfc_x + stop_pitch - print_back, nfc_y, 0]) slider();
}

// The channel's cross-section (cradle Y, Z): the slider's hexagonal section
// grown by slide_cl, open through the back (the slider prints on the bed) and
// to the front (tags and caps).
module channel_section() {
    a = ch_a; b = chan_hw; y = nfc_y;
    polygon([[y - a, -1], [y + a, -1], [y + a, 0], [y + b, ch_z1], [y + b, slider_h - ch_z1],
             [y + a, slider_h], [y + a, plate_t + 1], [y - a, plate_t + 1], [y - a, slider_h],
             [y - b, slider_h - ch_z1], [y - b, ch_z1], [y - a, 0]]);
}

module cradle_body() {
    difference() {
        union() {
            translate([-cradle_l/2, -wall, 0]) cube([cradle_l, plate_top + wall, plate_t]);
            // bottom ledge (its front fence keeps the phone's bottom edge on it)
            translate([-cradle_l/2, -wall, 0]) cube([cradle_l, wall, cradle_h]);
            if (lip > 0)
                translate([-cradle_l/2, -eps, cradle_h - lip_t]) cube([cradle_l, lip + eps, lip_t]);
            // end stops: the left one locates the phone so the antenna lines
            // up, and runs the full height of the phone: in front of the
            // channel it ties the plate above the channel to the plate below
            // (the slider passes behind it at OFF). The right one keeps the
            // phone from sliding out and stays low to clear the USB-C port.
            translate([-cradle_l/2, -wall, 0]) cube([wall, pw + 0.5 + wall, plate_t + pt]);
            translate([cradle_l/2 - wall, -wall, 0]) cube([wall, stop_h + wall, plate_t + pt]);
            // rubber-band pins (the hook version cuts slots instead, below)
            if (!is_hook) for (s = [-1, 1]) translate([s*band_pin_x, band_y, plate_t - eps])
                band_post(band_z0 - plate_t + eps);
        }
        // slider channel: open at the left end (the slider sticks out at
        // OFF), closed at the right
        translate([-300, 0, 0]) rotate([90, 0, 90]) linear_extrude(300 + chan_end) channel_section();
        // slot for the mast, from the rail out through the top edge. Its
        // ends are the hard stops at OFF and ON. Over the rail only the
        // front is cut, for the stem's bridge.
        translate([-notch_hl, ry1, -1]) cube([2*notch_hl, plate_top, plate_t + 2]);
        translate([-notch_hl, nfc_y + ch_a - eps, floor_t + rail_h])
            cube([2*notch_hl, ry1 - nfc_y - ch_a + 2*eps, plate_t]);
        labels();
        if (is_hook) for (s = [-1, 1]) hook_slot(s);
        // round the top corners
        for (s = [-1, 1]) translate([s*cradle_l/2, plate_top, -1])
            rotate(45) cube([corner_cut, corner_cut, 2*plate_t + 2], center = true);
    }
}

module labels() {   // engraved just above the phone, beside the slot
    for (l = [["OFF", -lab_px], ["ON", lab_px]])
        translate([l[1], lab_ym, plate_t - 0.6]) linear_extrude(1)
            text(l[0], size = 3, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
}

// Integral band hook, side s (-1 left, +1 right): a round-bottomed slot cut
// through the plate from the top edge, leaning inboard as it goes down. The
// band drops in from above and wraps the plate between this slot and the
// slider slot. Its pull toward the center drives it to the slot bottom,
// under the overhanging outboard lip, so it can't ride back up and out.
module hook_slot(s) {
    bot = [s*band_pin_x, band_y];
    top = [s*hook_top_x, plate_top];
    far = top + (top - bot)*(3/hook_depth);    // carry on past the edge
    translate([0, 0, -1]) linear_extrude(plate_t + 2) {
        hull() { translate(bot) circle(d = hook_gap, $fn = 32);
                 translate(far) circle(d = hook_gap, $fn = 32); }
        hull() { translate(top + [0, 1]) circle(d = hook_gap + 2, $fn = 32);   // lead-in
                 translate(top - (top - bot)*(1.5/hook_depth)) circle(d = hook_gap, $fn = 32); }
    }
}

// Band post: a flared root skirt (spreads the load where a post would snap),
// a flange of height `base` that keeps the band off the surface, a filleted
// waist for the band, and a 45 deg cone head. Prints upright, no supports.
module band_post(base) {
    rh = band_r + band_head;
    f  = 0.6;                                   // waist fillet
    top = base + band_zone;
    rotate_extrude($fn = 48) polygon([
        [0, 0], [rh + 0.5, 0], [rh, min(0.5, base)], [rh, base],
        [band_r + f, base], [band_r, base + f],
        [band_r, top], [rh, top + band_head], [0, top + band_head]]);
}

/* =====================================================================
   SLIDER  (prints in place inside the cradle; same orientation)
   ON tag at local -stop_pitch, OFF tag at +stop_pitch. Thumb tab to the
   RIGHT puts the ON tag on the antenna; LEFT = OFF; centered = neutral.
   Tags drop into threaded pockets on the phone-facing (top) side and
   are held by coin-screw caps. No print pause needed.
   ===================================================================== */
module thread(r, h) {   // right-hand helix: twisted off-center circle
    linear_extrude(h, twist = -360*h/thr_pitch, slices = ceil(h/thr_pitch*48), convexity = 4)
        translate([thr_e, 0]) circle(r, $fn = 96);
}

module cap() {   // print slot-side up
    difference() {
        intersection() {
            thread(cap_r, cap_h);
            // lead-in chamfer at the bottom
            cylinder(r1 = cap_r - thr_e, r2 = cap_r + thr_e + 0.6 + cap_h, h = cap_h + 0.6 + thr_e);
        }
        translate([0, 0, cap_h - coin_d + eps/2])
            linear_extrude(coin_d) square([2*cap_r - 3, coin_w], center = true);
    }
}

module slider() {
    mast_top = plate_top - nfc_y;               // local Y of the plate's top edge
    tab_z    = plate_t + pt + tab_fwd - floor_t; // tab reaches past the screen
    difference() {
        union() {
            // body: hexagonal edges that run in the cradle's grooves
            translate([-slider_len/2, 0, 0]) rotate([90, 0, 90]) linear_extrude(slider_len)
                polygon([[-(slider_w/2 - hex_c), 0], [slider_w/2 - hex_c, 0], [slider_w/2, hex_c],
                         [slider_w/2, slider_h - hex_c], [slider_w/2 - hex_c, slider_h],
                         [-(slider_w/2 - hex_c), slider_h], [-slider_w/2, slider_h - hex_c],
                         [-slider_w/2, hex_c]]);
            // stem, bridging over the cradle's rail (tunnel underneath)
            difference() {
                translate([mast_x - stem_w/2, 0, 0]) cube([stem_w, mast_top + eps, slider_h]);
                translate([mast_x - stem_w/2 - 1, slider_w/2 - hex_c, -1])
                    cube([stem_w + 2, ry1 - nfc_y + slide_cl - (slider_w/2 - hex_c), 1 + rail_h + rail_gap]);
            }
            // thumb tab above the plate's top edge
            translate([mast_x - tab_w/2, mast_top, 0]) cube([tab_w, tab_h, tab_z]);
            // rubber-band peg; its waist lines up with the cradle pins
            if (!is_hook) translate([mast_x, band_y - nfc_y, slider_h - eps])
                band_post(band_z0 - floor_t - slider_h + eps);
        }
        // hook version: a notch in each side of the stem. Each band loops
        // around the stem and sits in the notch on the side away from its slot.
        if (is_hook) for (s = [-1, 1])
            translate([mast_x, band_y - nfc_y, -1]) linear_extrude(slider_h + 2) hull() {
                translate([s*(stem_w/2 - mast_notch + hook_gap/2), 0]) circle(d = hook_gap, $fn = 32);
                translate([s*(stem_w/2 + hook_gap), 0]) circle(d = hook_gap, $fn = 32);
            }
        // tag pockets + threaded bores for the coin-screw caps
        for (s = [-1, 1]) translate([s*stop_pitch, 0, 0]) {
            translate([0, 0, tag_floor]) cylinder(d = pocket_d, h = tag_t + tag_cl + eps);
            translate([0, 0, bore_z]) thread(cap_r + thr_cl, cap_h + 1);
            translate([0, 0, slider_h - 0.5])    // entry chamfer
                cylinder(r1 = cap_r - thr_e + thr_cl, r2 = bore_od/2 + 0.5, h = 0.5 + eps);
        }
        // grip ridges on the front of the tab
        for (i = [-2:2]) translate([mast_x + i*3.5, mast_top + tab_h/2, tab_z])
            cube([1.2, tab_h + 1, 1.6], center = true);
    }
}

/* =====================================================================
   STAND  (side profile extruded across the width; prints base-down)
   Profile coords: u = depth (front -> back), v = height.
   Cradle point (Y, Z) lands at corner + R(tilt) * (Y + wall, Z).
   ===================================================================== */
function P(Y, Z) = [corner_u + cos(tilt)*(Y + wall) - sin(tilt)*Z,
                    lift     + sin(tilt)*(Y + wall) + cos(tilt)*Z];

y_sup = pw * 0.8;    // back support reaches this high up the cradle

module stand_profile() {
    B = P(-wall, 0);
    T = P(y_sup, 0);
    F = P(-wall, cradle_h + 2);
    difference() {
        polygon([[F[0], 0], [stand_d, 0], [stand_d, base_t], [T[0] + 10, T[1]], T, B, F]);
        // the cradle envelope, with a shallow relief behind the slider
        translate([corner_u, lift]) rotate(tilt) {
            translate([-stand_cl, -stand_cl]) square([400, 200]);
            translate([wall + nfc_y - chan_hw - 1, -relief]) square([2*chan_hw + 2, relief + 1]);
        }
    }
}

module stand() {
    rotate([90, 0, 90]) translate([0, 0, -stand_w/2]) linear_extrude(stand_w) stand_profile();
}

function cradle_mount(cu, cv, t = tilt) =   // cradle -> stand coords, bottom-back corner at (cu, cv)
    [[1, 0, 0, 0],
     [0, cos(t), -sin(t), cu + cos(t)*wall],
     [0, sin(t),  cos(t), cv + sin(t)*wall],
     [0, 0, 0, 1]];
function cradle_on_stand() = cradle_mount(corner_u, lift);

/* =====================================================================
   OONTZ BRACKET  (print lying flat on its profile; print two)
   Profile coords as the stand: u = depth, v = height. The speaker's bottom
   face sits on the bracket's pads at v = oontz_lift, from u = 0 to
   oontz_base; the cradle leans on its -u face, with the phone facing -u,
   away from the speaker. Two crossbars run through both brackets.
   ===================================================================== */
o_g    = clip_cl + clip_t;                               // skin outer offset
o_c1   = [oontz_r, oontz_lift + oontz_r];                // bottom corner (lean side)
o_c3   = [oontz_base - oontz_r, oontz_lift + oontz_r];   // bottom corner (driver side)
o_c2   = [oontz_base/2, oontz_lift + oontz_h - oontz_r]; // top ridge
o_tilt = atan2(o_c2[1] - o_c1[1], o_c2[0] - o_c1[0]);    // slope of the lean face
o_n    = [-sin(o_tilt), cos(o_tilt)];                    // its outward normal
o_d    = [cos(o_tilt), sin(o_tilt)];                     // and its direction
o_T1   = o_c1 + (oontz_r + o_g)*o_n;                     // skin surface, low tangent
o_B    = o_T1 + ((foot_t - o_T1[1])/sin(o_tilt))*o_d;    // cradle bottom-back corner
function Pb(Y, Z) = o_B + (Y + wall)*o_d + Z*o_n;        // cradle point -> profile
o_F    = Pb(-wall, cradle_h + 2);                        // foot's front end
o_dd   = [cos(o_tilt), -sin(o_tilt)];                    // down the driver face
o_E    = o_c2 + oontz_r*[sin(o_tilt), cos(o_tilt)] + hook_lip*o_dd;   // lip tip, on the speaker
o_umin = o_F[0];
o_umax = max(o_E[0] + o_g*sin(o_tilt) + 1, oontz_base + 2);
o_vmax = oontz_lift + oontz_h + o_g;
o_sp   = oontz_l/2 - clip_w/2 - 20;                      // bracket centers at +/- this X
o_bars = [[pad_w/2, (oontz_lift - clip_cl)/2],           // crossbar centers (u, v)
          [oontz_base - pad_w/2, (oontz_lift - clip_cl)/2]];
bar_len = 2*o_sp + clip_w;

echo(str("OONTZ BRACKET: ", o_umax - o_umin, " x ", o_vmax, " x ", clip_w,
         " mm | cradle leans at ", o_tilt, " deg (desk stand: ", tilt, ")"));
assert(hook_lip >= 0 && hook_lip < 20, "hook_lip should be a short lip (0-20 mm)");
assert(oontz_lift - clip_cl - bar_h - 2*bar_cl >= 3, "pads too thin around the crossbars; raise oontz_lift");
assert(bar_w + 2*bar_cl + 3 <= pad_w, "pads too short for the crossbars; raise pad_w");

module oontz_shape(grow = 0) {   // speaker cross-section: overall width and height
    hull() {                         // match what you measure across the rounded corners
        for (c = [o_c1, o_c3, o_c2])
            translate(c) circle(r = oontz_r + grow);
    }
}

module oontz_profile() {
    difference() {
        union() {
            intersection() {     // skin down the lean face, over the ridge, onto the far face
                oontz_shape(o_g);
                union() {
                    translate([o_umin - 1, 0]) square([o_c2[0] - o_umin + 1, o_vmax + 5]);
                    intersection() {     // far side: stop square to the face at the lip tip
                        translate([o_c2[0], 0]) square([200, o_vmax + 5]);
                        translate(o_E) rotate(-o_tilt) translate([-400, -200]) square(400);
                    }
                }
            }
            // foot: seats the cradle's bottom ledge on the table
            polygon([[o_F[0], 0], o_F, o_B, o_T1, [o_c1[0], 0]]);
            // base: a pad under each bottom edge of the speaker, joined by a
            // ground strap; the middle stays open under the bass radiator
            difference() {
                square([oontz_base + 2, oontz_lift]);
                translate([pad_w, strap_t]) square([oontz_base - 2*pad_w, oontz_lift]);
            }
        }
        oontz_shape(clip_cl);
        translate([pad_w, strap_t]) square([oontz_base - 2*pad_w, oontz_lift]);   // open middle
        for (b = o_bars) translate(b)    // crossbar holes
            square([bar_w + 2*bar_cl, bar_h + 2*bar_cl], center = true);
        translate(o_B) rotate(o_tilt) {  // the cradle envelope, relieved behind the slider
            translate([-stand_cl, -stand_cl]) square([400, 200]);
            translate([wall + nfc_y - chan_hw - 1, -relief]) square([2*chan_hw + 2, relief + 1]);
        }
    }
}

module oontz_bracket() { linear_extrude(clip_w) oontz_profile(); }   // print orientation

module oontz_bracket_installed() {
    rotate([90, 0, 90]) translate([0, 0, -clip_w/2]) linear_extrude(clip_w) oontz_profile();
}

// Crossbar: tenons pass through both brackets, flush with their outer faces;
// the wider middle's shoulders set the bracket spacing. Prints lying flat.
module oontz_bar() {
    translate([-bar_len/2, -bar_w/2, 0]) cube([bar_len, bar_w, bar_h]);
    translate([-(o_sp - clip_w/2), -bar_mid/2, 0]) cube([2*(o_sp - clip_w/2), bar_mid, bar_h]);
}

module oontz_bars_installed() {
    for (b = o_bars) translate([0, b[0], b[1] - bar_h/2]) oontz_bar();
}

/* =====================================================================
   WALL MOUNT + FRONT FRAME
   World frame as the stand's: x = along the cradle, u = depth (the room is
   at u < 0, the wall surface is u = 0), v = height. The mount's parts are
   built in cradle coordinates (behind the cradle they reach back past the
   wall), mapped onto the wall, then clipped at the wall and floor. The
   front frame is built in cradle coordinates too.
   Mount prints standing on its bottom, as it hangs; the frame prints face
   down. Neither needs supports.
   ===================================================================== */
w_L     = plate_top + tab_h + wall;                    // cradle bottom to tab top
w_cu    = -wall_gap - cos(wall_tilt)*w_L;              // cradle bottom-back corner (u)
w_cv    = wall_foot;                                   //                          (v)
function wall_M() = cradle_mount(w_cu, w_cv, wall_tilt);
function Pw(Y, Z) = [w_cu + cos(wall_tilt)*(Y + wall) - sin(wall_tilt)*Z,
                     w_cv + sin(wall_tilt)*(Y + wall) + cos(wall_tilt)*Z];
w_xh      = cradle_l/2 + stand_cl + wall_cheek_t;      // mount / frame half-width
w_xe      = cradle_l/2 + stand_cl;                     // inner face of the end cheeks / arms
w_y_shelf = nfc_y - chan_hw - 1.5;                     // contact strip top (below the channel)
w_y_pad0  = nfc_y + chan_hw + 2;                       // upper pads: above the channel
w_y_pad1  = band_y - hook_gap/2 - 2;                   //   and below the band strands
w_x_pad0  = notch_hl + 3;                              //   and beside the stem's travel
w_vtop    = Pw(w_y_pad0, 0)[1];                         // wall plate top (the pads reach the wall)

// Front frame, cradle coordinates
fr_zb   = plate_t + pt + stand_cl;                      // back face: in front of the screen and end stops
fr_zl   = cradle_h + stand_cl;                          //   and, along the bottom, of the ledge
fr_zf   = fr_zl + fr_skin;                              // front face
fr_yl   = stand_cl;                                     // the ledge recess runs up to here
fr_y0   = -wall - wall_foot;                            // bottom (level with the mount's bottom)
fr_wx   = phone_l/2 - fr_overlap;                       // window at the lip: half-length
fr_wy0  = phone_cl + fr_overlap;                        //   bottom
fr_wy1  = phone_cl + phone_w - fr_overlap;              //   top
fr_ybar = lab_y1 + 0.5;                                 // top bar's top edge, well below the tab
fr_xt   = hook_top_x + (hook_gap + 2)/2 + 0.4;          // the ends rise past the bar outboard of the hook slots
fr_ytop = plate_top + 3.5;                              //   up to here
fr_hx0  = cradle_l/2 - wall + 0.2;                      // hold-down blocks over the cradle's top corners:
fr_hy0  = pw + 0.5 + stand_cl;                          //   outboard of the phone, above the left end stop,
fr_hy1  = plate_top - corner_leg - 1;                   //   below the rounded corner
fr_usb  = [phone_cl + phone_w/2 - 8, phone_cl + phone_w/2 + 8];   // recess over the USB-C plug
// Mount arms: they carry the thumb screws' nuts. 45 deg underside, starting
// above the slider's path (it leaves the left end at OFF).
w_arm_y0 = nfc_y + chan_hw + 0.6;                       // arm bottom, just behind the cradle back
w_arm_yf = w_arm_y0 + fr_zb + 1;                        // bottom of the arm's front face
fr_sx    = w_xe + wall_cheek_t/2;                       // thumb screws: X
fr_sy    = (w_arm_yf + fr_ytop)/2;                      //   and Y
nut_d    = (nut_af + nut_cl)/cos(30);                   // nut pocket across corners
nut_z1   = fr_zb - nut_wall;                            // nut slot: front face
nut_z0   = nut_z1 - nut_h - nut_cl;                     //   back face
knob_cb  = scr_head_h + 0.2;                            // knob: head counterbore depth
knob_np  = nut_h + 0.2;                                 //   nut pocket depth
knob_out = knob_screw - (knob_h - knob_cb);             // screw length below the knob
// Hinge along the bottom: axis, knuckle pitch. Knuckle i spans
// [h_x(i), h_x(i) + h_seg - hinge_gap]; even ones are the mount's, odd the frame's.
h_y   = fr_y0 + hinge_r - hinge_flat;
h_z   = fr_zf - hinge_r + hinge_flat;
h_seg = (2*w_xh + hinge_gap)/hinge_n;
function h_x(i) = -w_xh + i*h_seg;
h_top = h_y + hinge_r + stand_cl;                       // frame bottom edge over the mount's knuckles

w_umin    = min(Pw(-wall, fr_zl)[0], Pw(fr_ytop, fr_zb)[0], Pw(h_y, fr_zf)[0]);
w_vmax    = max(Pw(fr_ytop, fr_zb)[1], Pw(fr_ytop, 0)[1], w_vtop);
w_scr_v   = Pw(nfc_y, 0)[1];                            // wall screw height
w_scr_gap = -wall_plate_t - Pw(nfc_y, 0)[0];            // screw head to cradle back
// back band strand (r 1.5, centered 1.5 behind the cradle back): clearance to
// the wall plate (in depth, or by passing above its top) and to the wall
w_band_u  = Pw(band_y, -3)[0];                          // its back side (u)
w_band_v  = Pw(band_y - 1.5, -3)[1];                    // its lowest point (v)
w_band_cl = max(-wall_plate_t - w_band_u, w_band_v - w_vtop);

echo(str("WALL MOUNT: ", 2*w_xh, " wide x ", w_vmax, " tall, ", -w_umin, " mm off the wall | cradle back ",
         -Pw(-wall, 0)[0], " mm off the wall | wall screws ", 2*screw_x, " mm apart, ", w_scr_v,
         " mm above the bottom | band clearance ", w_band_cl));
echo(str("FRONT FRAME: ", 2*w_xh, " x ", fr_ytop - fr_y0, " x ", fr_zf - fr_zb, " mm | lip ", fr_overlap,
         " mm over the screen, ", fr_zb - (plate_t + phone_t), " mm in front of it | hinge: ", hinge_n,
         " knuckles, pin ", 2*w_xh - 1.5, " mm of 1.75 filament | thumb screws M3 x ", knob_screw, " at X +/-",
         fr_sx, ", Y ", fr_sy, ", ", knob_out - (fr_zf - nut_z0), " mm past the nut | front ",
         -Pw(0, fr_zf)[0], " mm off the wall"));
assert(w_y_pad1 > w_y_pad0 + 5, "no room for the upper pads between the channel and the bands");
assert(w_xe - w_x_pad0 > 10, "upper pads too narrow beside the stem slot");
assert(-wall_plate_t - Pw(w_y_pad0, 0)[0] >= 2.5, "wall plate too close to the slider; raise wall_gap");
assert(w_band_cl >= 1.5, "band strands too close to the wall plate; raise wall_gap");
assert(-w_band_u >= 2, "band strands would rub the wall; raise wall_gap");
assert(w_scr_gap >= 2, "screw heads too close to the cradle back");
assert(screw_x + screw_head/2 < w_x_pad0, "wall screws should sit in the open window");
assert(w_scr_v + screw_head/2 < w_vtop - 2, "wall screws must sit on the wall plate");
assert(wall_cheek_y < nfc_y - chan_hw - 2, "end cheeks would block the slider; lower wall_cheek_y");
assert(wall_cheek_y < fr_usb[0] - 2, "right cheek would block the USB-C plug; lower wall_cheek_y");
assert(fr_sy - nut_d/2 > w_arm_yf + 1 && fr_sy + w_hole/2 < fr_ytop - 2,
       "thumb screw nuts don't fit in the arms below their tops");
assert(wall_cheek_t >= nut_af + nut_cl + 2.4, "arms too thin for the nut slots; raise wall_cheek_t");
assert(fr_sy + knob_d/2 <= fr_ytop + 0.5 && fr_sx - knob_d/2 >= fr_xt, "thumb knobs overhang the frame's top ends");
assert(knob_out >= fr_zf - nut_z0 + 0.5, "thumb screw too short to pass through the nut; raise knob_screw");
assert(knob_out <= fr_zf - nut_z0 + 8, "thumb screw too long for its hole; lower knob_screw");
assert(knob_h - knob_cb - knob_np >= 2, "thumb knob too thin between the head and the nut");
assert(h_top <= -wall, "hinge barrel would block the cradle's path onto the seat; raise wall_foot");
assert(hinge_n % 2 == 1 && hinge_n >= 3, "hinge_n must be odd (the mount has both end knuckles)");
assert(hinge_r - hinge_pin/2 >= 1.5, "hinge barrel wall too thin round the pin");
assert(h_seg - hinge_gap >= 10, "hinge knuckles too short");
assert(fr_overlap >= 2 && fr_overlap <= 4, "frame lip should cover 2-4 mm of the screen edge (the bezel)");
assert(fr_ybar < plate_top - 1.5, "frame top bar would hit the thumb tab");
assert(fr_xt < fr_hx0 && fr_wx < fr_xt, "frame ends / hold-down blocks overlap the band hook slots");
assert(fr_hy1 > fr_hy0 + 4, "no room for the frame's hold-down blocks");
assert(fr_chamfer < fr_zf - fr_zb, "window chamfer thicker than the frame");

// Arm, right side (mirrored for the left): an extension of the end cheek
// from the wall forward to the frame's back face, at the top corner.
module wall_arm() {
    far = 200;
    translate([w_xe, 0, 0]) rotate([90, 0, 90]) linear_extrude(w_xh - w_xe)   // profile in (Y, Z)
        polygon([[w_arm_y0, -far], [w_arm_y0, -1], [w_arm_yf, fr_zb], [fr_ytop, fr_zb], [fr_ytop, -far]]);
}

// Hinge knuckle i, cradle coordinates: flattened at the bottom (the mount
// prints standing on it) and at the front (the frame prints face down on it).
module hinge_knuckle(i) {
    intersection() {
        translate([h_x(i), h_y, h_z]) rotate([0, 90, 0]) cylinder(r = hinge_r, h = h_seg - hinge_gap, $fn = 48);
        translate([-w_xh - 1, fr_y0, -100]) cube([2*w_xh + 2, 100, fr_zf + 100]);
    }
}
// Knuckle i's slot in the other part, with the gaps either side: everything
// below y1 and in front of z0.
module hinge_zone(i, y1, z0 = -100) {
    xa = i == 0 ? -w_xh - 1 : h_x(i) - hinge_gap;
    xb = i == hinge_n - 1 ? w_xh + 1 : h_x(i) + h_seg;
    translate([xa, -100, z0]) cube([xb - xa, y1 + 100, 200]);
}
// pin hole: blind at the left end, so the pin goes in from the right
module hinge_pin_hole() {
    translate([-w_xh + 1.5, h_y, h_z]) rotate([0, 90, 0]) cylinder(d = hinge_pin, h = 2*w_xh, $fn = 16);
}
// the front frame swung open by a degrees about the hinge
module frame_at(a) { translate([0, h_y, h_z]) rotate([a, 0, 0]) translate([0, -h_y, -h_z]) children(); }

module wall_bracket_world() {
    xl = -w_xh;  W = 2*w_xh;  far = 200;
    difference() {
        intersection() {
            union() {
                // wall plate
                translate([xl, -wall_plate_t, 0]) cube([W, wall_plate_t, w_vtop]);
                multmatrix(wall_M()) {
                    // bottom: the seat under the ledge, out to the frame; the end
                    // cheeks (to the frame's back face); the contact strip
                    translate([xl, -wall - far, -far]) cube([W, far, far + fr_zl]);
                    translate([xl, -wall - far, -far]) cube([W, far + wall + wall_cheek_y, far + fr_zb]);
                    translate([xl, -wall - far, -far]) cube([W, far + wall + w_y_shelf, far]);
                    // upper pads at the top corners, out to the mount's ends
                    for (s = [-1, 1]) translate([s > 0 ? w_x_pad0 : -w_xh, w_y_pad0, -far])
                        cube([w_xh - w_x_pad0, w_y_pad1 - w_y_pad0, far]);
                    for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0, 0]) wall_arm();
                    for (i = [0:2:hinge_n - 1]) hinge_knuckle(i);
                }
            }
            translate([xl - 1, -400, 0]) cube([W + 2, 400, 400]);     // wall (u <= 0), floor (v >= 0)
        }
        multmatrix(wall_M()) {
            // the cradle envelope: plate and end stops, then the bottom ledge
            translate([-w_xe, -wall - stand_cl, -stand_cl]) cube([2*w_xe, 400, plate_t + pt + 2*stand_cl]);
            translate([-w_xe, -wall - stand_cl, -stand_cl]) cube([2*w_xe, wall + 2*stand_cl, cradle_h + 2*stand_cl]);
            // the frame's knuckles (the seat steps back behind them), and the pin
            for (i = [1:2:hinge_n - 1]) hinge_zone(i, 0, h_z - hinge_r - stand_cl);
            hinge_pin_hole();
            // thumb screws: clearance hole, and an M3 nut dropped into a slot
            // from the arm's top (it rests on a corner, centered on the hole)
            for (s = [-1, 1]) translate([s*fr_sx, fr_sy, 0]) {
                translate([0, 0, fr_zb - 16]) cylinder(d = w_hole, h = 17, $fn = 24);
                hull() for (y = [0, fr_ytop + 1 - fr_sy]) translate([0, y, nut_z0])
                    rotate(90) cylinder(d = nut_d, h = nut_h + nut_cl, $fn = 6);
            }
        }
        // countersunk wall screw holes, head side toward the room
        for (s = [-1, 1]) translate([s*screw_x, 0, w_scr_v]) rotate([90, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = screw_d, h = wall_plate_t + 2);
            translate([0, 0, wall_plate_t - screw_head/2 + eps])
                cylinder(d1 = 0, d2 = screw_head + 2*eps, h = screw_head/2);
            translate([0, 0, wall_plate_t]) cylinder(d = screw_head, h = 50);
        }
    }
}

module wall_mount() { wall_bracket_world(); }   // prints as it hangs: bottom on the bed

// 2D rounded rectangle from (x0, y0) to (x1, y1)
module rrect(x0, y0, x1, y1, r) { translate([x0 + r, y0 + r]) offset(r = r) square([x1 - x0 - 2*r, y1 - y0 - 2*r]); }

// Front frame, in cradle coordinates. Its back face sits fr_zb - phone front
// in front of the screen; the window is fr_overlap smaller than the phone all
// round, opening out at 45 deg to the phone's outline at the front.
module wall_frame() {
    difference() {
        union() {
            wall_frame_plate();
            for (i = [1:2:hinge_n - 1]) hinge_knuckle(i);
        }
        // clear of the mount's knuckles (and the gaps), and the pin
        for (i = [0:2:hinge_n - 1]) hinge_zone(i, h_top);
        hinge_pin_hole();
    }
}

module wall_frame_plate() {
    difference() {
        union() {
            // from the hinge axis up: below it there's only the round knuckle,
            // so nothing sticks out past the barrel as the frame swings down
            translate([0, 0, fr_zb]) linear_extrude(fr_zf - fr_zb) {
                translate([-w_xh, h_y]) square([2*w_xh, fr_ybar - h_y]);
                for (s = [-1, 1]) translate([s > 0 ? fr_xt : -w_xh, h_y]) square([w_xh - fr_xt, fr_ytop - h_y]);
            }
            // hold-down blocks in front of the cradle's top corners (beside the phone)
            for (s = [-1, 1]) translate([s > 0 ? fr_hx0 : -cradle_l/2, fr_hy0, plate_t + stand_cl])
                cube([cradle_l/2 - fr_hx0, fr_hy1 - fr_hy0, fr_zb - plate_t - stand_cl + eps]);
        }
        // window
        hull() {
            translate([0, 0, fr_zb - 1]) linear_extrude(fr_zf - fr_chamfer - fr_zb + 1)
                rrect(-fr_wx, fr_wy0, fr_wx, fr_wy1, fr_r);
            translate([0, 0, fr_zf]) linear_extrude(1)
                rrect(-fr_wx - fr_chamfer, fr_wy0 - fr_chamfer, fr_wx + fr_chamfer, fr_wy1 + fr_chamfer, fr_r + fr_chamfer);
        }
        // recess in front of the cradle's bottom ledge (and the mount's seat)
        translate([-w_xh - 1, fr_y0 - 1, fr_zb - 1]) cube([2*w_xh + 2, fr_yl - fr_y0 + 1, fr_zl - fr_zb + 1]);
        // recess over the USB-C plug
        translate([phone_l/2 - 1, fr_usb[0], fr_zb - 1]) cube([w_xh, fr_usb[1] - fr_usb[0], fr_zl - fr_zb + 1]);
        // thumb screw holes
        for (s = [-1, 1]) translate([s*fr_sx, fr_sy, fr_zb - 1]) cylinder(d = fr_hole, h = fr_zf - fr_zb + 2, $fn = 24);
        // OFF / ON engraved in the top bar (the frame hides the cradle's labels)
        for (l = [["OFF", -lab_px], ["ON", lab_px]])
            translate([l[1], (phone_cl + phone_w + fr_ybar)/2, fr_zf - 0.6]) linear_extrude(1)
                text(l[0], size = 3, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// Print orientation: face down, bottom edge toward +Y, inside [0, ...] in Y.
module wall_frame_print() { translate([0, fr_ytop, fr_zf]) rotate([180, 0, 0]) wall_frame(); }

// Thumb knob (print 2), as printed: nut pocket down. An M3 socket head screw
// goes in from the top and a nut is tightened onto it in the pocket, which
// locks the screw to the knob.
module knob() {
    n = 8;   // finger grooves
    difference() {
        intersection() {
            cylinder(d = knob_d, h = knob_h, $fn = 64);
            cylinder(d1 = knob_d + 2*knob_h - 2, d2 = knob_d - 2, h = knob_h, $fn = 64);   // chamfered top
        }
        for (i = [0:n - 1]) rotate(i*360/n) translate([knob_d/2 + 0.7, 0, -1]) cylinder(d = 3.4, h = knob_h + 2, $fn = 24);
        translate([0, 0, -1]) cylinder(d = 3.4, h = knob_h + 2, $fn = 24);
        translate([0, 0, knob_h - knob_cb]) cylinder(d = scr_head_d + 0.5, h = knob_cb + 1, $fn = 32);
        translate([0, 0, -1]) rotate(30) cylinder(d = nut_d, h = knob_np + 1, $fn = 6);
    }
}

// Everything the MOUNT must stay clear of, in cradle coordinates, for part="wall_check".
module wall_keepout() {
    moving_keepout();
    // the cradle (with the phone) goes in straight from the front
    translate([-cradle_l/2, -wall, 0]) cube([cradle_l, plate_top + tab_h + wall, 100]);
}

// Everything the FRONT FRAME must stay clear of, for part="frame_check".
module frame_keepout() {
    moving_keepout();
    // front band strands, slot to the far notch of the stem
    for (s = [-1, 1], p = [-1, 0, 1]) hull() {
        translate([s*band_pin_x, band_y, plate_t + 1.5]) sphere(r = 1.5, $fn = 16);
        translate([p*stop_pitch - s*(stem_w/2 - mast_notch), band_y, plate_t + 1.5]) sphere(r = 1.5, $fn = 16);
    }
    // the thumb tab across its travel, plus room for a thumb on top of it
    translate([-(stop_pitch + tab_w/2 + 1), plate_top - 1, -1])
        cube([2*(stop_pitch + tab_w/2 + 1), tab_h + 30, plate_t + pt + tab_fwd + 2]);
}

module moving_keepout() {
    cradle_body();
    for (p = [-1, 0, 1]) translate([nfc_x + p*stop_pitch, nfc_y, 0]) slider();
    // slider body sweep, OFF to ON (it leaves the cradle's left end at OFF), 1 mm behind
    translate([nfc_x - stop_pitch - slider_len/2, nfc_y - chan_hw, -1])
        cube([slider_len + 2*stop_pitch, 2*chan_hw, plate_t + 1]);
    // stem sweep, behind the phone
    translate([-notch_hl, ry0, -1]) cube([2*notch_hl, plate_top - ry0, plate_t + 1]);
    // band strands behind the plate, slot to the far notch of the stem, at OFF / center / ON
    for (s = [-1, 1], p = [-1, 0, 1]) hull() {
        translate([s*band_pin_x, band_y, -1.5]) sphere(r = 1.5, $fn = 16);
        translate([p*stop_pitch - s*(stem_w/2 - mast_notch), band_y, -1.5]) sphere(r = 1.5, $fn = 16);
    }
    // the phone
    translate([-phone_l/2, phone_cl, plate_t]) cube([phone_l, phone_w, phone_t]);
    // USB-C plug out of the right end
    translate([phone_l/2, phone_cl + phone_w/2 - 6, plate_t - 1]) cube([60, 12, phone_t + 2]);
}

/* =====================================================================
   OUTPUT
   ===================================================================== */
module assembly() {
    oontz = stand_type == "oontz";
    if (stand_type == "wall") {
        %translate([-150, 0, -20]) cube([300, 5, 200]);
        color("dimgray") wall_bracket_world();
        multmatrix(wall_M()) frame_at(wall_open) {
            color("slategray", 0.85) wall_frame();
            if (wall_open == 0) for (s = [-1, 1]) color("darkorange") translate([s*fr_sx, fr_sy, fr_zf]) knob();
        }
    } else if (oontz) {
        % rotate([90, 0, 90]) translate([0, 0, -oontz_l/2]) linear_extrude(oontz_l) oontz_shape();
        for (s = [-1, 1]) color("dimgray") translate([s*o_sp, 0, 0]) oontz_bracket_installed();
        color("gray") oontz_bars_installed();
    } else color("dimgray") stand();
    multmatrix(stand_type == "wall" ? wall_M()
               : oontz ? cradle_mount(o_B[0], o_B[1], o_tilt) : cradle_on_stand()) {
        color("steelblue") cradle_body();
        color("orange") translate([nfc_x + slider_pos*stop_pitch, nfc_y, floor_t]) {
            slider();
            for (s = [-1, 1]) color("gold") translate([s*stop_pitch, 0, bore_z]) cap();
        }
        color("red", 0.6) translate([nfc_x, nfc_y, plate_t]) cylinder(d = 6, h = 0.3); // antenna mark
        %translate([-phone_l/2, phone_cl, plate_t]) cube([phone_l, phone_w, phone_t]);
    }
}

// All parts in print orientation, packed in two rows and centered on the bed.
//   row 1: cradle (with its slider) | stand (turned 90 deg)
//   row 2: cap | cap
module print_layout() {
    g        = bed_gap;
    cap_or   = cap_r + thr_e;                         // cap outer radius
    stand_y0 = P(-wall, cradle_h + 2)[0];             // stand's front edge
    stand_dx = stand_d - stand_y0;                    // stand footprint once turned
    cr_left  = cradle_l/2;                             // slider prints inside the cradle
    cr_h     = plate_top + tab_h + wall;               // tab rises above the top edge
    row1_h   = max(cr_h, stand_w);
    W = max(cr_left + cradle_l/2 + g + stand_dx, 4*cap_or + g);
    H = row1_h + g + 2*cap_or;
    echo(str("PRINT LAYOUT ", W, " x ", H, " mm on a ", bed_x, " x ", bed_y, " bed"));
    assert(W <= bed_x && H <= bed_y, "parts don't fit the bed: raise bed_x/bed_y or print in two plates");
    ox = (bed_x - W)/2;
    oy = (bed_y - H)/2;
    // [name, x, y, rotation about Z]; build_3mf.py reads these from the echo
    places = [
        ["cradle", ox + cr_left,                                 oy + wall,                0],
        ["stand",  ox + cr_left + cradle_l/2 + g + stand_d,      oy + stand_w/2,           90],
        ["cap",    ox + cap_or,                                  oy + row1_h + g + cap_or, 0],
        ["cap",    ox + 3*cap_or + g,                            oy + row1_h + g + cap_or, 0]];
    for (q = places) {
        echo(str("PLACE ", q[0], " ", q[1], " ", q[2], " ", q[3], " 1"));
        translate([q[1], q[2], 0]) rotate(q[3])
            if      (q[0] == "cradle") cradle();
            else if (q[0] == "stand")  stand();
            else                       cap();
    }
}

// Plate 2: the two OontZ brackets lying flat side by side, the two crossbars
// below them, centered on the bed.
module print_layout_oontz() {
    w = o_umax - o_umin;                     // one bracket's footprint
    h = o_vmax;
    W = max(2*w + bed_gap, bar_len);
    H = h + 2*(bed_gap + bar_mid);
    echo(str("PRINT LAYOUT (oontz) ", W, " x ", H, " mm on a ", bed_x, " x ", bed_y, " bed"));
    assert(W <= bed_x && H <= bed_y, "OontZ parts don't fit the bed");
    oy = (bed_y - H)/2;
    for (i = [0, 1]) {
        x = (bed_x - (2*w + bed_gap))/2 - o_umin + i*(w + bed_gap);
        y = oy + 2*(bed_gap + bar_mid);
        echo(str("PLACE oontz ", x, " ", y, " 0 2"));
        translate([x, y, 0]) oontz_bracket();
        by = oy + bar_mid/2 + i*(bar_mid + bed_gap);
        echo(str("PLACE oontz_bar ", bed_x/2, " ", by, " 0 2"));
        translate([bed_x/2, by, 0]) oontz_bar();
    }
}

// Plate 3: the wall mount standing on its bottom, the front frame face down
// in front of it and the two thumb knobs beside the frame, centered on the bed.
module print_layout_wall() {
    D = -w_umin;                     // mount depth
    F = fr_ytop - fr_y0;             // frame height (its depth on the bed)
    H = D + bed_gap + F;
    W = 2*w_xh + 2*(bed_gap + knob_d);   // room for the knobs on the right, kept centered
    echo(str("PRINT LAYOUT (wall) ", W, " x ", H, " mm on a ", bed_x, " x ", bed_y, " bed"));
    assert(W <= bed_x && H <= bed_y, "wall mount, frame and knobs don't fit the bed");
    oy = (bed_y - H)/2;
    echo(str("PLACE wall ", bed_x/2, " ", oy + H, " 0 3"));
    translate([bed_x/2, oy + H, 0]) wall_mount();
    echo(str("PLACE wall_frame ", bed_x/2, " ", oy, " 0 3"));
    translate([bed_x/2, oy, 0]) wall_frame_print();
    for (k = [0, 1]) {
        kx = bed_x/2 + w_xh + bed_gap + knob_d/2;
        ky = oy + F/2 + (k - 0.5)*(knob_d + bed_gap);
        echo(str("PLACE knob ", kx, " ", ky, " 0 3"));
        translate([kx, ky, 0]) knob();
    }
}

if      (part == "cradle") cradle();
else if (part == "slider") slider();
else if (part == "cap")    cap();
else if (part == "stand")  stand();
else if (part == "oontz")  oontz_bracket();
else if (part == "oontz_bar") oontz_bar();
else if (part == "print" || part == "plate") print_layout();
else if (part == "section")   // check the print-in-place gaps: a 1 mm slice at X = section_x
    intersection() { cradle(); translate([section_x - 0.5, -50, -1]) cube([1, 200, 50]); }
else if (part == "print_oontz") print_layout_oontz();
else if (part == "wall")        wall_mount();
else if (part == "print_wall")  print_layout_wall();
else if (part == "wall_frame")  wall_frame_print();
else if (part == "knob")        knob();
else if (part == "wall_check")  intersection() { wall_bracket_world(); multmatrix(wall_M()) wall_keepout(); }
else if (part == "frame_check") intersection() { wall_frame(); frame_keepout(); }
else if (part == "fit_check")   // (the frame bears on the mount: moved 0.01 mm off so touching faces don't count)
    intersection() { wall_bracket_world(); multmatrix(wall_M()) translate([0, 0, 0.01]) wall_frame(); }
else if (part == "swing_check") // the frame swung open through swing_angles vs the mount, cradle, phone, bands
    for (a = swing_angles) intersection() {
        multmatrix(wall_M()) frame_at(a) wall_frame();
        union() { wall_bracket_world(); multmatrix(wall_M()) frame_keepout(); }
    }
else assembly();
