dofile("Parameters.lua")

-- To define Angular Ranges for Superellipse
 anglesSide = linspace(math.atan(sh), math.pi-math.atan(sh), num_points/4)
-- To generates angles to define a notch shape
anglesSideNotch = linspace(math.atan(1)+c,math.pi-math.atan(1)-c,num_points/10)

-- Tables to Store Points for the Sides
local TopSide = {}
local BaseSide = {}
local x_valsSide = {}
local y_valsSide = {}

-- Tables to store points for the Side Notch
local TopNotch = {}
local x_valsNotch = {}
local y_valsNotch = {}

--Starting With Side Notch
--Origin Point
table.insert(TopNotch, v(0, (-0.1*Length), height))

--To define Side Top and Base Profiles
table.insert(TopSide, v(0,Radius/(2.04*Required), height))
table.insert(BaseSide,translate(0,Radius*a,0) *v(0,Radius/(2.04*Required), 0))

--To Compute Top Face Points Using Superellipse
for i = 1, #anglesSide do
  local thetaSide = anglesSide[i]
  local rSide = superellipse_r(thetaSide, Radius, SquarnessFactor)
  local xSide = rSide * math.cos(thetaSide)
  local ySide = rSide * math.sin(thetaSide)
  x_valsSide[#x_valsSide + 1] = xSide
  y_valsSide[#y_valsSide + 1] = ySide
table.insert(TopSide,v(xSide,ySide,height))
end

-- To Compute Base Face Points Using Collapsed Superellipse
for i = 1, #anglesSide do
  local thetaSide = anglesSide[i]
  local rSide = superellipse_r(thetaSide, RadiusBase, SquarnessFactor)
  local xSide = rSide * math.cos(thetaSide)
  local ySide = rSide * math.sin(thetaSide)
  x_valsSide[#x_valsSide + 1] = xSide
  y_valsSide[#y_valsSide + 1] = ySide
table.insert(BaseSide,v(xSide,ySide,0))
end

--Extrude the Side Geometry
Side0= sections_extrude({BaseSide,TopSide})
--emit(Side0)

--Adjust Scaling Factor
 c=0.1

-- Tables to store points for the Side Notch
local TopNotch = {}
local x_valsNotch = {}
local y_valsNotch = {}

--Notch Origin Point
table.insert(TopNotch, v(0, (-0.1*Length)-c, height))

--To Compute Notch Curve Using Superellipse
for i = 1, #anglesSideNotch do
  local thetaSideNotch = anglesSideNotch[i]
  local rSideNotch = superellipse_r(thetaSideNotch, 0.095*Length, SquarnessFactor)
  local xSideNotch = rSideNotch * math.cos(thetaSideNotch)
  local ySideNotch = rSideNotch * math.sin(thetaSideNotch)
  x_valsNotch[#x_valsNotch + 1] = xSideNotch
  y_valsNotch[#y_valsNotch + 1] = ySideNotch
table.insert(TopNotch,v(xSideNotch,ySideNotch,height))
end


--Extruding the Notch and Positioning It
dirNotch=v(0,Radius*a,-height)
Notch1= translate(0,Radius/(2*Required)+c,0)*linear_extrude(dirNotch,TopNotch) --Moves the notch shape into position before extruding
--Rotate Notch for All Sides
Notch2=rotate(90,Z)*Notch1
Notch3=rotate(-90,Z)*Notch1
Notch4=rotate(180,Z)*Notch1

--emit(Notch1)






