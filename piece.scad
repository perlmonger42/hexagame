// piece.scad — Game pieces: shard module + all 6 polyiamonds.
//
// Two-step construction:
//   1. union() fat shards (20mm top plate on smaller bottom bump)
//   2. intersection() with the piece's outline offset inward by shard_bottom_inset()
//      at groove depth, trimming piece edges for fingernail gap

use <params.scad>

$fn = 24;

// ---------------------------------------------------------------------------
// Equilateral triangle helpers (2-D, centered at centroid, point-up)
// ---------------------------------------------------------------------------

// Vertices of an equilateral triangle with given side length,
// centroid at origin, one vertex pointing up (+Y).
function tri_vertices(s) =
    let(R = tri_circumradius(s))
    [for (i = [0:2])
        let(a = 90 + 120 * i)
        [R * cos(a), R * sin(a)]
    ];

module tri_2d(s) {
    polygon(tri_vertices(s));
}

// Same triangle, point-down (rotated 180°). Used for flipped shards.
module tri_2d_down(s) {
    rotate([0, 0, 180]) tri_2d(s);
}

// ---------------------------------------------------------------------------
// Shard — the atomic building block
//
// A "fat" shard: 20mm triangle (piece_body thick) on top of 18mm triangle
// (wall_height thick). The inset creates the bump that sits between walls.
// Origin: centroid of the 20mm triangle, z=0 at the bottom.
//
// The shard is an upward-pointing equilateral triangle. To flip it (for
// alternating rows), rotate 180° around Z.
// ---------------------------------------------------------------------------

module shard() {
    body_h = piece_body();
    groove_h = wall_height();

    // Top: full 20mm triangle
    translate([0, 0, groove_h])
        linear_extrude(body_h)
            tri_2d(tri_side());

    // Bottom: 18mm triangle (inset 1mm per edge perpendicular)
    linear_extrude(groove_h)
        tri_2d(shard_bottom_side());
}

// Place a point-up shard at a given centroid position.
module shard_up(x, y) {
    translate([x, y, 0]) shard();
}

// Place a point-down shard (rotated 180°) at a given centroid position.
module shard_down(x, y) {
    translate([x, y, 0]) rotate([0, 0, 180]) shard();
}

// ---------------------------------------------------------------------------
// Exterior trim via intersection
//
// We intersect the assembled piece with a "trim body": a prism with the polyomino's
// outline inset by edge_slop().
// ---------------------------------------------------------------------------

// Trim body for a convex piece given its outline polygon (list of 2D points).
module trim_body(outline, ext_oh) {
    translate([0, 0, -0.01])
        linear_extrude(tile_thickness() + 0.02)
        offset(r = -edge_slop())
        polygon(outline);
}

// ---------------------------------------------------------------------------
// Shard centroid helpers
// ---------------------------------------------------------------------------

function _cr() = tri_inradius(tri_side());    // ~5.77
function _CR() = tri_circumradius(tri_side()); // ~11.55
function _hs() = tri_side() / 2;              // 10
function _h()  = tri_height(tri_side());       // ~17.32

// ---------------------------------------------------------------------------
// Piece: Moniamond (1 shard)
// ---------------------------------------------------------------------------

module moniamond() {
    outline = tri_vertices(tri_side());
    intersection() {
        shard();
        trim_body(outline);
    }
}

// ---------------------------------------------------------------------------
// Piece: Diamond (2 shards, base-to-base)
//
//     /\
//    /  \
//   / up \
//   \ dn /
//    \  /
//     \/
//
// Shared edge is horizontal. Up-triangle centroid at y=+cr, down at y=-cr.
// ---------------------------------------------------------------------------

module diamond() {
    cr = _cr();
    s = tri_side();
    R = _CR();

    // Outer vertices of the rhombus:
    //   top:    (0, cr + CR)    — up-shard's apex
    //   right:  (s/2, 0)        — shared edge endpoint
    //   bottom: (0, -(cr + CR)) — down-shard's apex
    //   left:   (-s/2, 0)       — shared edge endpoint
    dia_outline = [
        [0, cr + R],
        [s/2, 0],
        [0, -(cr + R)],
        [-s/2, 0]
    ];

    intersection() {
        union() {
            shard_up(0, cr);
            shard_down(0, -cr);
        }
        trim_body(dia_outline);
    }
}

// ---------------------------------------------------------------------------
// Piece: Trapezoid / Triamond (3 shards)
//
// Up-down-up in a row, forming a trapezoid. The down-shard nestles into
// the gap between the two up-shards.
//
//        +---------+
//       / \       / \
//      /   \  2  /   \
//     /  1  \   /  3  \
//    /       \ /       \
//   +---------+---------+
//
// Centroids:
//   Shard 1 (up):   (-s/2, -s√3/12)
//   Shard 2 (down):  (0,    s√3/12)
//   Shard 3 (up):   (s/2,  -s√3/12)
//
// (Centered so the trapezoid's geometric center is at the origin.)
// ---------------------------------------------------------------------------

module trapezoid() {
    s = tri_side();
    cr = _cr();
    CR = _CR();

    // Centroid y-offsets (centered so trapezoid's geometric center is at origin)
    y_up   = -s * sqrt(3) / 12;
    y_down =  s * sqrt(3) / 12;

