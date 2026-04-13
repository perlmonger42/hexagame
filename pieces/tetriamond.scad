use <../piece.scad>
use <../params.scad>
$fn = 64;
translate([0, 0, piece_thickness()]) rotate([180, 0, 0]) tetriamond();
