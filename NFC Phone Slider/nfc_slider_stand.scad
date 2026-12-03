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
                     // | "print_wall" (plate 3: wall mount)
                     // | "wall_check" (must render EMPTY: wall mount vs moving parts)
stand_type = "wall"; // assembly preview: "desk" stand, "oontz" speaker brackets or "wall" mount

/* ---------------- Print layout ("print" mode) ---------------- */
bed_x   = 256;       // build plate size (Bambu A1 / P1 / X1 = 256 x 256)
bed_y   = 256;
bed_gap = 8;         // spacing between parts
slider_pos = 0;      // assembly preview: -1 = OFF, 0 = neutral, 1 = ON
section_x  = 0;      // part="section": where to slice the cradle (X, mm from its center)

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

// Wall mount: an open frame screwed flat to the wall that holds the cradle
// upright, a little way off the wall. It touches the cradle's back only where
// nothing moves: a strip along the bottom (below the slider channel) and two
// pads at the top corners (beside the stem's travel, below the band strands).
// Everywhere else there's air between the cradle back and the wall plate.
// Upright, nothing would hold the phone's top edge, so two clips at the ends
// reach round the cradle and over the phone's top corners.
wall_tilt    = 90;   // cradle angle from horizontal: 90 = upright, flush to the wall
wall_gap     = 9;    // wall surface to the cradle back (at the tab's top, if tilted)
wall_plate_t = 5;    // plate against the wall
wall_foot    = 5;    // plastic under the cradle's bottom-back corner
wall_lip     = 2;    // front lip in front of the cradle's bottom ledge (thickness)
wall_lip_up  = 2;    // and how far it rises (stays below the ledge top)
wall_cheek_t = 4;    // end cheeks past each end of the cradle (thickness)
wall_cheek_y = 10;   // and their height up the cradle (below the channel and USB-C)
screw_d      = 4.5;  // wall screw clearance hole (#8 / 4 mm wood screw)
screw_head   = 8.5;  // countersink diameter (90 deg)
screw_x      = 30;   // screws at +/- this X
wclip_t      = 2;    // top clip lip thickness (in front of the screen)
clip_overlap = 1.5;  // how far the lip comes down over the phone's top edge
clip_reach   = 6;    // how far in from the phone's ends the lips reach
clip_lift    = 4;    // room above the phone's top edge under the lips: load the
                     // phone top edge first, lift it this far, drop it past the fence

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
   WALL MOUNT  (prints standing on its bottom, as it hangs; no supports)
   World frame as the stand's: x = along the cradle, u = depth (the room is
   at u < 0, the wall surface is u = 0), v = height. The bracket's parts are
   built in cradle coordinates (behind the cradle they reach back past the
   wall), mapped onto the wall, then clipped at the wall and floor.
   ===================================================================== */
w_L     = plate_top + tab_h + wall;                    // cradle bottom to tab top
w_cu    = -wall_gap - cos(wall_tilt)*w_L;              // cradle bottom-back corner (u)
w_cv    = wall_foot;                                   //                          (v)
function wall_M() = cradle_mount(w_cu, w_cv, wall_tilt);
function Pw(Y, Z) = [w_cu + cos(wall_tilt)*(Y + wall) - sin(wall_tilt)*Z,
                     w_cv + sin(wall_tilt)*(Y + wall) + cos(wall_tilt)*Z];
w_xh      = cradle_l/2 + stand_cl + wall_cheek_t;      // bracket half-width
w_xe      = cradle_l/2 + stand_cl;                     // inner face of the end cheeks / arms
w_y_shelf = nfc_y - chan_hw - 1.5;                     // contact strip top (below the channel)
w_y_pad0  = nfc_y + chan_hw + 2;                       // upper pads: above the channel
w_y_pad1  = band_y - hook_gap/2 - 2;                   //   and below the band strands
w_x_pad0  = notch_hl + 3;                              //   and beside the stem's travel
w_vtop    = Pw(w_y_pad0, 0)[1];                         // wall plate top (the pads reach the wall)
w_ptop    = phone_cl + phone_w;                         // phone's top edge
clip_y0   = w_ptop - clip_overlap;                      // lip bottom
clip_y1   = w_ptop + clip_lift;                         // lip / arm top
clip_z0   = plate_t + pt + stand_cl;                    // lip back (in front of the screen)
clip_z1   = clip_z0 + wclip_t;                           // lip front
w_umin    = min(Pw(-wall, cradle_h + stand_cl + wall_lip)[0], Pw(clip_y1, clip_z1)[0]);
w_vmax    = max(Pw(clip_y1, clip_z1)[1], Pw(clip_y1, 0)[1], w_vtop);
w_scr_v   = Pw(nfc_y, 0)[1];                            // screw height
w_scr_gap = -wall_plate_t - Pw(nfc_y, 0)[0];            // screw head to cradle back
// back band strand (r 1.5, centered 1.5 behind the cradle back): clearance to
// the wall plate (in depth, or by passing above its top) and to the wall
w_band_u  = Pw(band_y, -3)[0];                          // its back side (u)
w_band_v  = Pw(band_y - 1.5, -3)[1];                    // its lowest point (v)
w_band_cl = max(-wall_plate_t - w_band_u, w_band_v - w_vtop);

