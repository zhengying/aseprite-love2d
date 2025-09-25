--[[
Main Aseprite data structures for AsepriteLove2D
Contains the core data structures that represent a loaded Aseprite file
]]

-- Get the module path using the standard Love2D pattern
local path = (...):gsub("%.src%.aseprite$", "")
-- Handle the case where this is called from the root
if path == "" then
    path = ""
else
    path = path .. "."
end

local Common = require(path .. "src.common")

local Aseprite = {}

-- AsepriteFile - Main container for all Aseprite data
Aseprite.AsepriteFile = {}
Aseprite.AsepriteFile.__index = Aseprite.AsepriteFile

function Aseprite.AsepriteFile.new(name, palette, canvasWidth, canvasHeight, colorDepth, frames, layers, tags, slices, tilesets, userData, warnings)
    return setmetatable({
        name = name or "",
        palette = palette,
        canvasWidth = canvasWidth or 0,
        canvasHeight = canvasHeight or 0,
        colorDepth = colorDepth or Common.AsepriteColorDepth.RGBA,
        frames = frames or {},
        layers = layers or {},
        tags = tags or {},
        slices = slices or {},
        tilesets = tilesets or {},
        userData = userData,
        warnings = warnings or {}
    }, Aseprite.AsepriteFile)
end

function Aseprite.AsepriteFile:getFrameCount()
    return #self.frames
end

function Aseprite.AsepriteFile:getFrame(index)
    return self.frames[index]
end

function Aseprite.AsepriteFile:getLayer(indexOrName)
    if type(indexOrName) == "number" then
        return self.layers[indexOrName]
    else
        for _, layer in ipairs(self.layers) do
            if layer.name == indexOrName then
                return layer
            end
        end
        return nil
    end
end

function Aseprite.AsepriteFile:getTag(indexOrName)
    if type(indexOrName) == "number" then
        return self.tags[indexOrName]
    else
        for _, tag in ipairs(self.tags) do
            if tag.name == indexOrName then
                return tag
            end
        end
        return nil
    end
end

function Aseprite.AsepriteFile:getSlice(indexOrName)
    if type(indexOrName) == "number" then
        return self.slices[indexOrName]
    else
        for _, slice in ipairs(self.slices) do
            if slice.name == indexOrName then
                return slice
            end
        end
        return nil
    end
end

function Aseprite.AsepriteFile:getTileset(index)
    return self.tilesets[index]
end

-- AsepriteFrame - Represents a single frame in the animation
Aseprite.AsepriteFrame = {}
Aseprite.AsepriteFrame.__index = Aseprite.AsepriteFrame

function Aseprite.AsepriteFrame.new(name, width, height, duration, cels)
    return setmetatable({
        name = name or "",
        width = width or 0,
        height = height or 0,
        duration = duration or 100, -- Default 100ms
        cels = cels or {}
    }, Aseprite.AsepriteFrame)
end

function Aseprite.AsepriteFrame:getCelCount()
    return #self.cels
end

function Aseprite.AsepriteFrame:getCel(index)
    return self.cels[index]
end

-- AsepriteLayer - Base class for all layer types
Aseprite.AsepriteLayer = {}
Aseprite.AsepriteLayer.__index = Aseprite.AsepriteLayer

function Aseprite.AsepriteLayer.new(name, layerType, flags, blendMode, opacity, childLevel, userData)
    return setmetatable({
        name = name or "",
        layerType = layerType or 0,
        flags = flags or 0,
        blendMode = blendMode or Common.AsepriteBlendMode.Normal,
        opacity = opacity or 255,
        childLevel = childLevel or 0,
        userData = userData
    }, Aseprite.AsepriteLayer)
end

function Aseprite.AsepriteLayer:isVisible()
    return Common.hasFlag(self.flags, 1) -- ASE_LAYER_FLAGS_VISIBLE
end

function Aseprite.AsepriteLayer:isEditable()
    return Common.hasFlag(self.flags, 2) -- ASE_LAYER_FLAGS_EDITABLE
end

function Aseprite.AsepriteLayer:isBackground()
    return Common.hasFlag(self.flags, 8) -- ASE_LAYER_FLAGS_BACKGROUND
end

-- AsepriteImageLayer - Layer containing image data
Aseprite.AsepriteImageLayer = {}
Aseprite.AsepriteImageLayer.__index = Aseprite.AsepriteImageLayer
setmetatable(Aseprite.AsepriteImageLayer, {__index = Aseprite.AsepriteLayer})

