Side = dofile("SidesScaledUp.lua")
Corner = dofile("CornersScaledUp.lua")
--NotchS = dofile("SidesScaledNotches.Lua")

-- UI parameter to control the height of the grip
Gripheight= ui_number("Grip Height",40,10,200)

--Sides to subtract for centre pin

-- Create 4 rotated versions of Side0 
Side01=rotate(90,Z)*Side0
Side02=rotate(180,Z)*Side0
Side03=rotate(-90,Z)*Side0

-- To Combine the 4 sides into one object to be subtracted from the core block
Side00= union{Side0,Side01,Side02,Side03}
--emit(Side00)

-- Combine all 4 notches 
Notch= union{Notch1,Notch2,Notch3,Notch4}
--emit(Notch)

-- To Create 4 rotated versions of corner notch geometry (Cnotch0), and union
Cnotch01= rotate(90,Z)*Cnotch0
Cnotch02= rotate(180,Z)*Cnotch0
Cnotch03= rotate(-90,Z)*Cnotch0

Cnotch=union{Cnotch0,Cnotch01,Cnotch02,Cnotch03}
--emit(Cnotch)

-- Create 4 rotated versions of the base corner block (Corner0), and combine
Corner01 = rotate(90,Z)*Corner0
Corner02 = rotate(180,Z)*Corner0
Corner03 = rotate(-90,Z)*Corner0

Corner00 = union{Corner0,Corner01,Corner02,Corner03}
--emit(Corner00)

-- To construct the core of CentrePin based on superellipse shape

-- Empty tables to hold points and coordinates
local TopBlock = {}
local BaseBlock = {}
local x_valsBlock = {}
local y_valsBlock = {}

-- Top face of the block 
for i = 1, #anglesBlock do
  local thetaBlock = anglesBlock[i]
  local rBlock = superellipse_r(thetaBlock, Radius-2, SquarnessFactor)
  local xBlock = rBlock * math.cos(thetaBlock)
  local yBlock = rBlock* math.sin(thetaBlock)
  x_valsBlock[#x_valsBlock + 1] = xBlock
  y_valsBlock[#y_valsBlock + 1] = yBlock
table.insert(TopBlock,v(xBlock,yBlock,height))  -- Height defines top Z

end

-- Bottom face of the block
for i = 1, #anglesBlock do
  local thetaBlock = anglesBlock[i]
  local rBlock = superellipse_r(thetaBlock, RadiusBase, SquarnessFactor)
  local xBlock = rBlock * math.cos(thetaBlock)
  local yBlock = rBlock* math.sin(thetaBlock)
  x_valsBlock[#x_valsBlock + 1] = xBlock
  y_valsBlock[#y_valsBlock + 1] = yBlock

table.insert(BaseBlock,v(xBlock,yBlock,0)) -- Base at Z = 0

end

-- To extrude the block from the base to the top profile
Block=sections_extrude({BaseBlock,TopBlock})

-- To  subtract sides, corners, and corner notches from the main block to form internal cavities
CentrePinBlock = difference{Block,Side00,Corner00,Cnotch}

-- To add a vertical grip cylinder beneath the block, centered at the origin
Grip= translate(0,0,-Gripheight)*cylinder(0.3*Length,Gripheight)

-- To combine the subtracted block, notches, and grip into the final CentrePin object
CentrePin= union({CentrePinBlock,Notch,Grip})

--emit(CentrePin,3)