echo(str("WALL MOUNT: ", 2*w_xh, " wide x ", w_vmax, " tall, ", -w_umin, " mm off the wall | cradle back ",
         -Pw(-wall, 0)[0], " mm off the wall | screws ", 2*screw_x, " mm apart, ", w_scr_v,
         " mm above the bracket bottom | band clearance ", w_band_cl));
assert(w_y_pad1 > w_y_pad0 + 5, "no room for the upper pads between the channel and the bands");
assert(w_xe - w_x_pad0 > 10, "upper pads too narrow beside the stem slot");
assert(-wall_plate_t - Pw(w_y_pad0, 0)[0] >= 2.5, "wall plate too close to the slider; raise wall_gap");
assert(w_band_cl >= 1.5, "band strands too close to the wall plate; raise wall_gap");
assert(-w_band_u >= 2, "band strands would rub the wall; raise wall_gap");
assert(w_scr_gap >= 2, "screw heads too close to the cradle back");
assert(screw_x + screw_head/2 < w_x_pad0, "screws should sit in the open window");
assert(w_scr_v + screw_head/2 < w_vtop - 2, "screws must sit on the wall plate");
assert(wall_lip_up < wall, "front lip must stay below the cradle's ledge top");
assert(clip_lift >= lip_t + 1.5, "clip_lift too small to get the phone past the fence");
assert(clip_y1 <= band_y - hook_gap/2 - 1.5, "clips run into the band line; lower clip_lift");
assert(pl/2 - clip_reach > notch_hl + tab_w/2 && pl/2 - clip_reach > lab_px + 6,
       "clips reach too far in: they'd hit the tab or the labels");

// One top clip, side s: an arm outside the cradle's end and a lip that
// reaches in over the phone's top corner, with a 45 deg gusset under it so
// it prints without support (the gusset only covers the phone's rounded
// corner). What carries the gusset differs by end:
//   left:  the slider slides out past this end at OFF, so a slim column
//          stands in FRONT of its path, from the low end cheek up to the clip;
//   right: nothing leaves this end, so the arm's front edge slopes down
//          behind the cradle to just above the USB-C plug.
clip_xt  = pl/2 - clip_reach;                           // lip's inner tip (X)
clip_yg  = clip_y0 - (w_xe - clip_xt);                  // gusset bottom, at the arm
clip_ya  = nfc_y + chan_hw + 0.6;                       // left arm's lowest point (above the slider)
clip_col = plate_t + 1.5;                               // left column's back (in front of the slider)
clip_yr  = phone_cl + phone_w/2 + 6 + 1.5;              // right arm's lowest point (above the plug)
module wall_clip(s) {
    far = 200;
    mirror([s < 0 ? 1 : 0, 0, 0]) {
        translate([w_xe, 0, 0]) rotate([90, 0, 90]) linear_extrude(w_xh - w_xe)   // arm, in (Y, Z)
            if (s < 0) {
                polygon([[clip_ya, -far], [clip_ya, -1], [clip_y0, clip_z0],
                         [clip_y0, clip_z1], [clip_y1, clip_z1], [clip_y1, -far]]);
                translate([wall_cheek_y - 1, clip_col]) square([clip_y1 - wall_cheek_y + 1, clip_z1 - clip_col]);
            } else
                polygon([[clip_yr, -far], [clip_yr, -1], [clip_yg, clip_z0],
                         [clip_yg, clip_z1], [clip_y1, clip_z1], [clip_y1, -far]]);
        translate([0, 0, clip_z0]) linear_extrude(wclip_t)                         // lip + gusset
            polygon([[clip_xt, clip_y1], [clip_xt, clip_y0], [w_xe, clip_yg],
                     [w_xh, clip_yg], [w_xh, clip_y1]]);
    }
}
clip_slope = atan2(clip_yg - clip_yr, clip_z0 + 1);    // right arm's front edge, from horizontal (as printed)
echo(str("WALL CLIPS: right arm slope ", clip_slope, " deg; left column ", clip_col - plate_t,
         " mm in front of the slider"));