    // All top vertices/edges meet at y = s√3/4; all bottom at y = -s√3/4.
    top_y = s * sqrt(3) / 4;
    bot_y = -top_y;

    trap_outline = [
        [-s/2, top_y],    // shard 1 top
        [s/2, top_y],     // shard 3 top
        [s, bot_y],       // shard 3 bottom-right
        [-s, bot_y]       // shard 1 bottom-left
    ];

    intersection() {
        union() {
            shard_up(-s/2, y_up);
            shard_down(0, y_down);
            shard_up(s/2, y_up);
        }
        trim_body(trap_outline);
    }
}

// ---------------------------------------------------------------------------
// Piece: Tetriamond (4 shards — 40mm equilateral triangle)
//
// Large point-up triangle made of 4 shards:
//   Top: 1 up-shard
//   Bottom row: up, down, up (left to right)
// Medial triangle (center) is the down-shard.
// ---------------------------------------------------------------------------

module tetriamond() {
    s = tri_side();
    cr = _cr();
    CR = _CR();

    // Large triangle (side 2s) centroid at origin.
    R_big = tri_circumradius(2 * s);
    r_big = tri_inradius(2 * s);

    // Shard centroids, positioned so each shard's outer vertex
    // aligns with the corresponding vertex of the large triangle.
    top_y = R_big - CR;          // top shard (up)
    bl_x = -s/2;                 // bottom-left shard (up)
    bl_y = -r_big + cr;
    br_x = s/2;                  // bottom-right shard (up, mirror)
    br_y = bl_y;
    c_y = 0;                     // center shard (down, medial triangle)

    // Outline: large equilateral triangle
    big_outline = tri_vertices(2 * s);

    intersection() {
        union() {
            shard_up(0, top_y);
            shard_down(0, c_y);
            shard_up(bl_x, bl_y);
            shard_up(br_x, br_y);
        }
        trim_body(big_outline);
    }
}

// ---------------------------------------------------------------------------
// Piece: Half-Hex / Dodeciamond (12 shards filling upper half of hex)
//
// The horizontal diameter (0° axis) splits the hex. Upper half = 12 shards.
// We generate all 24 shard positions via sector subdivision, keep those
// with centroid y > 0.
// ---------------------------------------------------------------------------

module half_hex() {
    // Outline: upper half of hex
    //   Vertices: (40,0), (20, 34.64), (-20, 34.64), (-40, 0)
    hh_outline = [
        for (i = [0:3]) hex_vertex(i)
    ];

    intersection() {
        union() {
            for (pos = _half_hex_positions())
                if (pos[2] > 0)
                    shard_up(pos[0], pos[1]);
                else
                    shard_down(pos[0], pos[1]);
        }
        trim_body(hh_outline);
    }
}

function _all_shard_positions() =
    [for (sector = [0:5]) each _sector_shards(sector)];

function _sector_shards(sector) =
    let(
        R = hex_side(),
        a0 = sector * 60,
        a1 = (sector + 1) * 60,
        v0 = [0, 0],
        v1 = [R * cos(a0), R * sin(a0)],
        v2 = [R * cos(a1), R * sin(a1)],
        m01 = (v0 + v1) / 2,
        m02 = (v0 + v2) / 2,
        m12 = (v1 + v2) / 2,
        c0 = (v0 + m01 + m02) / 3,
        c1 = (v1 + m01 + m12) / 3,
        c2 = (v2 + m02 + m12) / 3,
        cm = (m01 + m02 + m12) / 3,
        up = (sector % 2 == 0) ? 1 : -1
    )
    [[c0[0], c0[1], up],
     [c1[0], c1[1], up],
     [c2[0], c2[1], up],
     [cm[0], cm[1], -up]];

function _half_hex_positions() =
    [for (p = _all_shard_positions()) if (p[1] > 0.01) p];

// ---------------------------------------------------------------------------
// Piece: Hexiamond (6 shards forming a small hexagon)
//
// 6 triangles with one VERTEX at the center, radiating outward.
// Each shard's centroid is at distance CR from center, at angles
// 30°, 90°, 150°, 210°, 270°, 330°. Even indices are up, odd are down.
// ---------------------------------------------------------------------------

module hexiamond() {
    s = tri_side();
    CR = _CR();

    // Outline: regular hexagon of side s
    hex_outline = [for (i = [0:5]) let(a = 60*i) [s * cos(a), s * sin(a)]];

    intersection() {
        union() {
            for (i = [0:5]) {
                a = 30 + 60 * i;
                cx = CR * cos(a);
                cy = CR * sin(a);
                if (i % 2 == 0)
                    shard_up(cx, cy);
                else
                    shard_down(cx, cy);
            }
        }
        trim_body(hex_outline);
    }
}

// ---------------------------------------------------------------------------
// Render all pieces when opened directly (spread out for viewing)
// ---------------------------------------------------------------------------

// Bottom row: four smaller pieces
spread = 50;
translate([-1.5 * spread, 0, 0]) moniamond();
translate([-0.5 * spread, 0, 0]) diamond();
translate([ 0.5 * spread, 0, 0]) trapezoid();
translate([ 1.5 * spread, 0, 0]) hexiamond();

// Top row: two larger pieces
row2_y = 35;
translate([-45, row2_y, 0]) tetriamond();
translate([ 45, row2_y - 10, 0]) half_hex();
