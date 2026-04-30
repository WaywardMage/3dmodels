//If set, creates a ring of clip_thickness at the top
top_ring=true;

//If set, creates a ring of clip_thickness at the bottom
bottom_ring=true;

//Inner Diameter of the clip
clip_ID=8;

//thickness of clip
clip_thickness=2;

//Height of the clip
clip_height=2.2;

//Gap diameter
gap_diameter=clip_ID/1.5;

clip_OD=clip_ID+clip_thickness;

difference() {
  union() {
      //central neck ring
      cylinder(clip_height, d=clip_OD);
      //translate([0, 0, -1])
      //  cylinder(clip_height+2, d=clip_ID);
      //}

      if(bottom_ring) {
        // bottom disc
        translate([0, 0, -clip_thickness])
          cylinder(clip_thickness, d=clip_OD+clip_thickness);
      }
      if(top_ring) {
        //top disc
        translate([0, 0, clip_height])
          cylinder(clip_thickness, d1=clip_OD, d2=clip_OD+clip_thickness);
          //cylinder(clip_thickness, d=clip_OD+clip_thickness);
      }
  }
  union() {
    // cut-out through the center of everything
    translate([0, 0, -clip_height])
      cylinder(clip_height*3, d=clip_ID);
    //gap in the side
    translate([clip_ID/2, 0, -clip_height])
      cylinder(clip_height*3, d=gap_diameter);
  }
}
