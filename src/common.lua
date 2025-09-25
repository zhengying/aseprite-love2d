--[[
Common utilities and data structures for AsepriteLove2D
]]

local Common = {}

-- Point structure
Common.Point = {}
Common.Point.__index = Common.Point

function Common.Point.new(x, y)
    return setmetatable({
        x = x or 0,
        y = y or 0
    }, Common.Point)
end

function Common.Point:__tostring()
    return string.format("Point(%d, %d)", self.x, self.y)
end

function Common.Point:__eq(other)
    return self.x == other.x and self.y == other.y
end

-- Size structure
Common.Size = {}
Common.Size.__index = Common.Size

function Common.Size.new(width, height)
    return setmetatable({
        width = width or 0,
        height = height or 0
    }, Common.Size)
end

function Common.Size:__tostring()
    return string.format("Size(%d, %d)", self.width, self.height)
end

function Common.Size:__eq(other)
    return self.width == other.width and self.height == other.height
end

Common.Size.Empty = Common.Size.new(0, 0)

-- Rectangle structure
Common.Rectangle = {}
Common.Rectangle.__index = Common.Rectangle

function Common.Rectangle.new(x, y, width, height)
    return setmetatable({
        x = x or 0,
        y = y or 0,
        width = width or 0,
        height = height or 0
    }, Common.Rectangle)
end

function Common.Rectangle:__tostring()
    return string.format("Rectangle(%d, %d, %d, %d)", self.x, self.y, self.width, self.height)
end

function Common.Rectangle:__eq(other)
    return self.x == other.x and self.y == other.y and 
           self.width == other.width and self.height == other.height
end

function Common.Rectangle:getRight()
    return self.x + self.width
end

function Common.Rectangle:getBottom()
    return self.y + self.height
end

function Common.Rectangle:contains(x, y)
    return x >= self.x and x < self.x + self.width and
           y >= self.y and y < self.y + self.height
end

-- RGBA32 color structure
Common.Rgba32 = {}
Common.Rgba32.__index = Common.Rgba32

function Common.Rgba32.new(r, g, b, a)
    return setmetatable({
        r = r or 0,
        g = g or 0,
        b = b or 0,
        a = a or 255
    }, Common.Rgba32)
end

function Common.Rgba32:__tostring()
    return string.format("Rgba32(%d, %d, %d, %d)", self.r, self.g, self.b, self.a)
end

function Common.Rgba32:__eq(other)
    return self.r == other.r and self.g == other.g and 
           self.b == other.b and self.a == other.a
end

function Common.Rgba32:toNormalized()
    return {
        self.r / 255,
        self.g / 255,
        self.b / 255,
        self.a / 255
    }
end

function Common.Rgba32:toLove2DColor()
    return self.r / 255, self.g / 255, self.b / 255, self.a / 255
end

function Common.Rgba32:getPackedValue()
    return self.r + (self.g * 256) + (self.b * 65536) + (self.a * 16777216)
end

function Common.Rgba32.fromPackedValue(packedValue)
    local r = packedValue % 256
    local g = math.floor(packedValue / 256) % 256
    local b = math.floor(packedValue / 65536) % 256
    local a = math.floor(packedValue / 16777216) % 256
    return Common.Rgba32.new(r, g, b, a)
end

-- Aseprite color depth enumeration
Common.AsepriteColorDepth = {
    Indexed = 8,
    Grayscale = 16,
    RGBA = 32
}

-- Aseprite blend mode enumeration
Common.AsepriteBlendMode = {
    Normal = 0,
    Multiply = 1,
    Screen = 2,
    Overlay = 3,
    Darken = 4,
    Lighten = 5,
    ColorDodge = 6,
    ColorBurn = 7,
    HardLight = 8,
    SoftLight = 9,
    Difference = 10,
    Exclusion = 11,
    Hue = 12,
    Saturation = 13,
    Color = 14,
    Luminosity = 15,
    Addition = 16,
    Subtract = 17,
    Divide = 18
}

-- Aseprite loop direction enumeration
Common.AsepriteLoopDirection = {
    Forward = 0,
    Reverse = 1,
    PingPong = 2,
    PingPongReverse = 3
}

-- Utility functions
function Common.hasFlag(value, flag)
    return bit.band(value, flag) == flag
end

function Common.clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

function Common.lerp(a, b, t)
    return a + (b - a) * t
end

-- LuaJIT provides the bit module, so we can use it directly

return Common