function Aseprite.AsepriteImageLayer.new(name, flags, blendMode, opacity, childLevel, userData)
    local layer = Aseprite.AsepriteLayer.new(name, 0, flags, blendMode, opacity, childLevel, userData) -- ASE_LAYER_TYPE_NORMAL
    return setmetatable(layer, Aseprite.AsepriteImageLayer)
end

-- AsepriteGroupLayer - Layer that groups other layers
Aseprite.AsepriteGroupLayer = {}
Aseprite.AsepriteGroupLayer.__index = Aseprite.AsepriteGroupLayer
setmetatable(Aseprite.AsepriteGroupLayer, {__index = Aseprite.AsepriteLayer})

function Aseprite.AsepriteGroupLayer.new(name, flags, blendMode, opacity, childLevel, userData)
    local layer = Aseprite.AsepriteLayer.new(name, 1, flags, blendMode, opacity, childLevel, userData) -- ASE_LAYER_TYPE_GROUP
    return setmetatable(layer, Aseprite.AsepriteGroupLayer)
end

-- AsepriteTilemapLayer - Layer containing tilemap data
Aseprite.AsepriteTilemapLayer = {}
Aseprite.AsepriteTilemapLayer.__index = Aseprite.AsepriteTilemapLayer
setmetatable(Aseprite.AsepriteTilemapLayer, {__index = Aseprite.AsepriteLayer})

function Aseprite.AsepriteTilemapLayer.new(name, flags, blendMode, opacity, childLevel, tileset, userData)
    local layer = Aseprite.AsepriteLayer.new(name, 2, flags, blendMode, opacity, childLevel, userData) -- ASE_LAYER_TYPE_TILEMAP
    layer.tileset = tileset
    return setmetatable(layer, Aseprite.AsepriteTilemapLayer)
end

-- AsepriteCel - Base class for all cel types
Aseprite.AsepriteCel = {}
Aseprite.AsepriteCel.__index = Aseprite.AsepriteCel

function Aseprite.AsepriteCel.new(layerIndex, x, y, opacity, celType, zIndex, userData)
    return setmetatable({
        layerIndex = layerIndex or 0,
        x = x or 0,
        y = y or 0,
        opacity = opacity or 255,
        celType = celType or 0,
        zIndex = zIndex or 0,
        userData = userData
    }, Aseprite.AsepriteCel)
end

-- AsepriteImageCel - Cel containing image data
Aseprite.AsepriteImageCel = {}
Aseprite.AsepriteImageCel.__index = Aseprite.AsepriteImageCel
setmetatable(Aseprite.AsepriteImageCel, {__index = Aseprite.AsepriteCel})

function Aseprite.AsepriteImageCel.new(layerIndex, x, y, opacity, zIndex, width, height, pixels, userData)
    local cel = Aseprite.AsepriteCel.new(layerIndex, x, y, opacity, 0, zIndex, userData) -- ASE_CEL_TYPE_RAW or COMPRESSED
    cel.width = width or 0
    cel.height = height or 0
    cel.pixels = pixels or {}
    return setmetatable(cel, Aseprite.AsepriteImageCel)
end

-- AsepriteLinkedCel - Cel that references another cel
Aseprite.AsepriteLinkedCel = {}
Aseprite.AsepriteLinkedCel.__index = Aseprite.AsepriteLinkedCel
setmetatable(Aseprite.AsepriteLinkedCel, {__index = Aseprite.AsepriteCel})

function Aseprite.AsepriteLinkedCel.new(layerIndex, x, y, opacity, zIndex, linkedFrame, userData)
    local cel = Aseprite.AsepriteCel.new(layerIndex, x, y, opacity, 1, zIndex, userData) -- ASE_CEL_TYPE_LINKED
    cel.linkedFrame = linkedFrame or 0
    return setmetatable(cel, Aseprite.AsepriteLinkedCel)
end

-- AsepriteTilemapCel - Cel containing tilemap data
Aseprite.AsepriteTilemapCel = {}
Aseprite.AsepriteTilemapCel.__index = Aseprite.AsepriteTilemapCel
setmetatable(Aseprite.AsepriteTilemapCel, {__index = Aseprite.AsepriteCel})

function Aseprite.AsepriteTilemapCel.new(layerIndex, x, y, opacity, zIndex, width, height, bitsPerTile, bitmaskForTileId, tiles, userData)
    local cel = Aseprite.AsepriteCel.new(layerIndex, x, y, opacity, 3, zIndex, userData) -- ASE_CEL_TYPE_COMPRESSED_TILEMAP
    cel.width = width or 0
    cel.height = height or 0
    cel.bitsPerTile = bitsPerTile or 32
    cel.bitmaskForTileId = bitmaskForTileId or 0x1fffffff
    cel.tiles = tiles or {}
    return setmetatable(cel, Aseprite.AsepriteTilemapCel)
