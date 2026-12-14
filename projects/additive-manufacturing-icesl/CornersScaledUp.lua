Side= dofile("Sides.lua")
dofile("Parameters.lua")

-- For Geometric Positioning 
g=math.sqrt(2)

-- Creating Tables to store Points for the Corners
local TopCorner = {}
local BaseCorner = {}
local x_valsCorner = {}
local y_valsCorner = {}
c=0.1---- Scaling factor for tweaking precision

anglesCorner = linspace(math.atan(1/sh)-c, math.atan(sh)+c,  num_points/4)  -- To define set of angles for the corners

-- To Define 2 corner anchor points
--point1
x1CornerTop = Radius/(4.35*Required)+2*g-c
y1CornerTop = Radius/(1.68*Required)+g-c
x1CornerBase = Radius/(2.88*Required)+2*g-c
y1CornerBase = Radius/(1.52*Required)+g-c
--point2 
x2CornerTop = Radius/(1.68*Required)+g-c
y2CornerTop = Radius/(4.35*Required)+2*g-c
x2CornerBase = Radius/(1.52*Required)+g-c
y2CornerBase = Radius/(2.88*Required)+2*g-c

-- Translation to base position to define collapse position
TranslateCornerBase1= translate(Radius*a*math.sqrt(2),Radius*a*math.sqrt(2),0)
TranslateCornerBase2= translate(Radius*a*math.sqrt(2),Radius*a*math.sqrt(2),0)

-- To Insert corner anchor points into top and base face point lists
table.insert(TopCorner, v(x1CornerTop,y1CornerTop, height))
table.insert(BaseCorner, TranslateCornerBase1 *v(x1CornerBase,y1CornerBase, 0))
--assigning point2 in Tables for Corner
table.insert(TopCorner, v(x2CornerTop,y2CornerTop, height))
table.insert(BaseCorner, TranslateCornerBase2 *v(x2CornerBase,y2CornerBase, 0))

-- Create Top Face using superellipse arc points
for i = 1, #anglesCorner do
  local thetaCorner = anglesCorner[i]
  local rCorner = superellipse_r(thetaCorner, Radius, SquarnessFactor)
  local xCorner = rCorner * math.cos(thetaCorner)
  local yCorner = rCorner * math.sin(thetaCorner)
  x_valsCorner[#x_valsCorner + 1] = xCorner
  y_valsCorner[#y_valsCorner + 1] = yCorner
table.insert(TopCorner,v(xCorner,yCorner,height))
end

-- To Create Base Face using superellipse arc points
for i = 1, #anglesCorner do
  local thetaCorner = anglesCorner[i]
  local rCorner = superellipse_r(thetaCorner, RadiusBase, SquarnessFactor)
  local xCorner = rCorner * math.cos(thetaCorner)
  local yCorner = rCorner * math.sin(thetaCorner)
  x_valsCorner[#x_valsCorner + 1] = xCorner
  y_valsCorner[#y_valsCorner + 1] = yCorner
table.insert(BaseCorner,v(xCorner,yCorner,0))
end

-- To Create 3D geometry from top and base contours
Corner0 = sections_extrude({BaseCorner,TopCorner})

--emit(Corner0)
---CreatingCorner Notch

-- Creating Tables to store points for the Corner Segment Notch
local TopCnotch = {}
local x_valsCnotch = {}
local y_valsCnotch = {}

--Defining Parameters for the Corner Segment Notches
RadiusCnotch = (0.1*Length)-2*c
anglesCnotch = linspace(0,2*math.pi,num_points/100)

-- Generate top face of corner notch using superellipse
for i = 1, #anglesCnotch do
  local thetaCnotch = anglesCnotch[i]
  local rCnotch = superellipse_r(thetaCnotch, RadiusCnotch, SquarnessFactor)
  local xCnotch = rCnotch * math.cos(thetaCnotch)
  local yCnotch = rCnotch* math.sin(thetaCnotch)
  x_valsCnotch[#x_valsCnotch + 1] = xCnotch
  y_valsCnotch[#y_valsCnotch + 1] = yCnotch
table.insert(TopCnotch,v(xCnotch,yCnotch,height))
end

-- To Define extrusion direction
xVectorCornerNotch= -Radius*2*math.sqrt(2)*a

--creating a extrude direction for corner notch
dirCNotch=v(xVectorCornerNotch,0,-height)

-- Position the notch at the correct corner
translateCornerNotch = translate(-Radius/(math.sqrt(2)*2*Required)-2*g,-Radius/(math.sqrt(2)*2*Required)-2*g,0)

--Rotating corner Notch into right orientation
RotateCnotch = rotate(45,Z)

-- Final extrusion of the notch
Cnotch0= translateCornerNotch*RotateCnotch*linear_extrude(dirCNotch,TopCnotch)

--emit(Cnotch0,10)
