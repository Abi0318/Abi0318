 dofile("Parameters.lua")
 dofile("UnderCut.lua")
--emit(Side2)
--emit(Side3)

--To create corner notch 
-- `g` is used as a general offset factor
g=math.sqrt(2)

-- Tables to hold top face points of corner notch
local TopCnotch = {}
local x_valsCnotch = {}
local y_valsCnotch = {}

--Defining Parameters for the Corner Segment Notches

-- Radius for the corner notch, adjusted by parameter `c`
RadiusCnotch = (0.1*Length)-55*c

-- Angles for the notch
anglesCnotch = linspace(0,2*math.pi,num_points/100)

-- Generate top face points for the corner notch using superellipse equation
for i = 1, #anglesCnotch do
  local thetaCnotch = anglesCnotch[i]
  local rCnotch = superellipse_r(thetaCnotch, RadiusCnotch, SquarnessFactor)
  local xCnotch = rCnotch * math.cos(thetaCnotch)
  local yCnotch = rCnotch* math.sin(thetaCnotch)
  x_valsCnotch[#x_valsCnotch + 1] = xCnotch
  y_valsCnotch[#y_valsCnotch + 1] = yCnotch
table.insert(TopCnotch,v(xCnotch,yCnotch,height))

end
-- To Extrude and Positioning of the Corner Notch
--Vectors for extrusion
xVectorCornerNotch= -Radius*2*math.sqrt(2)*a

--creating a extrude direction for corner notch
dirCNotch=v(xVectorCornerNotch,0,-height)

-- To translate and rotate the corner notch into its position
translateCornerNotch = translate(-Radius/(math.sqrt(2)*2*Required)-2*g,-Radius/(math.sqrt(2)*2*Required)-2*g,0)
RotateCnotch = rotate(45,Z)

-- To apply transform and extrude
Cnotch1= translateCornerNotch*RotateCnotch*linear_extrude(dirCNotch,TopCnotch)

-- Tables to store corner segment's top and base profiles
local TopCorner = {}
local BaseCorner = {}
local x_valsCorner = {}
local y_valsCorner = {}

--Defining angles where the corner of the square starts and ends
anglesCorner = linspace(math.atan(1/sh)+c, math.atan(sh)-c,  num_points/4)  

-- To define two custom base and top corner points 
--point1
x1CornerTop = Radius/(4.35*Required)+2*g+(5*c)
y1CornerTop = Radius/(1.68*Required)+g-(5*c)
x1CornerBase = Radius/(2.88*Required)+2*g+(5*c)
y1CornerBase = Radius/(1.52*Required)+g-(5*c)
--point2
x2CornerTop = Radius/(1.68*Required)+g+(5*c)
y2CornerTop = Radius/(4.35*Required)+2*g-(5*c)
x2CornerBase = Radius/(1.52*Required)+g+(5*c)
y2CornerBase = Radius/(2.88*Required)+2*g-(5*c)

-- Translate the base points along the diagonal
TranslateCornerBase1= translate(Radius*a*math.sqrt(2),Radius*a*math.sqrt(2),0)
TranslateCornerBase2= translate(Radius*a*math.sqrt(2),Radius*a*math.sqrt(2),0)

-- Adding to point tables
table.insert(TopCorner, v(x1CornerTop,y1CornerTop, height))
table.insert(BaseCorner, TranslateCornerBase1 *v(x1CornerBase,y1CornerBase, 0))

--assigning point2 in Tables for Corner
table.insert(TopCorner, v(x2CornerTop,y2CornerTop, height))
table.insert(BaseCorner, TranslateCornerBase2 *v(x2CornerBase,y2CornerBase, 0))

-- Top face superellipse corner profile
for i = 1, #anglesCorner do
  local thetaCorner = anglesCorner[i]
  local rCorner = superellipse_r(thetaCorner, Radius, SquarnessFactor)
  local xCorner = rCorner * math.cos(thetaCorner)
  local yCorner = rCorner * math.sin(thetaCorner)
  x_valsCorner[#x_valsCorner + 1] = xCorner
  y_valsCorner[#y_valsCorner + 1] = yCorner
table.insert(TopCorner,v(xCorner,yCorner,height))
end

-- Base face superellipse corner profile
for i = 1, #anglesCorner do
  local thetaCorner = anglesCorner[i]
  local rCorner = superellipse_r(thetaCorner, RadiusBase, SquarnessFactor)
  local xCorner = rCorner * math.cos(thetaCorner)
  local yCorner = rCorner * math.sin(thetaCorner)
  x_valsCorner[#x_valsCorner + 1] = xCorner
  y_valsCorner[#y_valsCorner + 1] = yCorner
table.insert(BaseCorner,v(xCorner,yCorner,0))
end

-- Extrude top and base corner profiles
Corner0 = sections_extrude({BaseCorner,TopCorner})

-- To Define vectors and guides used for alignment or mating
guides_c = {v(0.45*Length,0.52*Length,0), v(0.52*
Length, 0.45*Length,0),v(0.9*Length,0.76*Length,0),v(0.76*Length,0.9*Length,0)}
Clearance_guides_c = {v(0.498*Length,0.649*Length,0), v(0.649*Length, 0.498*Length,0),v(0.9*Length,0.76*Length,0),v(0.76*Length,0.9*Length,0)}

-- To Extrude guides downward
dir_guide_c = v(0,0,-10)
dir_Clearance_guide_c = v(0,0,-0.5)
guide_c1 = linear_extrude(dir_guide_c,guides_c)
Clearance_guides_c1=linear_extrude(dir_Clearance_guide_c,Clearance_guides_c)
--emit(guide1)

-- To create second rotated guide
guide_c2 = rotate(180,Z)*guide_c1
Clearance_guides_c2 = rotate(180,Z)*Clearance_guides_c1
--emit(Clearance_guides_c2)

-- Combine rotated superellipse corner, notch, and guide; subtract HD and clearance
Corner1=difference{union({rotate(180,Z)*sections_extrude({BaseCorner,TopCorner}),Cnotch1,guide_c2 }),HD,Clearance_guides_c2}
-- Create the other 3 corners by rotating the first corner
Corner2=rotate(90,Z)*Corner1
Corner3=rotate(180,Z)*Corner1
Corner4=rotate(-90,Z)*Corner1



-- Union of all corners for full assembly
Corner = union{Corner1,Corner2,Corner3,Corner4}
--emit(Corner1,2)
--emit(Corner2,2)
--emit(Corner3,2)
--emit(Corner4,2)


--emit(Corner)