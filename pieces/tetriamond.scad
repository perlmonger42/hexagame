use <piece.scad>
use <params.scad>
translate([0, 0, piece_thickness()]) rotate([180, 0, 0]) tetriamond();
