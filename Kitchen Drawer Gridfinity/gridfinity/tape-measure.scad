// =========================================================================
// PERFECTLY CENTERED TAPE MEASURE BIN FOR KOMELON EVOLUTION 25FT
// Compatibility: Gridfinity Rebuilt OpenSCAD v2.0+
// =========================================================================

// Pulls the master configuration script from your root directory
include <gridfinity-rebuilt-bins.scad>

grid_x = 2; // 2 units wide (84mm)
grid_y = 3; // 3 units long (126mm)
grid_z = 7; // 7 units high (51.15mm total depth)

/* [Custom Pocket Clearances] */
pocket_w = 54.0; // Width clearance for tool + belt clip
pocket_l = 94.0; // Length clearance for 3.5-inch tool body
pocket_h = 47.0; // Depth of pocket
pocket_r = 8.0;  // Rounded edge radius to fit the tape smoothly

$fn = 64; 

// 1. Declare the new v2.0 Bin Definition Object Array
my_bin = new_bin(
    grid_size   = [grid_x, grid_y],
    height_mm   = (grid_z * 7),
    include_lip = false
);
