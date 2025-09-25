--[[
AsepriteBinaryReader - A low-level binary reader for Aseprite files in Love2D
Ported from AsepriteDotNet's AsepriteBinaryReader.cs
]]

---A binary reader over a Lua string buffer with helpers for Aseprite format
---@class AsepriteBinaryReader
---@field data string        # Raw binary buffer
---@field position integer   # 1-based current position in the buffer
---@field length integer     # Total length of the buffer in bytes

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

---Create a new reader over the given binary string
---@param data string
---@return AsepriteBinaryReader
function AsepriteBinaryReader.new(data)
    local self = setmetatable({
        data = data,
        position = 1,
        length = #data
    }, AsepriteBinaryReader)
    
    return self
end

---Get current 0-based position (C#-style)
---@return integer
function AsepriteBinaryReader:getPosition()
    return self.position - 1  -- Convert to 0-based indexing like C#
end

---Seek to a 0-based position (C#-style)
---@param position integer
---@return void
function AsepriteBinaryReader:seek(position)
    self.position = position + 1  -- Convert from 0-based to 1-based indexing
end

---Advance the cursor by a number of bytes
---@param bytes integer
---@return void
function AsepriteBinaryReader:skip(bytes)
    self.position = self.position + bytes
end

---Return true if the cursor is past the end of the buffer
---@return boolean
function AsepriteBinaryReader:isAtEnd()
    return self.position > self.length
end

---Read a single byte (0..255)
---@return integer
function AsepriteBinaryReader:readByte()
    if self.position > self.length then
        error("End of stream reached")
    end
    
    local value = string.byte(self.data, self.position)
    self.position = self.position + 1
    return value
end

---Read a specific number of bytes as a string
---@param count integer
---@return string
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

---Read an unsigned 16-bit integer (little endian)
---@return integer
function AsepriteBinaryReader:readWord()
    local bytes = self:readBytes(2)
    local b1, b2 = string.byte(bytes, 1, 2)
    return b1 + (b2 * 256)  -- Little endian
end

---Read a signed 16-bit integer (little endian)
---@return integer
function AsepriteBinaryReader:readShort()
    local value = self:readWord()
    if value >= 32768 then
        value = value - 65536  -- Convert to signed
    end
    return value
end

---Read an unsigned 32-bit integer (little endian)
---@return integer
function AsepriteBinaryReader:readDword()
    local bytes = self:readBytes(4)
    local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
    return b1 + (b2 * 256) + (b3 * 65536) + (b4 * 16777216)  -- Little endian
end

---Read a signed 32-bit integer (little endian)
---@return integer
function AsepriteBinaryReader:readLong()
    local value = self:readDword()
    if value >= 2147483648 then
        value = value - 4294967296  -- Convert to signed
    end
    return value
end

---Read a 16.16 fixed-point number
---@return number
function AsepriteBinaryReader:readFixed()
    local value = self:readLong()
    return value / 65536.0
end

---Read an IEEE 754 32-bit float
---@return number
function AsepriteBinaryReader:readFloat()
    -- Read 4 bytes and convert to IEEE 754 float
    local bytes = self:readBytes(4)
    local b1, b2, b3, b4 = string.byte(bytes, 1, 4)
    
    -- Pack bytes into a 32-bit integer (little endian)
    local bits = b1 + (b2 * 256) + (b3 * 65536) + (b4 * 16777216)
    
    -- Extract IEEE 754 components
    -- Note: relies on a bit library available via Common or global 'bit'
    local sign = Common.bit and Common.bit.rshift(bits, 31) or bit.rshift(bits, 31)
    local exponent = (Common.bit and Common.bit.band(Common.bit.rshift(bits, 23), 0xFF)) or bit.band(bit.rshift(bits, 23), 0xFF)
    local mantissa = (Common.bit and Common.bit.band(bits, 0x7FFFFF)) or bit.band(bits, 0x7FFFFF)
    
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

---Read a variable-length UTF-8 string (prefixed by uint16 length)
---@return string
function AsepriteBinaryReader:readString()
    local length = self:readWord()
    if length == 0 then
        return ""
    end
    return self:readBytes(length)
end

---Read a string of a given fixed length
---@param length integer
---@return string
function AsepriteBinaryReader:readStringWithLength(length)
    if length == 0 then
        return ""
    end
    return self:readBytes(length)
end

---Read compressed data and return decompressed raw bytes
---@param compressedLength integer
---@return string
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
      return Common.decompress(compressedData)
end

---Read a sequence of raw bytes of a specific size (unsafe structure read)
---@param size integer
---@return string
function AsepriteBinaryReader:readStruct(size)
    return self:readBytes(size)
end

---Peek the next byte without advancing the cursor
---@return integer
function AsepriteBinaryReader:peekByte()
    if self.position > self.length then
        error("End of stream reached")
    end
    return string.byte(self.data, self.position)
end

---Read a 16-byte UUID as an array of integers
---@return integer[]
function AsepriteBinaryReader:readUuid()
    local bytes = self:readBytes(16)
    local uuid = {}
    for i = 1, 16 do
        uuid[i] = string.byte(bytes, i)
    end
    return uuid
end

---Read a color value based on Aseprite color depth
---@param colorDepth Common.AsepriteColorDepth
---@return Common.Rgba32|integer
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