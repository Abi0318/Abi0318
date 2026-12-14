-- Function to generate a list of evenly spaced values between 'a' and 'b'
function linspace(a, b, n)
  local t = {}
  if n == 1 then
    t[1] = a
    return t
  end
  local step = (b - a) / (n - 1)  -- step size between points
  for i = 0, n - 1 do
    t[#t + 1] = a + i * step -- insert each value into table
  end
  return t
end

-- Function to compute the radius of a superellipse at angle 'theta'
function superellipse_r(theta, a, n)
  local cos_term = math.pow(math.abs(math.cos(theta)), n)
  local sin_term = math.pow(math.abs(math.sin(theta)), n)
  return a / math.pow(cos_term + sin_term, 1/n)
end

-- Defining the circle parameters
  num_points = 500
 SquarnessFactor = 8  -- controls how square-like the superellipse is

-- Setting up values for collapsing the base
 Shrinkage = ui_number("Collapse",20,15,20)   --Collapse Percentage
 a= Shrinkage/100  -- convert to a decimal fraction
 Required = 1 - a  -- scaling factor for base radius
 sh = 1 / Required  -- used to calculate tangent angles for geometry
 c=0.01  -- small angle offset to prevent geometry overlap 

-- Setting up the core parameters
 height=ui_number("StrokeLength",80,50,200) -- vertical extrusion height
 L= ui_number("Length", 50,40,100)
 Length = L+3
 Radius = Length/2 -- radius derived from length for the top profile
 RadiusBase= Radius/Required  -- base radius is larger to compensate for collapse

 -- To build complete profiles
anglesBlock = linspace(0, 2*math.pi, num_points) 

-- To generate a quarter arc on one side of a rounded-square face
 anglesSide = linspace(math.atan(sh)+c, math.pi-math.atan(sh)-c, num_points/4)

 -- To generate a  set of angles for creating side notches.
 anglesSideNotch = linspace(math.atan(1)-c,math.pi-math.atan(1)+c,num_points/10)