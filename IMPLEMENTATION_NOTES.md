# Implementation Notes — Bootstrapping Guide

This document captures design decisions, gotchas, and implementation details that matter when working on this project. Use it to orient yourself (or an AI) when returning to the codebase.

---

## Architecture

### Module Dependencies

- `params.scad` — No dependencies. Defines all dimensions as functions. Must use `function` not variables so `use` imports work correctly.
- `modules.scad` — Uses nothing. Provides `hemisphere()`, `biscuit()`, `ridge()`.
- `tile.scad` — Uses `params.scad`, `modules.scad`. Defines `hex_vertices()`, `hex_edge_midpoint()` (hex_vertex comes from params).
- `clip.scad` — Uses `params.scad`, `modules.scad`.
- `piece.scad` — Uses `params.scad` only. Piece geometry is triangle-based. **Important:** `hex_vertex()` lives in `params.scad` because `piece.scad` (half_hex) needs it and does not use `tile.scad`. Do not move it to tile.scad.

### Shared vs. Local Geometry

`hex_vertex(i, r)` is in `params.scad` because both `tile.scad` and `piece.scad` need it. `piece.scad` uses it for the half-hex outline; it does not include `tile.scad`.

---

## Hex Geometry

- **Orientation:** Vertices at 0°, 60°, 120°, 180°, 240°, 300°; top and bottom edges aligned with x axis.
- **Subdivision:** 24 equilateral triangles per tile, 20mm side. Six sectors of 4 triangles each (1 touching hex center, 3 along hex edge with alternating up/down triangles).
- **Walls:** Three families — (1) main diagonals (vertex to opposite vertex), (2) edge walls (adjacent vertices), (3) minor diagonals (edge midpoint to midpoint two edges away). All use the same cross-section; exterior walls are trimmed by the hex boundary punch.

---

## Biscuit vs. Ridge

Two distinct shapes, both in `modules.scad`:

1. **`biscuit(w, d, h, r)`** — Axis-aligned box with filleted vertical edges and rounded top. Used for clips. Built from 4 thin cylinders at lower corners + 4 hemispheres at upper corners, hulled. The fillet radius `r` is **self-limiting**: clamped to `min(r, w/2, d/2, h)` so it never exceeds half any dimension. This prevents the clip heads (1.5mm deep) from being overwhelmed by a 1mm fillet that would bulge past the base.

2. **`ridge(p0, p1, r, h)`** — Wall segment between two 2D points. Cylinder + hemisphere at each endpoint, hulled. Used for tile walls. Fillet is always maximal (equal to `r`). Not axis-aligned; defined by endpoints.

---

## Clip Design

- **Shape:** Dumbbell/H-shaped in plan. Neck spans the tile boundary; heads slot into each tile's T-shaped recess.
- **Recess geometry:** Each tile gets half a clip per edge: a narrow neck channel from the edge inward, plus a wider head pocket at the inner end. The rotation for recess placement: `outward_angle + 90` so +Y points inward from the edge midpoint.
- **Fillet:** The biscuit's self-limiting is critical. Without it, a 1mm fillet on a 1.5mm-deep head causes the hemispheres to overlap, producing a 2.5mm bulge instead of the intended size. The clip would not fit the recess.
- **Neck length:** The neck biscuit spans full depth (`nd + 2*hd`) so the top surface is smooth with no grooves where it meets the heads.

---

## Piece Construction

### Two-Step Process

1. **Fat shards:** Union of triangles with full 20mm top, 18mm bottom (inset by `shard_bottom_inset`). The bottom triangle uses `shard_bottom_side()`.
2. **Exterior trim:** Intersection with a "trim body" — full outline above the groove, inset outline (`offset(r = -ext_oh)`) in the groove zone. This trims exterior edges for fingernail access without affecting interior joins.

`ext_trim_body(outline)` uses `edge_slop()` as the inset. The trim affects base plate only.

### Shard Orientation

- Point-up: centroid at origin, vertex at +Y.
- Point-down: rotate 180° around Z. Used for alternating rows in the hex grid.
- `shard_up(x,y)` and `shard_down(x,y)` place at centroid positions.

### Piece Outlines

Each piece needs an outline polygon for the trim. Convex pieces: compute vertices directly. Half-hex: use `hex_vertex(i)` for i in [0:3] (upper half). Hexiamond: regular hexagon of side `tri_side()`.

---

## Tolerances

All in `params.scad`. Tune separately:

- `groove_slop` — Groove wider than wall so pieces fit.
- `edge_slop` — Piece edges trimmed inward so fingernail gap exists.
- `tile_slop` — Gap between adjacent tiles (for demo/grid layout).
- `clip_slop` — Recess slightly larger than clip for fit.

---

## OpenSCAD Idioms

- **Degenerate geometry in hull:** `cylinder(h=0)` produces no mesh; hull ignores it. Use `h=0.001` (or similar) when you need a 2D disc or thin slab to contribute to a hull. Same for `max(h - r, 0.001)` in ridge — if `h == r`, the cylinder would be zero height.
- **`use` vs `include`:** `use` imports modules/functions but does not run top-level statements. The render block at the bottom of `piece.scad` does not execute when another file `use`s it. Individual piece files (e.g. `moniamond.scad`) call the module directly.
- **Unicode in strings:** Be careful with curly quotes or special chars in search/replace; they can cause silent failures.

---

## Wall Cross-Section

Walls use `ridge()` with `r = wall_width() / 2` (1mm). Height is `wall_height()` (2mm). Profile: 1mm vertical cylinder, 1mm hemisphere cap. Exterior walls are full-width ridges that get trimmed to half by the hex punch — they are not a different shape, just clipped at the boundary.

---

## Print Orientation for Pieces

The individual piece files (`moniamond.scad`, etc.) apply `translate([0, 0, piece_thickness()]) rotate([180, 0, 0])` so the top face (wider) is at z=0 for printing. The groove faces up.

---

## Demo.scad

The demo has known issues: tile orientation and piece alignment with the grid may be wrong. It was deprioritized. The hex grid math for flat-top tiling is non-trivial; fixing it would require careful coordinate work.

---

## Parameter Changes to Watch

- **`wall_height()`** — Affects groove depth in pieces, wall height in tiles, trim_body, shard. Keep `piece_thickness() = wall_height() + 1` if you want 1mm body, or increase piece_thickness for a thicker body.
- **`piece_thickness()`** — Affects `piece_body()` and the trim_body body zone height.
- **Clip dimensions** — Changing `clip_hook_depth` or `clip_neck_width` requires the recess math in `_clip_recesses()` to stay in sync. The recess uses derived functions (`clip_recess_*`) that add `clip_slop()`.

---

## Tile Interlock — Alternatives Considered

The underside-clip design was chosen, but these alternatives were evaluated:

- **Pins and holes:** Simple, reliable. Downside: protrusions around board perimeter.
- **Tabs and slots:** Slide-together. Needs directional assembly.
- **Snap fit:** Secure but fatigues with repeated use.
- **Magnets:** Convenient but adds cost and complicates printing. Worth revisiting if clips prove insufficient.
