# Nelson's Hex-Based Game — Project Overview

This project is an OpenSCAD design of a 3D-printable hex-based board game with
modular tiles, interlocking clips, and polyiamond playing pieces.

---

## Components

### Tiles

Hexagonal board tiles, 6mm thick, 80mm diameter (40mm side length). Each tile has:

- **Base:** 4mm thick hex prism, sitting flat on the table (z=0)
- **Walls:** A grid of ridges subdividing the top surface into 24 equilateral triangles (20mm side). Walls are 2mm wide (interior), 2mm tall (1mm vertical sides + 1mm rounded top). Walls at the boundary of the hex are only 1mm wide, so that two adjacent hexes form a 2mm-wide wall.
- **Clip recesses:** T-shaped slots on the underside at each of the 6 edges, sized to receive half of an H-shaped clip. Tiles and clips both rest on the table, with each tile straddling its end of the clip.

### Clips

Separate dumbbell-shaped pieces that join adjacent tiles. Each clip:

- Sits on the table between two tiles
- Has a narrow neck (5mm × 6mm in plan) straddling the tile boundary
- Has wider heads (8mm × 1.5mm) at each end that slot into T-shaped pockets on the tile undersides
- The heads prevent radial sliding; the neck joins the heads and prevents lateral sliding
- Top edges are filleted (1mm radius) to ease tile placement

### Playing Pieces

Six polyiamonds (triangular polyominoes), each made of 1–12 "shards".
Each shard is roughly a triangular prism, made of two parts:
* *top plate*: equilateral triangle 1mm thick and 20mm on each side
* *bottom plate*: equilateral triangle 2mm thick and ~18mm on each side
The two triangles have the same orientation and are centered on each other.
The bottom plate forms a "bump" that hangs below the top plate and fits into
any of the triangular spaces between the walls of a hex tile. Shards are joined
side-to-side at their top plates to form polyiamonds. Polyiamond edges are
trimmed so they don't quite touch adjacent pieces, which leaves space for a
fingernail to grab the edge.

| Piece      | Shards | Description                          |
|------------|--------|--------------------------------------|
| Moniamond  | 1      | Single triangle                      |
| Diamond    | 2      | Rhombus (two triangles base-to-base) |
| Trapezoid  | 3      | Up-down-up row                       |
| Tetriamond | 4      | Large equilateral triangle           |
| Hexiamond  | 6      | Small hexagon                        |
| Half-hex   | 12     | Half a hexagon (fills half a tile)   |


---

## File Structure

| File          | Purpose                                                |
|---------------|--------------------------------------------------------|
| `params.scad` | All dimensions and tolerances as functions             |
| `modules.scad`| Shared shapes: `hemisphere()`, `biscuit()`, `ridge()`  |
| `tile.scad`   | Hex tile (base, walls, clip recesses)                  |
| `clip.scad`   | Dumbbell clip                                          |
| `piece.scad`  | Shard module and all six polyiamond pieces             |
| `demo.scad`   | Assembly visualization                                 |

Individual piece files for separate rendering: `moniamond.scad`, `diamond.scad`, `trapezoid.scad`, `tetriamond.scad`, `hexiamond.scad`, `half-hex.scad`. These render each piece upside-down (top face at z=0) for printing.

---

## Key Dimensions

- Hex: 80mm diameter, 40mm side, 20mm triangle side
- Tile base: 4mm
- Wall height: 2mm (1mm vertical + 1mm rounded)
- Wall width: 2mm interior, 1mm exterior
- Piece thickness: 3mm (with 2mm grooves between bumps for wall-straddling)
- Clip: 6mm tile-to-tile, 5mm perpendicular, 2mm tall

---

## Print Orientation

- **Tiles:** Base down, walls up((as used in play). Clip recesses on the underside need supports.
- **Clips:** Flat on table (as used in play).
- **Pieces:** Individual piece files render upside-down so the wider top plate is on the bed.
