// piece.scad — Game pieces: polyiamonds built from a triangular grid.
//
// Each piece is a list of grid cells.  _make_piece() unions the shards,
// computes the exterior trim automatically via offset(), and auto-centers
// the result.
//
// Grid coordinate system:
//
//   Position (q, r) addresses one equilateral triangle in a triangular grid.
//     x = q * tri_side() / 2
//     y = r * tri_height(tri_side())
//   Up-pointing (^) if (q + r) is even, down-pointing (v) if odd.
//
//   Within a row (same r), triangles alternate up/down and tile seamlessly.
//   Rows are spaced one triangle-height apart.
//
//
//              +-----------+-----------+-----------+
//             / \         / \         / \         /
//            /   \  0,1  /   \  2,1  /   \  4,1  /
//    r=1 . ./     \  v  /  ^  \  v  /  ^  \  v  /  ^
//          / -1,1  \   /  1,1  \   /  3,1  \   /  5,1
//         /         \ /         \ /         \ /
//        +-----------+-----------+-----------+------
//         \         / \         / \         / \
//          \  0,0  /   \  2,0  /   \  4,0  /   \  6,0
//    r=0 . .\  v  /  ^  \  v  /  ^  \  v  /  ^  \  v
//           .\   /  1,0  \   /  3,0  \   /  5,0  \
//          .  \ /         \ /         \ /         \
//         .    +-----------+-----------+-----------+
//        .       .    .      .    .      .    .
//       .       .    .      .    .      .    .
//      .       .    .      .    .      .    .
//    q=0      .    q=2    .    q=4    .    q=6
//            q=1         q=3         q=5
//
//   The trapezoid is the first three triangles on the bottom row of this
//   diagram — cells (0,0), (1,0), and (2,0):

use <params.scad>

$fn = 24;

// ---------------------------------------------------------------------------
// 2D triangle — centered at bounding-box center, point-up
// ---------------------------------------------------------------------------

function tri_vertices(s) =
    let(h = tri_height(s))
    [[0, h/2], [-s/2, -h/2], [s/2, -h/2]];

module tri_2d(s) {
    polygon(tri_vertices(s));
}

// ---------------------------------------------------------------------------
// Grid coordinate system
// ---------------------------------------------------------------------------

function _grid_pos(q, r) =
    [q * tri_side() / 2, r * tri_height(tri_side())];

function _grid_is_up(q, r) = (q + r) % 2 == 0;

// Bounding-box center of all cells (for auto-centering pieces at the origin).
function _cells_center(cells) =
    let(
        s = tri_side(),
        h = tri_height(s),
        xs = [for (c = cells) c[0] * s / 2],
        ys = [for (c = cells) c[1] * h]
    )
    [(min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2];

// ---------------------------------------------------------------------------
// Shard — the atomic building block
//
// Two-layer prism: wide top plate + narrower bottom bump.
// Origin at the bounding-box center of the top plate.
// The bump is shifted to align its centroid with the top plate's centroid
// so that wall clearance is uniform on all three sides.
//
// The top plate is NOT filleted here — adjacent shards must tile without
// gaps.  Piece-level corner rounding is applied by _trim_body instead.
// The bump IS filleted individually since bumps don't share edges.
// ---------------------------------------------------------------------------

module shard() {
    body_h = piece_body();
    groove_h = wall_height();
    fr = piece_fillet_r();

    translate([0, 0, groove_h])
        linear_extrude(body_h)
            tri_2d(tri_side());

    bump_dy = (tri_height(shard_bottom_side()) - tri_height(tri_side())) / 6;
    translate([0, bump_dy, 0])
        linear_extrude(groove_h)
            offset(r = fr) offset(r = -fr)
                tri_2d(shard_bottom_side());
}

// ---------------------------------------------------------------------------
// Grid placement helpers
// ---------------------------------------------------------------------------

module _place_shard(q, r) {
    pos = _grid_pos(q, r);
    translate([pos[0], pos[1], 0])
        rotate([0, 0, _grid_is_up(q, r) ? 0 : 180])
            shard();
}

module _cell_2d(q, r) {
    pos = _grid_pos(q, r);
    translate([pos[0], pos[1]])
        rotate([0, 0, _grid_is_up(q, r) ? 0 : 180])
            tri_2d(tri_side());
}

// ---------------------------------------------------------------------------
// Trim body — piece outline with edge gap and corner rounding
//
// Shrink by (edge_slop + fillet), then expand by fillet.  Net inward
// offset is edge_slop; convex corners are rounded to piece_fillet_r().
// ---------------------------------------------------------------------------

module _trim_body(cells) {
    fr = piece_fillet_r();
    translate([0, 0, -0.01])
        linear_extrude(piece_thickness() + 0.02)
        offset(r = fr) offset(r = -(edge_slop() + fr))
        union() {
            for (c = cells) _cell_2d(c[0], c[1]);
        }
}

// ---------------------------------------------------------------------------
// Generic piece constructor
//
// 1. Union 3D shards at grid positions.
// 2. Intersect with trim body (edge gap + corner rounding).
// 3. Auto-center the result at the origin.
// ---------------------------------------------------------------------------

module _make_piece(cells) {
    center = _cells_center(cells);
    translate([-center[0], -center[1], 0])
    intersection() {
        union() {
            for (c = cells) _place_shard(c[0], c[1]);
        }
        _trim_body(cells);
    }
}

// ---------------------------------------------------------------------------
// Piece definitions — each is just a list of (q, r) grid cells
// ---------------------------------------------------------------------------

_moniamond_cells  = [[0, 0]];

_diamond_cells    = [[0, 0], [0, -1]];

_trapezoid_cells  = [[0, 0], [1, 0], [2, 0]];

_tetriamond_cells = [[0, 0], [1, 0], [2, 0], [1, 1]];

_hexiamond_cells  = [
    [0, 0], [-1, 0], [1, 0],
    [-1, 1], [0, 1], [1, 1]
];

_half_hex_cells = [
    [-3, -1], [-2, -1], [-1, -1], [0, -1], [1, -1], [2, -1], [3, -1],
    [-2,  0], [-1,  0], [0,  0],  [1,  0], [2,  0]
];

// ---------------------------------------------------------------------------
// Public modules — same API as before
// ---------------------------------------------------------------------------

module moniamond()  { _make_piece(_moniamond_cells); }
module diamond()    { _make_piece(_diamond_cells); }
module trapezoid()  { _make_piece(_trapezoid_cells); }
module tetriamond() { _make_piece(_tetriamond_cells); }
module hexiamond()  { _make_piece(_hexiamond_cells); }
module half_hex()   { _make_piece(_half_hex_cells); }

// ---------------------------------------------------------------------------
// Render all pieces when opened directly (spread out for viewing)
// ---------------------------------------------------------------------------

spread = 50;
translate([-1.5 * spread, 0, 0]) moniamond();
translate([-0.5 * spread, 0, 0]) diamond();
translate([ 0.5 * spread, 0, 0]) trapezoid();
translate([ 1.5 * spread, 0, 0]) hexiamond();

row2_y = 50;
translate([-45, row2_y, 0]) tetriamond();
translate([ 45, row2_y, 0]) half_hex();
