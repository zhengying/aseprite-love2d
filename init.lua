--[[
AsepriteLove2D - A Love2D port of AsepriteDotNet
Copyright (c) 2024. Licensed under the MIT license.

A comprehensive Aseprite file parser for Love2D that maintains the same granularity
as the original C# implementation while adapting output types for Love2D.
]]

---@class AsepriteLove2D
---@field AsepriteFileLoader AsepriteFileLoader
---@field AsepriteBinaryReader AsepriteBinaryReader
---@field Processor Processor
---@field Common table
local AsepriteLove2D = {}

-- Get the directory where this init.lua file is located
--- Helper function to require modules relative to this library

local path = (...):gsub("%.init$", "")

-- Helper function to require modules relative to this library using dotted require paths
local function requireLib(moduleName)
    return require(path .. ".src." .. moduleName)
end

-- Core parsing modules
---@type AsepriteFileLoader
local AsepriteFileLoader = requireLib('file_loader')
---@type AsepriteBinaryReader
local AsepriteBinaryReader = requireLib('binary_reader')

-- Data structures
local AsepriteStructures = requireLib('aseprite')

-- Make them available
AsepriteLove2D.AsepriteFileLoader = AsepriteFileLoader
AsepriteLove2D.AsepriteBinaryReader = AsepriteBinaryReader

-- Love2D-specific processors
---@type Processor
AsepriteLove2D.Processor = requireLib('processor')

-- Common utilities
---@type table
AsepriteLove2D.Common = requireLib('common')

-- Convenience functions
---@param path string
---@return Aseprite.AsepriteFile
function AsepriteLove2D.loadFile(path)
    return AsepriteFileLoader.fromFile(path)
end

---@param fileData string
---@return Aseprite.AsepriteFile
function AsepriteLove2D.loadFileData(fileData)
    return AsepriteFileLoader.fromData(fileData)
end

-- Load an Aseprite file and return a Love2D sprite object
---@param path string
---@return Processor.Sprite|nil, string|nil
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
---@param fileData string
---@return Processor.Sprite|nil
function AsepriteLove2D.loadSpriteFromData(fileData)
    local asepriteFile = AsepriteLove2D.loadFileData(fileData)
    if asepriteFile then
        return AsepriteLove2D.Processor.createSprite(asepriteFile)
    end
    return nil
end

-- Create a sprite sheet and quads from parsed Aseprite data
---@param asepriteFile Aseprite.AsepriteFile
---@param padding? integer
---@return love.Image, love.Quad[]
function AsepriteLove2D.createSpriteSheet(asepriteFile, padding)
    return AsepriteLove2D.Processor.createSpriteSheet(asepriteFile, padding)
end

-- Create animations data from parsed Aseprite data
---@param asepriteFile Aseprite.AsepriteFile
---@return table<string, Processor.Animation>
function AsepriteLove2D.createAnimations(asepriteFile)
    return AsepriteLove2D.Processor.createAnimations(asepriteFile)
end

---@param path string
---@return Aseprite.AsepriteTag[]
function AsepriteLove2D.readTags(path)
    return AsepriteLove2D.AsepriteFileLoader.readTags(path)
end

return AsepriteLove2D