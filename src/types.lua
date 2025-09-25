--[[
Aseprite types and constants for AsepriteLove2D
Contains all the constants and enumerations used in the Aseprite file format
]]

local Types = {}

-- Magic numbers
Types.ASE_HEADER_MAGIC = 0xA5E0
Types.ASE_FRAME_MAGIC = 0xF1FA

-- Chunk types
Types.ASE_CHUNK_OLD_PALETTE1 = 0x0004
Types.ASE_CHUNK_OLD_PALETTE2 = 0x0011
Types.ASE_CHUNK_LAYER = 0x2004
Types.ASE_CHUNK_CEL = 0x2005
Types.ASE_CHUNK_CEL_EXTRA = 0x2006
Types.ASE_CHUNK_COLOR_PROFILE = 0x2007
Types.ASE_CHUNK_EXTERNAL_FILES = 0x2008
Types.ASE_CHUNK_MASK = 0x2016
Types.ASE_CHUNK_PATH = 0x2017
Types.ASE_CHUNK_TAGS = 0x2018
Types.ASE_CHUNK_PALETTE = 0x2019
Types.ASE_CHUNK_USER_DATA = 0x2020
Types.ASE_CHUNK_SLICE = 0x2022
Types.ASE_CHUNK_TILESET = 0x2023

-- Layer types
Types.ASE_LAYER_TYPE_NORMAL = 0
Types.ASE_LAYER_TYPE_GROUP = 1
Types.ASE_LAYER_TYPE_TILEMAP = 2

-- Cel types
Types.ASE_CEL_TYPE_RAW = 0
Types.ASE_CEL_TYPE_LINKED = 1
Types.ASE_CEL_TYPE_COMPRESSED = 2
Types.ASE_CEL_TYPE_COMPRESSED_TILEMAP = 3

-- Layer flags
Types.ASE_LAYER_FLAGS_VISIBLE = 1
Types.ASE_LAYER_FLAGS_EDITABLE = 2
Types.ASE_LAYER_FLAGS_LOCK_MOVEMENT = 4
Types.ASE_LAYER_FLAGS_BACKGROUND = 8
Types.ASE_LAYER_FLAGS_PREFER_LINKED_CELS = 16
Types.ASE_LAYER_FLAGS_COLLAPSED = 32
Types.ASE_LAYER_FLAGS_REFERENCE = 64

-- Slice flags
Types.ASE_SLICE_FLAGS_HAS_NINE_PATCH = 1
Types.ASE_SLICE_FLAGS_HAS_PIVOT = 2

-- Tile masks
Types.TILE_ID_MASK = 0x1fffffff
Types.TILE_FLIP_X_MASK = 0x20000000
Types.TILE_FLIP_Y_MASK = 0x40000000
Types.TILE_90CW_ROTATION_MASK = 0x80000000

-- User data flags
Types.ASE_USER_DATA_FLAGS_HAS_TEXT = 1
Types.ASE_USER_DATA_FLAGS_HAS_COLOR = 2
Types.ASE_USER_DATA_FLAGS_HAS_PROPERTIES = 4

-- Palette entry flags
Types.ASE_PALETTE_ENTRY_FLAGS_HAS_NAME = 1

-- Tileset flags
Types.ASE_TILESET_FLAGS_INCLUDE_LINK_TO_EXTERNAL = 1
Types.ASE_TILESET_FLAGS_INCLUDE_TILES_INSIDE_FILE = 2
Types.ASE_TILESET_FLAGS_ZERO_IS_NOTILE = 4

-- Chunk type names for debugging
Types.CHUNK_TYPE_NAMES = {
    [Types.ASE_CHUNK_OLD_PALETTE1] = "OLD_PALETTE1",
    [Types.ASE_CHUNK_OLD_PALETTE2] = "OLD_PALETTE2",
    [Types.ASE_CHUNK_LAYER] = "LAYER",
    [Types.ASE_CHUNK_CEL] = "CEL",
    [Types.ASE_CHUNK_CEL_EXTRA] = "CEL_EXTRA",
    [Types.ASE_CHUNK_COLOR_PROFILE] = "COLOR_PROFILE",
    [Types.ASE_CHUNK_EXTERNAL_FILES] = "EXTERNAL_FILES",
    [Types.ASE_CHUNK_MASK] = "MASK",
    [Types.ASE_CHUNK_PATH] = "PATH",
    [Types.ASE_CHUNK_TAGS] = "TAGS",
    [Types.ASE_CHUNK_PALETTE] = "PALETTE",
    [Types.ASE_CHUNK_USER_DATA] = "USER_DATA",
    [Types.ASE_CHUNK_SLICE] = "SLICE",
    [Types.ASE_CHUNK_TILESET] = "TILESET"
}

-- Layer type names for debugging
Types.LAYER_TYPE_NAMES = {
    [Types.ASE_LAYER_TYPE_NORMAL] = "NORMAL",
    [Types.ASE_LAYER_TYPE_GROUP] = "GROUP",
    [Types.ASE_LAYER_TYPE_TILEMAP] = "TILEMAP"
}

-- Cel type names for debugging
Types.CEL_TYPE_NAMES = {
    [Types.ASE_CEL_TYPE_RAW] = "RAW",
    [Types.ASE_CEL_TYPE_LINKED] = "LINKED",
    [Types.ASE_CEL_TYPE_COMPRESSED] = "COMPRESSED",
    [Types.ASE_CEL_TYPE_COMPRESSED_TILEMAP] = "COMPRESSED_TILEMAP"
}

-- Helper functions for flag checking
function Types.hasFlag(value, flag)
    return bit.band(value, flag) ~= 0
end

function Types.setFlag(value, flag)
    return bit.bor(value, flag)
end

function Types.clearFlag(value, flag)
    return bit.band(value, bit.bnot(flag))
end

-- Helper function to get chunk type name
function Types.getChunkTypeName(chunkType)
    return Types.CHUNK_TYPE_NAMES[chunkType] or string.format("UNKNOWN_0x%04X", chunkType)
end

-- Helper function to get layer type name
function Types.getLayerTypeName(layerType)
    return Types.LAYER_TYPE_NAMES[layerType] or string.format("UNKNOWN_%d", layerType)
end

-- Helper function to get cel type name
function Types.getCelTypeName(celType)
    return Types.CEL_TYPE_NAMES[celType] or string.format("UNKNOWN_%d", celType)
end

return Types