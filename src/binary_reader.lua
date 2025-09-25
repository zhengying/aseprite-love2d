--[[
AsepriteBinaryReader - A low-level binary reader for Aseprite files in Love2D
Ported from AsepriteDotNet's AsepriteBinaryReader.cs
]]

-- Get the module path using the standard Love2D pattern
local path = (...):gsub("%.src%.binary_reader$", "")
-- Handle the case where this is called from the root
if path == "" then
    path = ""
else
    path = path .. "."
end

local Common = require(path .. 'src.common')

local AsepriteBinaryReader = {}
AsepriteBinaryReader.__index = AsepriteBinaryReader

function AsepriteBinaryReader.new(data)
    local self = setmetatable({
        data = data,
        position = 1,
        length = #data
    }, AsepriteBinaryReader)
    
    return self
end

function AsepriteBinaryReader:getPosition()
    return self.position - 1  -- Convert to 0-based indexing like C#
end

function AsepriteBinaryReader:seek(position)
    self.position = position + 1  -- Convert from 0-based to 1-based indexing
end

function AsepriteBinaryReader:skip(bytes)
    self.position = self.position + bytes
end

function AsepriteBinaryReader:isAtEnd()
    return self.position > self.length
end

function AsepriteBinaryReader:readByte()
    if self.position > self.length then
        error("End of stream reached")
    end
    
    local value = string.byte(self.data, self.position)
    self.position = self.position + 1
    return value
end

function AsepriteBinaryReader:readBytes(count)
    if count == 0 then
        return ""
    end
    
    if self.position + count - 1 > self.length then
        error("End of stream reached")
    end
    
    local result = string.sub(self.data, self.position, self.position + count - 1)
    self.position = self.position + count
    return result
end

function AsepriteBinaryReader:readWord()
    local bytes = self:readBytes(2)
    local b1, b2 = string.byte(bytes, 1, 2)
    return b1 + (b2 * 256)  -- Little endian
end

function AsepriteBinaryReader:readShort()
    local value = self:readWord()
    if value >= 32768 then
        value = value - 65536  -- Convert to signed
    end
    return value
end

function AsepriteBinaryReader:readDword()
    local bytes = self:readBytes(4)
    local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
    return b1 + (b2 * 256) + (b3 * 65536) + (b4 * 16777216)  -- Little endian
end

function AsepriteBinaryReader:readLong()
    local value = self:readDword()
    if value >= 2147483648 then
        value = value - 4294967296  -- Convert to signed
    end
    return value
end

function AsepriteBinaryReader:readFixed()
    local value = self:readLong()
    return value / 65536.0
end

function AsepriteBinaryReader:readFloat()
    -- Read 4 bytes and convert to IEEE 754 float
    local bytes = self:readBytes(4)
    local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
    
    -- Pack bytes into a 32-bit integer (little endian)
    local bits = b1 + (b2 * 256) + (b3 * 65536) + (b4 * 16777216)
    
    -- Extract IEEE 754 components
    local sign = Common.bit.rshift(bits, 31)
    local exponent = Common.bit.band(Common.bit.rshift(bits, 23), 0xFF)
    local mantissa = Common.bit.band(bits, 0x7FFFFF)
    
    -- Handle special cases
    if exponent == 0 then
        if mantissa == 0 then
            return sign == 1 and -0.0 or 0.0
        else
            -- Denormalized number
            return (sign == 1 and -1 or 1) * (mantissa / 8388608) * math.pow(2, -126)
        end
    elseif exponent == 255 then
        if mantissa == 0 then
            return sign == 1 and -math.huge or math.huge
        else
            return 0/0  -- NaN
        end
    else
        -- Normalized number
        local fraction = 1 + (mantissa / 8388608)
        return (sign == 1 and -1 or 1) * fraction * math.pow(2, exponent - 127)
    end
end

function AsepriteBinaryReader:readString()
    local length = self:readWord()
    if length == 0 then
        return ""
    end
    return self:readBytes(length)
end

function AsepriteBinaryReader:readStringWithLength(length)
    if length == 0 then
        return ""
    end
    return self:readBytes(length)
end

-- Read compressed data using zlib
function AsepriteBinaryReader:readCompressed(compressedLength)
    local compressedData = self:readBytes(compressedLength)
    
    -- Use Love2D's love.data.decompress if available
    if love and love.data and love.data.decompress then
        local success, decompressed = pcall(love.data.decompress, "data", "zlib", compressedData)
        if success then
            return decompressed
        end
    end
    
    -- Fallback: try to use a Lua zlib implementation
      local zlib = require(path .. 'src.zlib')
      return zlib.decompress(compressedData)
end

-- Read a structure of a specific size (unsafe read equivalent)
function AsepriteBinaryReader:readStruct(size)
    return self:readBytes(size)
end

-- Peek at the next byte without advancing position
function AsepriteBinaryReader:peekByte()
    if self.position > self.length then
        error("End of stream reached")
    end
    return string.byte(self.data, self.position)
end

-- Read a UUID (16 bytes)
function AsepriteBinaryReader:readUuid()
    local bytes = self:readBytes(16)
    local uuid = {}
    for i = 1, 16 do
        uuid[i] = string.byte(bytes, i)
    end
    return uuid
end

-- Read a color value based on color depth
function AsepriteBinaryReader:readColor(colorDepth)
    if colorDepth == Common.AsepriteColorDepth.RGBA then
        local r = self:readByte()
        local g = self:readByte()
        local b = self:readByte()
        local a = self:readByte()
        return Common.Rgba32.new(r, g, b, a)
    elseif colorDepth == Common.AsepriteColorDepth.Grayscale then
        local gray = self:readByte()
        local alpha = self:readByte()
        return Common.Rgba32.new(gray, gray, gray, alpha)
    elseif colorDepth == Common.AsepriteColorDepth.Indexed then
        local index = self:readByte()
        return index
    else
        error("Unknown color depth: " .. tostring(colorDepth))
    end
end

return AsepriteBinaryReader