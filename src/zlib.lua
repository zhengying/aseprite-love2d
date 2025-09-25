--[[
Zlib compression utilities for AsepriteLove2D
This provides a fallback implementation when Love2D's built-in decompression is not available
]]

local bit = require("bit")
local zlib = {}

-- This is a simplified implementation that relies on Love2D's built-in compression
-- For a full Lua implementation, you would need a more complex zlib decoder
function zlib.decompress(compressedData)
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

-- Simple Adler-32 checksum implementation (used by zlib)
function zlib.adler32(data, start)
    start = start or 1
    local a = 1
    local b = 0
    local MOD_ADLER = 65521
    
    for i = start, #data do
        local byte = string.byte(data, i)
        a = (a + byte) % MOD_ADLER
        b = (b + a) % MOD_ADLER
    end
    
    return (b * 65536) + a
end

-- CRC32 implementation (also used in some compression formats)
function zlib.crc32(data, start, length)
    start = start or 1
    length = length or (#data - start + 1)
    
    -- CRC32 polynomial
    local crc = 0xFFFFFFFF
    
    -- CRC32 table (simplified version)
    local crc_table = {}
    for i = 0, 255 do
        local c = i
        for j = 1, 8 do
            if (c % 2) == 1 then
                c = bit.bxor(0xEDB88320, bit.rshift(c, 1))
            else
                c = bit.rshift(c, 1)
            end
        end
        crc_table[i] = c
    end
    
    for i = start, start + length - 1 do
        local byte = string.byte(data, i)
        crc = bit.bxor(crc_table[bit.bxor(crc, byte) % 256], bit.rshift(crc, 8))
    end
    
    return bit.bxor(crc, 0xFFFFFFFF)
end

return zlib