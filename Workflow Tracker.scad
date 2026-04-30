// --- GLOBAL CONTROLS ---
num_rows = 6;           
box_mode = "tray";
render_mode = ["lid"];

// --- INDICATOR PARAMETERS ---
num_stops = 6;
stop_spacing = 15;
slider_w = 12;         
slider_len = 10;       
shelf_lip = 2;         
clearance = 0.6;       
detent_depth = 1.0;    

// --- TOOL DIMENSIONS ---
row_height = 25;       
track_width = 30;      
label_width = 80;      
base_h = 4;            
wall_h = 7;            
wall_t = 2;            
conn_depth = 3;        
total_w = track_width + label_width;

// --- HARDWARE & MAGNETS ---
mag_d = 6.2;           
mag_h = 2.1;           
pocket_wall = 1.5;     
membrane = 0.4;        
box_wall = mag_d + (pocket_wall * 2); 
floor_h = 4;           

pin_d = 5.0;           
pin_clear = 0.3;      
rounding_r = 1.5;      

$fn = 60;

// --- MATH & HELPERS ---
inner_h = ((row_height - conn_depth) * (num_rows - 1)) + row_height + 2; 
inner_w = (box_mode == "sleeve") ? ((num_rows + 1) * wall_h) + 2 : total_w + 1.5;
inner_d = (box_mode == "sleeve") ? total_w + 2 : wall_h + 1;
full_box_w = inner_w + (box_wall * 2);
full_box_h = inner_h + (box_wall * 2);

function is_selected(item, list) = len([for (i = list) if (i == item) i]) > 0;

// --- UTILITIES ---
module dovetail_shape(w, d) {
    polygon(points=[[0,0], [w,0], [w + (d/2), d], [-(d/2), d]]);
}

module rounded_body(w, l, h, r, round_top=false, round_bottom=false) {
    hull() {
        for (x = [r, w-r], y = [r, l-r]) {
            if (round_bottom) translate([x, y, r]) sphere(r=r);
            else translate([x, y, 0]) cylinder(r=r, h=0.1);
            if (round_top) translate([x, y, h-r]) sphere(r=r);
            else translate([x, y, h-0.1]) cylinder(r=r, h=0.1);
        }
    }
}

module place_magnets(target_z) {
    x_pos = [box_wall/2, full_box_w - box_wall/2];
    y_pos = (box_mode == "tray") ? [box_wall/2, full_box_h/2, full_box_h - box_wall/2] : [box_wall/2, full_box_h - box_wall/2];
    for (x = x_pos, y = y_pos) translate([x, y, target_z]) cylinder(d=mag_d, h=mag_h + 1);
}

module place_pins(target_z, d_offset=0) {
    x_pos = [box_wall/2, full_box_w - box_wall/2];
    y_pos = [full_box_h * 0.25, full_box_h * 0.75];
    for (x = x_pos, y = y_pos) translate([x, y, target_z]) sphere(d = pin_d + d_offset);
}

// --- MODULES ---
module storage_box() {
    notch_r = 8;
    difference() {
        union() {
            rounded_body(full_box_w, full_box_h, inner_d + floor_h, rounding_r, round_bottom=true);
            place_pins(inner_d + floor_h); 
        }
        translate([box_wall, box_wall, floor_h]) cube([inner_w, inner_h, inner_d + 10]);
        place_magnets(inner_d + floor_h - mag_h - membrane);
        translate([full_box_w/2, -10, inner_d + floor_h]) rotate([-90, 0, 0]) cylinder(r=notch_r, h=box_wall + 20);
        translate([full_box_w/2, full_box_h - box_wall - 10, inner_d + floor_h]) rotate([-90, 0, 0]) cylinder(r=notch_r, h=box_wall + 20);
    }
}

module storage_lid() {
    lid_thickness = mag_h + (pocket_wall * 2);
    track_len = (num_stops * stop_spacing); 
    
