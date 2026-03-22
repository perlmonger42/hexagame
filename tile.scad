// tile.scad — Hex tile with biscuit-based walls.
//
// Construction:
//   1. Hex prism base (4mm thick), sitting flat on table (z=0).
//   2. Wall ridges between hex vertices and edge midpoints on the top face.
//      All walls are full-width; exterior walls straddle the tile boundary.
//   3. Intersect with hex prism to trim off outside half of exterior walls.
//   4. Subtract clip recesses from the underside at each edge center.

use <params.scad>
use <modules.scad>

$fn = 32;

// ---------------------------------------------------------------------------
// Hex geometry — flat-top orientation (vertices at 0°, 60°, 120°, …)
// ---------------------------------------------------------------------------

function hex_vertices(r = hex_side()) =
    [for (i = [0:5]) hex_vertex(i, r)];

function hex_edge_midpoint(i, r = hex_side()) =
    let(v0 = hex_vertex(i, r), v1 = hex_vertex((i + 1) % 6, r))
    [(v0[0] + v1[0]) / 2, (v0[1] + v1[1]) / 2];

module hex_2d(r = hex_side()) {
    polygon(hex_vertices(r));
}

// ---------------------------------------------------------------------------
// Public module
// ---------------------------------------------------------------------------

module tile() {
    difference() {
        intersection() {
            union() {
                // Hex prism base
                linear_extrude(base_thickness())
                    hex_2d();

                // Ridge-based walls
                _all_walls();
            }

            // Clip walls to hex boundary
            _hex_boundary();
        }

        // Clip recesses on underside at each edge center
        _clip_recesses();
    }
}

// ---------------------------------------------------------------------------
// Wall construction via ridge segments
// ---------------------------------------------------------------------------

module _all_walls() {
    r = wall_width() / 2;
    h = wall_height();
    verts = hex_vertices();
    mids  = [for (i = [0:5]) hex_edge_midpoint(i)];

    translate([0, 0, base_thickness()]) {
        // Main diagonals: opposite vertices
        for (i = [0:2])
            ridge(verts[i], verts[i + 3], r, h);

        // Edge walls: adjacent vertices
        for (i = [0:5])
            ridge(verts[i], verts[(i + 1) % 6], r, h);

        // Minor diagonals: edge midpoints two apart
        for (i = [0:5])
            ridge(mids[i], mids[(i + 2) % 6], r, h);
    }
}

// ---------------------------------------------------------------------------
// Hex boundary — prism used to clip walls to the tile outline
// ---------------------------------------------------------------------------

module _hex_boundary() {
    translate([0, 0, -1])
        linear_extrude(base_thickness() + wall_height() + 2)
            hex_2d();
}

// ---------------------------------------------------------------------------
// Clip recesses — T-shaped half-clip slots on underside at each edge center
//
// Each tile edge gets the inner half of the dumbbell clip recess:
//   - A narrow neck channel from the tile edge inward
//   - A wider head pocket at the inner end (captures the clip head)
//
// The neck is narrower than the head, so the tile material on either side
// of the neck prevents the clip from sliding out once the tile is placed.
// ---------------------------------------------------------------------------

module _clip_recesses() {
    nw = clip_recess_neck_width();
    nd = clip_recess_neck_depth();
    hw = clip_recess_head_width();
    hd = clip_recess_head_depth();
    rh = clip_recess_height();

    for (i = [0:5]) {
        mid = hex_edge_midpoint(i);
        outward_angle = atan2(mid[1], mid[0]);

        translate([mid[0], mid[1], 0])
            rotate([0, 0, outward_angle + 90]) {
            // Neck channel: from tile edge inward
            translate([-nw/2, -0.01, -0.01])
                cube([nw, nd + 0.01, rh + 0.01]);

            // Head pocket: wider, at the inner end of the neck
            translate([-hw/2, nd, -0.01])
                cube([hw, hd, rh + 0.01]);
        }
    }
}

// ---------------------------------------------------------------------------
// Render when opened directly
// ---------------------------------------------------------------------------

tile();
