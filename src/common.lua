--[[
Common utilities and data structures for AsepriteLove2D
]]
---@class Common

local Common = {}

-- Point structure
---@class Common.Point
---@field x integer
---@field y integer
Common.Point = {}
Common.Point.__index = Common.Point

---@param x integer
---@param y integer
---@return Common.Point
function Common.Point.new(x, y)
    return setmetatable({
        x = x or 0,
        y = y or 0
    }, Common.Point)
end

function Common.Point:__tostring()
    return string.format("Point(%d, %d)", self.x, self.y)
end

---@param other Common.Point
---@return boolean
function Common.Point:__eq(other)
    return self.x == other.x and self.y == other.y
end

-- Size structure
---@class Common.Size
---@field width integer
---@field height integer
Common.Size = {}
Common.Size.__index = Common.Size

---@param width integer
---@param height integer
---@return Common.Size
function Common.Size.new(width, height)
    return setmetatable({
        width = width or 0,
        height = height or 0
    }, Common.Size)
end

function Common.Size:__tostring()
    return string.format("Size(%d, %d)", self.width, self.height)
end

---@param other Common.Size
---@return boolean
function Common.Size:__eq(other)
    return self.width == other.width and self.height == other.height
end

Common.Size.Empty = Common.Size.new(0, 0)

-- Rectangle structure
---@class Common.Rectangle
---@field x integer
---@field y integer
---@field width integer
---@field height integer
Common.Rectangle = {}
Common.Rectangle.__index = Common.Rectangle

---@param x integer
---@param y integer
---@param width integer
---@param height integer
---@return Common.Rectangle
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

---@param other Common.Rectangle
---@return boolean
function Common.Rectangle:__eq(other)
    return self.x == other.x and self.y == other.y and 
           self.width == other.width and self.height == other.height
end

---@return integer
function Common.Rectangle:getRight()
    return self.x + self.width
end

---@return integer
function Common.Rectangle:getBottom()
    return self.y + self.height
end

---@param x integer
---@param y integer
---@return boolean
function Common.Rectangle:contains(x, y)
    return x >= self.x and x < self.x + self.width and
           y >= self.y and y < self.y + self.height
end

-- RGBA32 color structure
---@class Common.Rgba32
---@field r integer
---@field g integer
---@field b integer
---@field a integer
Common.Rgba32 = {}
Common.Rgba32.__index = Common.Rgba32

---@param r integer
---@param g integer
---@param b integer
---@param a integer
---@return Common.Rgba32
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

---@param other Common.Rgba32
---@return boolean
function Common.Rgba32:__eq(other)
    return self.r == other.r and self.g == other.g and 
           self.b == other.b and self.a == other.a
end

---@return number[]
function Common.Rgba32:toNormalized()
    return {
        self.r / 255,
        self.g / 255,
        self.b / 255,
        self.a / 255
    }
end

---@return number, number, number, number
function Common.Rgba32:toLove2DColor()
    return self.r / 255, self.g / 255, self.b / 255, self.a / 255
end

---@return integer
function Common.Rgba32:getPackedValue()
    return self.r + (self.g * 256) + (self.b * 65536) + (self.a * 16777216)
end

---@param packedValue integer
---@return Common.Rgba32
function Common.Rgba32.fromPackedValue(packedValue)
    local r = packedValue % 256
    local g = math.floor(packedValue / 256) % 256
    local b = math.floor(packedValue / 65536) % 256
    local a = math.floor(packedValue / 16777216) % 256
    return Common.Rgba32.new(r, g, b, a)
end

-- Aseprite color depth enumeration
---@alias Common.AsepriteColorDepth 8|16|32
Common.AsepriteColorDepth = {
    Indexed = 8,
    Grayscale = 16,
    RGBA = 32
}

-- Aseprite blend mode enumeration
---@alias Common.AsepriteBlendMode
---| 0  # Normal
---| 1  # Multiply
---| 2  # Screen
---| 3  # Overlay
---| 4  # Darken
---| 5  # Lighten
---| 6  # ColorDodge
---| 7  # ColorBurn
---| 8  # HardLight
---| 9  # SoftLight
---| 10 # Difference
---| 11 # Exclusion
---| 12 # Hue
---| 13 # Saturation
---| 14 # Color
---| 15 # Luminosity
---| 16 # Addition
---| 17 # Subtract
---| 18 # Divide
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
---@alias Common.AsepriteLoopDirection 0|1|2|3
Common.AsepriteLoopDirection = {
    Forward = 0,
    Reverse = 1,
    PingPong = 2,
    PingPongReverse = 3
}

-- Utility functions
---@param value integer
---@param flag integer
---@return boolean
function Common.hasFlag(value, flag)
    return bit.band(value, flag) == flag
end

---@param value number
---@param min number
---@param max number
---@return number
function Common.clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

---@param a number
---@param b number
---@param t number
---@return number
function Common.lerp(a, b, t)
    return a + (b - a) * t
end

-- This is a simplified implementation that relies on Love2D's built-in compression
-- For a full Lua implementation, you would need a more complex zlib decoder
---@param compressedData string|love.Data|userdata
---@return string|love.Data
function Common.decompress(compressedData)
    -- First try Love2D's built-in decompression
    if love and love.data and love.data.decompress then
        local success, result = pcall(love.data.decompress, "data", "zlib", compressedData)
        if success then
            return result
        end
    end
    
    -- If Love2D decompression fails, we need a fallback
    -- For now, we'll error out and suggest using a proper zlib library
    error("Zlib decompression failed. Please ensure Love2D version supports love.data.decompress or provide a zlib library.")
end

-- LuaJIT provides the bit module, so we can use it directly

return Common