    difference() {
        // CHANGED: Rounded on the BOTTOM (printing face) instead of the TOP
        rounded_body(full_box_w, full_box_h, lid_thickness, rounding_r, round_bottom=true);
        
//        translate([(full_box_w - track_len)/2, full_box_h/2 - (slider_w/2 + shelf_lip), lid_thickness - 3.5]) {
//            translate([0, shelf_lip, 0.5]) cube([track_len, slider_w, 3.6]); 
//            
//            // Chamfered support-free ceiling
//            hull() {
//                translate([0, 0, -0.1]) cube([track_len, slider_w + (shelf_lip * 2), 0.1]);
//                translate([0, shelf_lip, 1.2]) cube([track_len, slider_w, 0.1]);
//            }
//            
//            for (i = [0 : num_stops-1]) {
//                translate([i * stop_spacing + (stop_spacing/2), shelf_lip, 0.6])
//                    rotate([0,0,45]) cube([detent_depth*1.5, detent_depth*1.5, 2.0], center=true);
//            }
//        }
        place_magnets(lid_thickness - mag_h - membrane); 
        place_pins(lid_thickness, d_offset = pin_clear * 2); 
    }
    
//    for (i = [0 : num_stops-1]) {
//        translate([(full_box_w - track_len)/2 + (i * stop_spacing) + (stop_spacing/2) - 0.4, full_box_h/2 + (slider_w/2) + 2, lid_thickness-0.4])
//            color("red") cube([0.8, 3, 0.4]);
//    }
}

module indicator_slider() {
    color("orange") {
        cube([slider_len, slider_w + (shelf_lip * 2) - clearance, 1.2]);
        hull() {
            cube([slider_len, slider_w + (shelf_lip * 2) - clearance, 0.1]);
            translate([0, shelf_lip, 1.2]) cube([slider_len, slider_w - clearance, 0.1]);
        }
        translate([0, shelf_lip + (clearance/4), 1.2]) cube([slider_len, slider_w - clearance/2, 2.8]);
        translate([slider_len/2 - 0.4, shelf_lip + (clearance/4), 4.0]) cube([0.8, slider_w - clearance/2, 0.4]);
        translate([slider_len/2, 1.5, 0.6])
            union() {
                cube([slider_len - 3, 0.6, 1.2], center=true);
                translate([0, -0.6, 0]) rotate([0,0,45]) cube([1.2, 1.2, 1.2], center=true);
            }
    }
}

module row_module() {
    die_size = 16.5; 
    difference() {
        union() {
            cube([total_w, row_height, base_h]);
            cube([wall_t, row_height, wall_h]); 
            translate([label_width, 0, 0]) cube([wall_t, row_height, wall_h]); 
            translate([total_w - wall_t, 0, 0]) cube([wall_t, row_height, wall_h]); 
            translate([0, row_height - wall_t, 0]) cube([label_width, wall_t, wall_h]); 
            translate([0, 0, 0]) cube([label_width, wall_t, wall_h]); 
            translate([(label_width * 0.33) - 4, row_height, 0]) linear_extrude(height = base_h) dovetail_shape(8, 3);
            translate([(label_width * 0.66) - 4, row_height, 0]) linear_extrude(height = base_h) dovetail_shape(8, 3);
        }
        translate([(label_width * 0.33) - 4, 0, -0.1]) linear_extrude(height = base_h+0.2) offset(delta=clearance) dovetail_shape(8, 3);
        translate([(label_width * 0.66) - 4, 0, -0.1]) linear_extrude(height = base_h+0.2) offset(delta=clearance) dovetail_shape(8, 3);
        pocket_x = label_width + ((track_width - die_size) / 2);
        pocket_y = (row_height - die_size) / 2;
        translate([pocket_x, pocket_y, base_h - 2]) cube([die_size, die_size, 3]); 
    }
}

// --- RENDER ---
if (is_selected("box", render_mode)) storage_box();

if (is_selected("lid", render_mode)) {
    x_off = is_selected("box", render_mode) ? full_box_w + 20 : 0;
    translate([x_off, 0, 0]) {
        if (is_selected("clipper", render_mode)) {
            intersection() {
                storage_lid();
                translate([-50, full_box_h/2 - 15, -1]) cube([full_box_w + 100, 30, 20]);
            }
        } else {
            storage_lid();
        }
    }
}

if (is_selected("slider", render_mode)) {
    x_off_slider = is_selected("lid", render_mode) ? (is_selected("box", render_mode) ? full_box_w * 2 + 50 : full_box_w + 30) : 0;
    translate([x_off_slider, full_box_h/2 - (slider_w/2 + shelf_lip), 0]) indicator_slider();
}

if (is_selected("row", render_mode)) {
    y_off = (is_selected("box", render_mode) || is_selected("lid", render_mode)) ? full_box_h + 20 : 0;
    translate([0, y_off, 0]) row_module();
}