assert(clip_slope >= 40, "right clip arm too shallow to print without support");
assert(clip_ya < clip_y0, "left clip arm has no room above the slider");

module wall_bracket_world() {
    xl = -w_xh;  W = 2*w_xh;  far = 200;
    difference() {
        intersection() {
            union() {
                // wall plate
                translate([xl, -wall_plate_t, 0]) cube([W, wall_plate_t, w_vtop]);
                multmatrix(wall_M()) {
                    // bottom shelf: seat + front lip, low end cheeks, contact strip
                    translate([xl, -wall - far, -far])
                        cube([W, far + wall_lip_up, far + cradle_h + stand_cl + wall_lip]);
                    translate([xl, -wall - far, -far]) cube([W, far + wall + wall_cheek_y, far + plate_t + pt]);
                    translate([xl, -wall - far, -far]) cube([W, far + wall + w_y_shelf, far]);
                    // upper pads at the top corners, out to the bracket's ends
                    for (s = [-1, 1]) translate([s > 0 ? w_x_pad0 : -w_xh, w_y_pad0, -far])
                        cube([w_xh - w_x_pad0, w_y_pad1 - w_y_pad0, far]);
                    for (s = [-1, 1]) wall_clip(s);
                }
            }
            translate([xl - 1, -400, 0]) cube([W + 2, 400, 400]);     // wall (u <= 0), floor (v >= 0)
        }
        // the cradle envelope: plate and end stops, then the bottom ledge and its fence
        multmatrix(wall_M()) {
            translate([-w_xe, -wall - stand_cl, -stand_cl]) cube([2*w_xe, 400, plate_t + pt + 2*stand_cl]);
            translate([-w_xe, -wall - stand_cl, -stand_cl]) cube([2*w_xe, wall + 2*stand_cl, cradle_h + 2*stand_cl]);
        }
        // countersunk screw holes, head side toward the room
        for (s = [-1, 1]) translate([s*screw_x, 0, w_scr_v]) rotate([90, 0, 0]) {
            translate([0, 0, -1]) cylinder(d = screw_d, h = wall_plate_t + 2);
            translate([0, 0, wall_plate_t - screw_head/2 + eps])
                cylinder(d1 = 0, d2 = screw_head + 2*eps, h = screw_head/2);
            translate([0, 0, wall_plate_t]) cylinder(d = screw_head, h = 50);
        }
    }
}

module wall_mount() { wall_bracket_world(); }   // prints as it hangs: bottom on the bed

// Everything that moves, in cradle coordinates, for part="wall_check".
module wall_keepout() {
    cradle_body();
    for (p = [-1, 0, 1]) translate([nfc_x + p*stop_pitch, nfc_y, 0]) slider();
    // slider body sweep, OFF to ON (it leaves the cradle's left end at OFF), 1 mm behind
    translate([nfc_x - stop_pitch - slider_len/2, nfc_y - chan_hw, -1])
        cube([slider_len + 2*stop_pitch, 2*chan_hw, plate_t + 1]);
    // stem and tab sweep
    translate([-notch_hl, ry0, -1]) cube([2*notch_hl, plate_top + tab_h - ry0, plate_t + pt + tab_fwd + 1]);
    // band strands behind the plate, slot to the far notch of the stem, at OFF / center / ON
    for (s = [-1, 1], p = [-1, 0, 1]) hull() {
        translate([s*band_pin_x, band_y, -1.5]) sphere(r = 1.5, $fn = 16);
        translate([p*stop_pitch - s*(stem_w/2 - mast_notch), band_y, -1.5]) sphere(r = 1.5, $fn = 16);
    }
    // phone at rest, and lifted under the clips to load it
    for (dy = [0, lip_t + 0.5]) translate([-phone_l/2, phone_cl + dy, plate_t]) cube([phone_l, phone_w, phone_t]);
    // the way in from the front, between and below the clips
    translate([-clip_xt, phone_cl, plate_t]) cube([2*clip_xt, phone_w - clip_overlap - 0.5, 100]);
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

// Plate 3: the wall mount, standing on its bottom, centered on the bed.
module print_layout_wall() {
    D = -w_umin;
    echo(str("PRINT LAYOUT (wall) ", 2*w_xh, " x ", D, " mm on a ", bed_x, " x ", bed_y, " bed"));
    assert(2*w_xh <= bed_x && D <= bed_y, "wall mount doesn't fit the bed");
    x = bed_x/2;  y = (bed_y + D)/2;
    echo(str("PLACE wall ", x, " ", y, " 0 3"));
    translate([x, y, 0]) wall_mount();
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
else if (part == "wall_check")  intersection() { wall_bracket_world(); multmatrix(wall_M()) wall_keepout(); }
else assembly();
