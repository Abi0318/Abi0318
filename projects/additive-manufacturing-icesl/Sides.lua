dofile("Parameters.lua")
dofile("UnderCut.lua")

-- Tables to store points for sides and notches
local TopSide = {}
local BaseSide = {}
local x_valsSide = {}
local y_valsSide = {}

local TopNotch = {}
local x_valsNotch = {}
local y_valsNotch = {}

-- To insert the origin point of the side notch
table.insert(TopNotch, v(0, (-0.1*Length)-(10*c), height))

-- Computing the rest of the notch points using a superellipse
for i = 1, #anglesSideNotch do
  local thetaSideNotch = anglesSideNotch[i]
  local rSideNotch = superellipse_r(thetaSideNotch, 0.1*Length, SquarnessFactor)
  local xSideNotch = rSideNotch * math.cos(thetaSideNotch)
  local ySideNotch = rSideNotch * math.sin(thetaSideNotch)
  x_valsNotch[#x_valsNotch + 1] = xSideNotch
  y_valsNotch[#y_valsNotch + 1] = ySideNotch
table.insert(TopNotch,v(xSideNotch,ySideNotch,height))
end

-- To Define extrusion vector pointing down and toward the center
dirNotch=v(0,Radius*a,-height)

-- To translate the notch into place, then extrude
Notch01= translate(0,Radius/(2*Required),0)*linear_extrude(dirNotch,TopNotch)

-- To rotate the notch geometry to all 4 sides of the model
Notch02=rotate(90,Z)*Notch01
Notch03=rotate(-90,Z)*Notch01
Notch04=rotate(180,Z)*Notch01

-- Insert origin point at the top face and corresponding base point
table.insert(TopSide, v(0,Radius/(2*Required)+(20*c), height))
table.insert(BaseSide,translate(0,Radius*a,0) *v(0,Radius/(2*Required)+(20*c), 0))

-- Generate the top edge points for the side using the superellipse
for i = 1, #anglesSide do
  local thetaSide = anglesSide[i]
  local rSide = superellipse_r(thetaSide, Radius, SquarnessFactor)
  local xSide = rSide * math.cos(thetaSide)
  local ySide = rSide * math.sin(thetaSide)
  x_valsSide[#x_valsSide + 1] = xSide
  y_valsSide[#y_valsSide + 1] = ySide
table.insert(TopSide,v(xSide,ySide,height))
end

-- Generate the base edge points with a scaled radius
for i = 1, #anglesSide do
  local thetaSide = anglesSide[i]
  local rSide = superellipse_r(thetaSide, RadiusBase, SquarnessFactor)
  local xSide = rSide * math.cos(thetaSide)
  local ySide = rSide * math.sin(thetaSide)
  x_valsSide[#x_valsSide + 1] = xSide
  y_valsSide[#y_valsSide + 1] = ySide
table.insert(BaseSide,v(xSide,ySide,0))
end

-- Guide channel on the side face
guides_s = {v(0.2*Length,0.53*Length,0), v(0.2*Length, 1.1*Length,0),v(-0.2*Length, 1.1*Length,0),v(-0.2*Length, 0.53*Length,0)}
dir_guide_s = v(0,0,-10)
guide_s1 = linear_extrude(dir_guide_s,guides_s)

-- Clearance cut around the guide for fit
Clearance_guides_s = {v(0.2*Length,0.62*Length,0), v(0.2*Length, 1.1*Length,0),v(-0.2*Length, 1.1*Length,0),v(-0.2*Length, 0.62*Length,0)}
dir_Clearance_guide_s = v(0,0,-0.5)
Clearance_guide_s1 = linear_extrude(dir_Clearance_guide_s,Clearance_guides_s)
--emit(Clearance_guide_s1)

--Side0= sections_extrude({BaseSide,TopSide})
-- Create side segment using base and top face, then subtract notch and undercut(HD)
Side=difference{sections_extrude({BaseSide,TopSide}),Notch01,HD}
-- Add guide slot to the side and subtract clearance for fitting
Side1= difference(union(Side,guide_s1),Clearance_guide_s1)
-- Rotate side geometry to create all four walls of the model
Side2= rotate(90,Z)*Side1
Side3= rotate(180,Z)*Side1
Side4= rotate(-90,Z)*Side1

--emit(Side1,7)
--emit(Side2,7)
--emit(Side3,7)
--emit(Side4,7)

-- Union all sides together into a single object
Sides= union{Side1,Side2,Side3,Side4}

--emit(Sides,7)