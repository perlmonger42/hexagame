// modules.scad — Shared shape modules used by tile.scad and clip.scad.

// ---------------------------------------------------------------------------
// Hemisphere — upper half of a sphere, flat side down, centered at origin.
// ---------------------------------------------------------------------------

module hemisphere(r) {
    difference() {
        sphere(r = r);
        translate([0, 0, -r]) cube(2 * r, center = true);
    }
}

// ---------------------------------------------------------------------------
// Biscuit — axis-aligned box with filleted vertical edges and rounded top.
//
//   w = width (x), d = depth (y), h = height (z), r = fillet radius.
//   Centered in X and Y, base at z=0.
//
// Built as the hull of 4 thin cylinders at the lower corners (filleted
// vertical edges) and 4 hemispheres at the upper corners (rounded top).
// The fillet radius is self-limiting: clamped so it cannot exceed half
// any horizontal dimension or the full height.
// ---------------------------------------------------------------------------

module biscuit(w, d, h, r) {
    r_eff = min(r, w/2, d/2, h);

    hull() {
        for (sx = [-1, 1])
            for (sy = [-1, 1]) {
                translate([sx * (w/2 - r_eff), sy * (d/2 - r_eff), h - r_eff])
                    hemisphere(r_eff);
                translate([sx * (w/2 - r_eff), sy * (d/2 - r_eff), 0])
                    cylinder(h = 0.001, r = r_eff);
            }
    }
}

// ---------------------------------------------------------------------------
// Ridge — rounded wall segment between two 2D points.
//
//   p0, p1 = 2D endpoints [x, y]
//   r      = cross-section radius (half the wall width)
//   h      = total height above base (z=0)
//
// Each endpoint gets a cylinder (vertical sides) capped by a hemisphere
// (rounded top), then the whole thing is hulled. The fillet is always
// maximal: equal to r.
// ---------------------------------------------------------------------------

module ridge(p0, p1, r, h) {
    hull() {
        for (p = [p0, p1]) {
            translate([p[0], p[1], 0])
                cylinder(r = r, h = max(h - r, 0.001));
            translate([p[0], p[1], h - r])
                hemisphere(r);
        }
    }
}