end

-- AsepriteTag - Animation tag
Aseprite.AsepriteTag = {}
Aseprite.AsepriteTag.__index = Aseprite.AsepriteTag

function Aseprite.AsepriteTag.new(name, fromFrame, toFrame, loopDirection, repeat_, color, userData)
    return setmetatable({
        name = name or "",
        fromFrame = fromFrame or 0,
        toFrame = toFrame or 0,
        loopDirection = loopDirection or Common.AsepriteLoopDirection.Forward,
        repeat_ = repeat_ or 0,
        color = color or Common.Rgba32.new(0, 0, 0, 255),
        userData = userData
    }, Aseprite.AsepriteTag)
end

function Aseprite.AsepriteTag:getFrameCount()
    return self.toFrame - self.fromFrame + 1
end

-- AsepriteSlice - 9-slice or pivot information
Aseprite.AsepriteSlice = {}
Aseprite.AsepriteSlice.__index = Aseprite.AsepriteSlice

function Aseprite.AsepriteSlice.new(name, isNinePatch, hasPivot, keys, userData)
    return setmetatable({
        name = name or "",
        isNinePatch = isNinePatch or false,
        hasPivot = hasPivot or false,
        keys = keys or {},
        userData = userData
    }, Aseprite.AsepriteSlice)
end

-- AsepriteSliceKey - Key frame for slice
Aseprite.AsepriteSliceKey = {}
Aseprite.AsepriteSliceKey.__index = Aseprite.AsepriteSliceKey

function Aseprite.AsepriteSliceKey.new(frameNumber, bounds, ninePatch, pivot)
    return setmetatable({
        frameNumber = frameNumber or 0,
        bounds = bounds or Common.Rectangle.new(0, 0, 0, 0),
        ninePatch = ninePatch,
        pivot = pivot
    }, Aseprite.AsepriteSliceKey)
end

-- AsepriteTileset - Tileset data
Aseprite.AsepriteTileset = {}
Aseprite.AsepriteTileset.__index = Aseprite.AsepriteTileset

function Aseprite.AsepriteTileset.new(id, name, tileCount, tileWidth, tileHeight, baseIndex, pixels)
    return setmetatable({
        id = id or 0,
        name = name or "",
        tileCount = tileCount or 0,
        tileWidth = tileWidth or 0,
        tileHeight = tileHeight or 0,
        baseIndex = baseIndex or 0,
        pixels = pixels or {}
    }, Aseprite.AsepriteTileset)
end

-- AsepriteTile - Individual tile data
Aseprite.AsepriteTile = {}
Aseprite.AsepriteTile.__index = Aseprite.AsepriteTile

function Aseprite.AsepriteTile.new(id, flipX, flipY, rotate90CW)
    return setmetatable({
        id = id or 0,
        flipX = flipX or false,
        flipY = flipY or false,
        rotate90CW = rotate90CW or false
    }, Aseprite.AsepriteTile)
end

-- AsepritePalette - Color palette
Aseprite.AsepritePalette = {}
Aseprite.AsepritePalette.__index = Aseprite.AsepritePalette

function Aseprite.AsepritePalette.new(colors)
    return setmetatable({
        colors = colors or {}
    }, Aseprite.AsepritePalette)
end

function Aseprite.AsepritePalette:getColor(index)
    return self.colors[index + 1] -- Lua is 1-indexed
end

function Aseprite.AsepritePalette:setColor(index, color)
    self.colors[index + 1] = color -- Lua is 1-indexed
end

function Aseprite.AsepritePalette:getColorCount()
    return #self.colors
end

function Aseprite.AsepritePalette:getSize()
    return #self.colors
end

function Aseprite.AsepritePalette:resize(newSize)
    -- Resize the colors array to the new size
    local currentSize = #self.colors
    if newSize > currentSize then
        -- Expand the array, fill with default colors (black)
        for i = currentSize + 1, newSize do
            self.colors[i] = {r = 0, g = 0, b = 0, a = 255}
        end
    elseif newSize < currentSize then
        -- Shrink the array
        for i = newSize + 1, currentSize do
            self.colors[i] = nil
        end
    end
end

-- AsepriteUserData - User-defined data
Aseprite.AsepriteUserData = {}
Aseprite.AsepriteUserData.__index = Aseprite.AsepriteUserData

function Aseprite.AsepriteUserData.new(text, color, properties)
    return setmetatable({
        text = text or "",
        color = color,
        properties = properties or {}
    }, Aseprite.AsepriteUserData)
end

return Aseprite