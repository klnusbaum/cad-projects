// include instead of use, so we get the pitch
include <third-party/gridfinity-extended/modules/gridfinity_constants.scad>
use <third-party/gridfinity-extended/modules/module_gridfinity.scad>
use <third-party/gridfinity-extended/modules/module_gridfinity_baseplate.scad>

$fa = 1;
$fs = 0.4;

epsilon=0.01;
floor_height=5;
pad_interface_height=5;
wall_height=30;
wall_width=5;
wall_support_dim=9;
peg_height=5;
peg_radius=3;
peg_tolerance=0.1;
lid_height=5;

part="test_side_and_lid";

module half_cylinder_gf_radius(h, r) {
    difference() {
        cylinder(h=h, r=gf_cup_corner_radius);
        translate([-r,0,0]){
            cube([2*r,2*r,h]);
        }
    }
}

module half_rounded_cube_gf_radius(dims) {
    difference() {
        cube(dims);
        cube([gf_cup_corner_radius, gf_cup_corner_radius, dims[2]]);
        translate([dims[0]-gf_cup_corner_radius,0, 0]) {
            cube([gf_cup_corner_radius, gf_cup_corner_radius, dims[2]]);
        }
    }
    translate([gf_cup_corner_radius, gf_cup_corner_radius, 0]){
        half_cylinder_gf_radius(h=dims[2], r=gf_cup_corner_radius);
    }
    translate([dims[0]-gf_cup_corner_radius, gf_cup_corner_radius, 0]){
        half_cylinder_gf_radius(h=dims[2], r=gf_cup_corner_radius);
    }
}

module full_rounded_cube_gf_radius(dims) {
    translate([gf_cup_corner_radius, gf_cup_corner_radius,0])
    linear_extrude(dims[2])
    offset(r=gf_cup_corner_radius)
        square([dims[0]-2*gf_cup_corner_radius,dims[1]-2*gf_cup_corner_radius]);
}

module peg_hole() {
    cylinder(r=peg_radius, h=peg_height);
}

module peg() {
    cylinder(h=peg_height, r=peg_radius-peg_tolerance);
}

module lid(pad_length,pad_width) {
    translate([0,0,wall_height+pad_interface_height+peg_height]) {
        difference(){
            full_rounded_cube_gf_radius([pad_length*gf_pitch, pad_width * gf_pitch, lid_height]);
            translate([gf_pitch/2,wall_width+wall_support_dim/2,0]){
                peg_hole();
            }
            translate([gf_pitch/2, pad_width*gf_pitch - (wall_width+wall_support_dim/2),0]){
                peg_hole();
            }
            translate([pad_length*gf_pitch-(gf_pitch/2),wall_width+wall_support_dim/2,0]){
                peg_hole();
            }
            translate([pad_length*gf_pitch-(gf_pitch/2),pad_width*gf_pitch - (wall_width+wall_support_dim/2),0]){
                peg_hole();
            }
        }
        translate([0,0,lid_height-epsilon]) {
            gridfinity_baseplate(num_x=pad_length, num_y=pad_width);
        }
    }
}

module base(pad_length) {
translate([0,0,pad_interface_height])
     half_rounded_cube_gf_radius([pad_length*gf_pitch,gf_pitch,floor_height-epsilon]);
    pad_grid(pad_length,1);
}

module wall_support() {
    cube([wall_support_dim,wall_support_dim,wall_height]);
    translate([wall_support_dim/2,wall_support_dim/2,wall_height]) {
        peg();
    }
}

module wall(pad_length) {
    translate([0,0,pad_interface_height+floor_height-epsilon]) {
        half_rounded_cube_gf_radius([pad_length*gf_pitch,wall_width,wall_height]);
        translate([(gf_pitch-wall_support_dim)/2,wall_width,0]){
            wall_support();
        }
        translate([pad_length*gf_pitch-(gf_pitch+wall_support_dim)/2,wall_width,0]){
            wall_support();
        }
    }
}

module wall_fillet(pad_length) {
    translate([0,wall_width,pad_interface_height+floor_height-epsilon]) {
        difference(){
            cube([pad_length*gf_pitch,wall_support_dim,wall_support_dim]);
            translate([0,wall_support_dim,wall_support_dim]){
                rotate([0,90,0])
                cylinder(h=pad_length*gf_pitch, r=wall_support_dim);
            }
        }
    }
}

module side(pad_length) {
    base(pad_length);
    wall(pad_length);
    wall_fillet(pad_length);
}
module front_left_side() {
    side(3);
}
module front_right_side() {
    translate([3*gf_pitch,6*gf_pitch,0])
    rotate([0,0,180])
    side(3);
}
module back_left_side() {
    translate([-(4*gf_pitch), 0,0])
    side(4);
}
module back_right_side() {
    translate([0, 6*gf_pitch,0])
    rotate([0,0,180])
    side(4);
}

module front_lid() {
    lid(3,6);
}

module back_lid() {
    translate([-4*gf_pitch, 0,0])
    lid(4,6);
}

module test_narrow_front_lid() {
    lid(3,1);
}

module test_wall() {
    wall(3);
}

module test_side() {
    side(2);
}

module test_lid() {
    lid(2,1);
}

module test_side_and_lid() {
    test_side();
    test_lid();
}

module assembled() {
    front_left_side();
    front_right_side();
    back_left_side();
    back_right_side();
    front_lid();
    back_lid();
}

if (part == "front_left_side") {
    front_left_side();
} else if (part == "front_right_side") {
    front_right_side();
} else if (part == "back_left_side") {
    back_left_side();
} else if (part == "back_right_side") {
    back_right_side();
} else if (part == "front_lid") {
    front_lid();
} else if (part == "back_lid") {
    back_lid();
} else if (part == "test_narrow_front_lid") {
    test_narrow_front_lid();
} else if (part == "test_wall") {
    test_wall();
} else if (part == "test_side") {
    test_side();
} else if (part == "test_lid") {
    test_lid();
} else if (part == "test_side_and_lid") {
    test_side_and_lid();
} else {
    assembled();
}
