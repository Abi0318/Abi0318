-- Load external geometry definitions
Side = dofile("Sides.lua")
Side = dofile("Corners.lua")

-- Screw dimensions
screw_or = 6 -- outer radius of screw
screw_ir = 3.1 -- inner radius of screw
height_h1 = 8 
height_h2 = 10
height_h3 = 20
thickness_b1 = 15
thickness_b2 = 25

-- circular Pattern parameter
starting_angle = 67.5 -- to avoid interference with other components
angle_between = 90
sc = 2.3 -- safety clearance

-- Calculate radius for circular hole pattern
r = ((1.1 * Length ) - sc)
angle1 = starting_angle
txh1 = r * cos(angle1)
tyh1 = r * sin(angle1)

-- Z-values for various screw hole heights relative to base thickness
tz1_b1 = thickness_b1 - height_h1
tz2_b1 = thickness_b1 - height_h2
tz1_b2 = (thickness_b2-thickness_b1) - height_h1
tz2_b2 = (thickness_b2-thickness_b1) - height_h2
tz2_b3 = (thickness_b2-thickness_b1) - height_h3

-- Generate points for the top base using a superellipse
local Topbase = {}
local x_valsbase = {}
local y_valsbase = {}
anglesbase = linspace(0, math.pi * 2, num_points)
table.insert(Topbase, v(0, 1.2 * Length, 0))

for i = 1, #anglesbase do
    local thetabase = anglesbase[i]
    local rbase = superellipse_r(thetabase, 1.2 * Length, 12)
    local xbase = rbase * math.cos(thetabase)
    local ybase = rbase * math.sin(thetabase)
    x_valsbase[#x_valsbase + 1] = xbase
    y_valsbase[#y_valsbase + 1] = ybase
    table.insert(Topbase, v(xbase, ybase, 0))
end

-- Corners slot cutouts
slots_c = {
    v(0.29 * Length, 0.46 * Length, 0),
    v(0.47 * Length, 0.29 * Length, 0),
    v(0.95 * Length, 0.77 * Length, 0),
    v(0.77 * Length, 0.95 * Length, 0)
}
dir_slots_c = v(0, 0, -10)
slot_c1 = linear_extrude(dir_slots_c, slots_c)
slot_c2 = rotate(180, Z) * slot_c1
slot_c3 = rotate(90, Z) * slot_c1
slot_c4 = rotate(-90, Z) * slot_c1

-- Side slot cutouts
slots_s = {
    v(0.21 * Length, 0.56 * Length, 0),
    v(0.21 * Length, 1.15*Length, 0),
    v(-0.21 * Length,1.15*Length, 0),
    v(-0.21 * Length, 0.56 * Length, 0)
}
dir_slots_s = v(0, 0, -10)
slot_s1 = linear_extrude(dir_slots_s, slots_s)
slot_s2 = rotate(180, Z) * slot_s1
slot_s3 = rotate(90, Z) * slot_s1
slot_s4 = rotate(-90, Z) * slot_s1

-- Cylindrical hole through base
dir_base1 = v(0, 0, -15)
hole1 = translate(0, 0, -20) * cylinder(0.82 * Length, 30)
hole2 = translate(0, 0, -20) * cylinder(0.82 * Length, 40)

-- Outer screw holes (CSH_od) in circular pattern
hole_1 = translate(txh1, tyh1, tz1_b1) * ccylinder(screw_or, height_h1)
hole_2 = rotate(90,Z)* hole_1
hole_3 = rotate(90,Z)* hole_2
hole_4 = rotate(90,Z)* hole_3
hole_5 = rotate(45,Z)* hole_4
CSH_od = union{hole_1, hole_2,hole_3, hole_4,hole_5}

-- Bottom base creation using same superellipse pattern
local Bottombase = {}
local x_valsBottombase = {}
local y_valsBottombase = {}
table.insert(Bottombase, v(0, 1.2 * Length, 0))

for i = 1, #anglesbase do
    local thetabase = anglesbase[i]
    local rbase = superellipse_r(thetabase, 1.2 * Length, 12)
    local xbase = rbase * math.cos(thetabase)
    local ybase = rbase * math.sin(thetabase)
    x_valsBottombase[#x_valsBottombase + 1] = xbase
    y_valsBottombase[#y_valsBottombase + 1] = ybase
    table.insert(Bottombase, v(xbase, ybase, 0))
end

-- Base extrude and subtract cylinder hole
dir_base2 = v(0, 0, -10)
base_extrude = difference({
    translate(0, 0, 10) * linear_extrude(dir_base2, Bottombase),
    hole2
})

-- Inner screw holes (CSH_id1) in same circular pattern
hole_6 = translate(txh1, tyh1, tz2_b2) * ccylinder(screw_ir, height_h2)
hole_7 = rotate(90,Z)* hole_6
hole_8 = rotate(90,Z)* hole_7
hole_9 = rotate(90,Z)* hole_8
hole_10 = rotate(45,Z)* hole_9
CSH_id1 = union{hole_6, hole_7,hole_8, hole_9,hole_10}

-- Combine outer and inner screw holes
CSH = union(CSH_od, CSH_id1)

-- Final base after subtracting holes
base = difference(base_extrude, CSH)
--emit(base)

-- Final set of holes for top base (CSH_id2)
hole_11 = translate(txh1, tyh1, tz2_b3) * ccylinder(screw_ir, height_h3)
hole_12 = rotate(90,Z)* hole_11
hole_13 = rotate(90,Z)* hole_12
hole_14 = rotate(90,Z)* hole_13
hole_15 = rotate(45,Z)* hole_14
CSH_id2 = union{hole_11,hole_12,hole_13,hole_14, hole_15}

-- Final top base creation with slots and screw holes
base1 = difference({
    linear_extrude(dir_base1, Topbase),
    slot_c1, slot_c2, slot_c3, slot_c4,
    slot_s1, slot_s2, slot_s3, slot_s4,
    hole1,CSH_id2
})
--emit(base1)

-- Combine sides and corners for further usage
Corners = union({Corner1, Corner2, Corner3, Corner4})
Sides = union({Side1, Side2, Side3, Side4})
--Combined = union({Corners, Sides})
--emit(base1, 2)


