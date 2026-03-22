// demo.scad — Visual assembly: tiles with pieces placed on the board.

use <params.scad>
use <tile.scad>
use <piece.scad>
use <clip.scad>

$fn = 32;

// ---------------------------------------------------------------------------
// Hex grid placement helper
//
// Flat-top hex tiling: neighbors are offset by hex_diameter() in the
// flat-to-flat direction. For a flat-top hex:
//   East/West neighbor: offset (±hex_flat_width, 0)
//   NE/NW/SE/SW neighbor: offset (±hex_flat_width/2, ±1.5*hex_side)
// ---------------------------------------------------------------------------

fw = hex_flat_width() + tile_slop();
row_dy = hex_side() * 1.5 + tile_slop();

module place_tile(col, row) {
    x = col * fw + (row % 2) * fw / 2;
    y = row * row_dy;
    translate([x, y, 0])
        children();
}

// ---------------------------------------------------------------------------
// Board: a small cluster of 3 tiles
// ---------------------------------------------------------------------------

color("BurlyWood") {
    place_tile(0, 0) tile();
    place_tile(1, 0) tile();
    place_tile(0, 1) tile();
}

// ---------------------------------------------------------------------------
// Place some pieces on the board for visual check.
// Pieces sit on top of the tile base (z = base_thickness), with their
// grooves engaging the walls.
// ---------------------------------------------------------------------------

pz = base_thickness();

// A moniamond on tile (0,0), near the center
color("Crimson")
    place_tile(0, 0)
    translate([0, tri_inradius(tri_side()), pz])
    moniamond();

// A diamond on tile (1,0)
color("RoyalBlue")
    place_tile(1, 0)
    translate([0, 0, pz])
    diamond();

// A trapezoid on tile (0,1)
color("ForestGreen")
    place_tile(0, 1)
    translate([0, 0, pz])
    trapezoid();

// ---------------------------------------------------------------------------
// Clip between tiles (0,0) and (1,0) at their shared edge
// The shared edge is the right edge of tile(0,0) / left edge of tile(1,0).
// The clip sits on the table, centered on the boundary.
// ---------------------------------------------------------------------------

color("DimGray") {
    clip_x = fw / 2;
    clip_y = 0;
    translate([clip_x, clip_y, 0])
        clip();
}
