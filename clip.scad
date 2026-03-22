// clip.scad — Dumbbell-shaped tile-to-tile clip with filleted edges.
//
// The full clip is the union of 3 biscuits: neck + two heads.
//
// Plan view (looking up from below, X = along edge, Y = across boundary):
//
//         ┌────────────┐
//         │   head A   │  clip_head_width × clip_hook_depth
//         └───┐    ┌───┘
//             │neck│      clip_neck_width × clip_neck_depth
//         ┌───┘    └───┐
//         │   head B   │  clip_head_width × clip_hook_depth
//         └────────────┘
//
// Tiles settle down from above. The T-shaped recess captures the head.
// Place clips only at tile-to-tile joints. Border edges get none.

use <params.scad>
use <modules.scad>

$fn = 24;

module clip() {
    nw = clip_neck_width();
    nd = clip_neck_depth();
    hw = clip_head_width();
    hd = clip_hook_depth();
    h  = clip_height();
    r  = clip_fillet_r();

    // Neck (full depth so the top surface is smooth across the whole clip)
    biscuit(nw, nd + 2 * hd, h, r);

    // Head A (tile-A side, y > 0)
    translate([0, nd/2 + hd/2, 0])
        biscuit(hw, hd, h, r);

    // Head B (tile-B side, y < 0)
    translate([0, -(nd/2 + hd/2), 0])
        biscuit(hw, hd, h, r);
}

// Render when opened directly
clip();
