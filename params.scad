// params.scad — All dimensions as functions for correct import via `use`.

// --- Board geometry ---

function hex_diameter() = 80;
function hex_side()     = hex_diameter() / 2;   // 40
function tri_side()     = hex_side() / 2;       // 20

// Hex flat-to-flat width (distance between parallel edges)
function hex_flat_width() = hex_side() * sqrt(3); // ~69.28

// --- Tile structure ---

function wall_height()    = 2;   // 1mm vertical sides + 1mm rounded top
function wall_width()     = 2;
function base_thickness() = 4;
function tile_thickness() = base_thickness() + wall_height();

// --- Piece structure ---

function piece_thickness() = 3;   // 2mm groove + 1mm body
function piece_body()      = piece_thickness() - wall_height();
function piece_fillet_r()  = 1;   // corner rounding radius on piece triangles

// --- Tolerances (all separate, all tunable) ---

function groove_slop() = 0.25; // extra space between wall and shard bump
function edge_slop()   = 0.4;  // space for fingernail between pieces
function clip_slop()   = 0.2;  // oversize receptacle for clip to fit
function tile_slop()   = 0.2;

// --- Derived bump dimensions ---

// The amount to shrink the bottom plate of a shard relative to its top plate.
// This allows the bump to fit between walls, with a little extra space (groove_slop).
function shard_bottom_inset() = 1/2 * wall_width() + groove_slop();

// Bottom triangle ("bump") side length for a fat shard.
// Inset each edge by shard_bottom_inset() perpendicular to the edge.
// For an equilateral triangle: s' = s - 2 * d * sqrt(3), where d is perpendicular inset.
function shard_bottom_side() = tri_side() - 2 * shard_bottom_inset() * sqrt(3);

// --- Clip parameters ---
// Clip is a dumbbell/bone-shaped biscuit that sits on the table surface
// and occupies T-shaped recesses on the underside of adjacent tiles.
// The wider heads at each end prevent the clip from sliding out radially.

function clip_height()      = 2;            // how tall the clip rises from the table (z)
function clip_neck_width()  = 2 * 5;        // neck width along the shared edge (x)
function clip_depth()       = 2 * 6 + 0.4;  // total depth in tile-to-tile direction (y)
function clip_hook_extra()  = 2 * 1.5;      // how much wider each head is per side (x)
function clip_hook_depth()  = 2 * 1.5;      // depth of each head (y)

function clip_fillet_r()    = 1.0;      // fillet radius on top edges of clip

// Derived clip dimensions
function clip_head_width()  = clip_neck_width() + 2 * clip_hook_extra();  // 8mm
function clip_neck_depth()  = clip_depth() - 2 * clip_hook_depth();       // 3mm

// Half-clip recess per tile edge (with slop).
// Each tile gets the inner half: one head pocket + half the neck channel.
function clip_recess_head_width()  = clip_head_width() + 2 * clip_slop();
function clip_recess_head_depth()  = clip_hook_depth() + clip_slop();
function clip_recess_neck_width()  = clip_neck_width() + 2 * clip_slop();
function clip_recess_neck_depth()  = clip_neck_depth() / 2 + clip_slop();
function clip_recess_height()      = clip_height() + clip_slop();

// --- Hex vertex helper ---

// hex_vertex returns the position the vertex #i of hexagon with side length r
// that is centered on the origin. The vertices are numbered counterclockwise,
// with vertex 0 at 0°, vertex 1 at 60°, vertex 2 at 120°, ..., vertex 5 at 300°.
function hex_vertex(i, r = hex_side()) =
    let(a = 60 * i)
    [r * cos(a), r * sin(a)];

// --- Utility: equilateral triangle geometry ---

// tri_inradius returns the radius of the inscribed circle that touches all
// three sides of an equilateral triangle with the given side length.  This
// equal to the triangle's apothem: the distance from the center to the
// midpoint of a side.
function tri_inradius(s) = s * sqrt(3) / 6;

// tri_circumradius returns the radius of the circumscribed circle that touches
// all three vertices of an equilateral triangle with the given side length.
// This is informally called the triangle's radius: the distance from the
// center to a corner.
function tri_circumradius(s) = s * sqrt(3) / 3;

// tri_height returns the height of equilateral triangle with the given side length.
// This is equal to the sum of the apothem and radius.
function tri_height(s) = s * sqrt(3) / 2;
