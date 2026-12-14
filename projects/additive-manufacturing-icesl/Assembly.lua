-- Load external Lua files containing parts of the model and parameters
dofile("Sides.lua")
dofile("Corners.lua")
dofile("Parameters.lua")
dofile("CentrePinTrial.lua")
dofile("New_Base.lua")

-- To previewing individual parts

--emit(CentrePin,2)
--emit(Sides)
--emit(Corner1,8)
--emit(Corner2,8)
--emit(Corner3,8)
--emit(Corner4,8)

-- UI slider to control section view depth for visualization
xvalsec = ui_scalar("SectionView",1,1,5*Length)
-- To Define a cutting cube used for section view visualization
sec = rotate(45,Z)*translate(2*Length,0,-2*height)*cube(xvalsec,2.5*height,2.5*(Gripheight+height))
-- To Calculate diagonal offset from center based on Length parameter
Cd=a*Length
-- UI sliders for simulating motion of parts 
move= ui_scalar("Movement",0,0,height) -- Controls how far parts move 
 moveCap= ui_scalar("Remove Cap",0,0,height/2) -- Controls cap lift

-- Emit each side with a section cut applied to show internal structure during movement
emit(difference(translate(0,-0.45*Cd*move/height,0)*Side1,sec),6)
emit(difference(translate(0.45*Cd*move/height,0,0)*Side2,sec),6)
emit(difference(translate(0,0.45*Cd*move/height,0)*Side3,sec),6)
emit(difference(translate(-0.45*Cd*move/height,0,0)*Side4,sec),6)

-- Emit corners, moved diagonally outward based on the move slider, with section cutting
emit(difference(translate(Cd*move/height,Cd*move/height,0)*Corner1,sec),4)
emit(difference(translate(-Cd*move/height,Cd*move/height,0)*Corner2,sec),4)
emit(difference(translate(-Cd*move/height,-Cd*move/height,0)*Corner3,sec),4)
emit(difference(translate(Cd*move/height,-Cd*move/height,0)*Corner4,sec),4)

-- Emit center pin, moving vertically downward based on the move slider
emit(difference(translate(0,0,-move)*CentrePin,sec),7)

-- Emit base elements with section cut
emit(difference(translate(0,0,0)*base,sec), 2)
emit(difference(translate(0,0,0)*base1,sec), 1)

-- Emit "HD" component moving up based on moveCap slider
emit(difference(translate(0,0,moveCap*4)*rotate(-moveCap*(90/40),X)*HD,sec), 11)

-- Emit helper cubes to visually represent reference positions or bounding area

emit(translate(-height,-height,-Gripheight)*cube(2))

emit(translate(height,height,-Gripheight)*cube(2))
