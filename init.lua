--[[
AsepriteLove2D - A Lua library for loading Aseprite files in Love2D
This library provides functionality to load and parse Aseprite files, maintaining compatibility
as the original C# implementation while adapting output types for Love2D.
]]

-- Get the module path using the standard Love2D pattern
local path = (...):gsub("%.init$", "")

local AsepriteLove2D = {}

-- Core parsing modules
AsepriteLove2D.AsepriteFileLoader = require(path .. '.src.file_loader')
AsepriteLove2D.AsepriteBinaryReader = require(path .. '.src.binary_reader')

-- Data structures
AsepriteLove2D.Types = require(path .. '.src.types')
AsepriteLove2D.Document = require(path .. '.src.document')
AsepriteLove2D.Aseprite = require(path .. '.src.aseprite')

-- Love2D-specific processors
AsepriteLove2D.Processor = require(path .. '.src.processor')

-- Common utilities
AsepriteLove2D.Common = require(path .. '.src.common')

-- Convenience functions
function AsepriteLove2D.loadFile(path)
    return AsepriteLove2D.AsepriteFileLoader.fromFile(path)
end

function AsepriteLove2D.loadFileData(fileData)
    return AsepriteLove2D.AsepriteFileLoader.fromData(fileData)
end

-- Load an Aseprite file and return a Love2D sprite object
function AsepriteLove2D.loadSprite(path)
    local success, result = pcall(AsepriteLove2D.loadFile, path)
    if success and result then
        local sprite = AsepriteLove2D.Processor.createSprite(result)
        return sprite, nil
    else
        return nil, result or "Failed to load sprite"
    end
end

-- Load an Aseprite file from binary data and return a Love2D sprite object
function AsepriteLove2D.loadSpriteFromData(fileData)
    local asepriteFile = AsepriteLove2D.loadFileData(fileData)
    if asepriteFile then
        return AsepriteLove2D.Processor.createSprite(asepriteFile)
    end
    return nil
end

-- Create a sprite sheet and quads from parsed Aseprite data
function AsepriteLove2D.createSpriteSheet(asepriteFile, padding)
    return AsepriteLove2D.Processor.createSpriteSheet(asepriteFile, padding)
end

-- Create animations data from parsed Aseprite data
function AsepriteLove2D.createAnimations(asepriteFile)
    return AsepriteLove2D.Processor.createAnimations(asepriteFile)
end

function AsepriteLove2D.readTags(path)
    return AsepriteLove2D.AsepriteFileLoader.readTags(path)
end

return AsepriteLove2D