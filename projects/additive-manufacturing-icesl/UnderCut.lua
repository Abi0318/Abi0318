dofile("Parameters.lua")

-- Tables to store points for Hole and Undercut Geometry
--For Hole
local TopHD = {}
local BaseHD = {}
local x_valsHD = {}
local y_valsHD = {}

--For Undercut
local TopUC = {}
local BaseUC = {}
local x_valsUC = {}
local y_valsUC = {}

HoleDepth = ui_scalar("Hole Depth", 5,5,10)

-- To create Outer Flat Surface(TopHD)
for i = 1, #anglesBlock do
  local thetaBlock = anglesBlock[i]
  local rHD = superellipse_r(thetaBlock, Radius+1, SquarnessFactor)
  local xHD = rHD * math.cos(thetaBlock)
  local yHD = rHD * math.sin(thetaBlock)
  x_valsHD[#x_valsHD + 1] = xHD
  y_valsHD[#y_valsHD + 1] = yHD
table.insert(TopHD,v(xHD,yHD,height+5))
end

dirHD = v(0,0,-HoleDepth-5)
HD1 = linear_extrude(dirHD,TopHD) --forming the main cutting volume for the hole

-- To create Inner Cylinder(BaseHD)
for i = 1, #anglesBlock do
  local thetaBlock = anglesBlock[i]
  local rHD = superellipse_r(thetaBlock, Radius-2, SquarnessFactor)
  local xHD = rHD * math.cos(thetaBlock)
  local yHD = rHD * math.sin(thetaBlock)
  x_valsHD[#x_valsHD + 1] = xHD
  y_valsHD[#y_valsHD + 1] = yHD
table.insert(BaseHD,v(xHD,yHD,height))
end
HD2 = linear_extrude(dirHD,BaseHD) -- To make a hollow core


-- Tp Define Undercut via UI
UCDepth = ui_scalar("UnderCut Depth",1,0,2)
UCWidth = ui_scalar("UnderCut Width",1,1,2)
UCPos = ui_scalar("UnderCut Position",((height-HoleDepth)+height)/2,height-HoleDepth+UCWidth,height)

-- To Create Undercut Shape (TopUC)
for i = 1, #anglesBlock do
  local thetaBlock = anglesBlock[i]
  local rUC = superellipse_r(thetaBlock, Radius-2+UCDepth, SquarnessFactor)
  local xUC = rUC * math.cos(thetaBlock)
  local yUC = rUC * math.sin(thetaBlock)
  x_valsUC[#x_valsUC + 1] = xUC
  y_valsUC[#y_valsHD + 1] = yUC
table.insert(TopUC,v(xUC,yUC,UCPos))
end

-- Extruding the undercut shape downward to form a cavity on the inside wall
dirUC = v(0,0,-UCWidth)
UC = linear_extrude(dirUC,TopUC)

-- Final Hole + Undercut Shape
HD = difference{HD1,HD2,UC}
--emit(HD)