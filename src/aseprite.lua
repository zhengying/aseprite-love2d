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

---@class Aseprite
local Aseprite = {}

-- AsepriteFile - Main container for all Aseprite data
---@class Aseprite.AsepriteFile
---@field name string
---@field palette Aseprite.AsepritePalette
---@field canvasWidth integer
---@field canvasHeight integer
---@field colorDepth Common.AsepriteColorDepth
---@field frames Aseprite.AsepriteFrame[]
---@field layers (Aseprite.AsepriteLayer|Aseprite.AsepriteImageLayer|Aseprite.AsepriteGroupLayer|Aseprite.AsepriteTilemapLayer)[]
---@field tags Aseprite.AsepriteTag[]
---@field slices Aseprite.AsepriteSlice[]
---@field tilesets Aseprite.AsepriteTileset[]
---@field userData Aseprite.AsepriteUserData
---@field warnings string[]
Aseprite.AsepriteFile = {}
Aseprite.AsepriteFile.__index = Aseprite.AsepriteFile

---@param name string
---@param palette Aseprite.AsepritePalette
---@param canvasWidth integer
---@param canvasHeight integer
---@param colorDepth Common.AsepriteColorDepth
---@param frames Aseprite.AsepriteFrame[]
---@param layers (Aseprite.AsepriteLayer|Aseprite.AsepriteImageLayer|Aseprite.AsepriteGroupLayer|Aseprite.AsepriteTilemapLayer)[]
---@param tags Aseprite.AsepriteTag[]
---@param slices Aseprite.AsepriteSlice[]
---@param tilesets Aseprite.AsepriteTileset[]
---@param userData Aseprite.AsepriteUserData
---@param warnings string[]
---@return Aseprite.AsepriteFile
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

---@return integer
function Aseprite.AsepriteFile:getFrameCount()
    return #self.frames
end

---@param index integer
---@return Aseprite.AsepriteFrame
function Aseprite.AsepriteFile:getFrame(index)
    return self.frames[index]
end

---@param indexOrName integer|string
---@return Aseprite.AsepriteLayer|Aseprite.AsepriteImageLayer|Aseprite.AsepriteGroupLayer|Aseprite.AsepriteTilemapLayer|nil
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

---@param indexOrName integer|string
---@return Aseprite.AsepriteTag|nil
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

---@param indexOrName integer|string
---@return Aseprite.AsepriteSlice|nil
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

---@param index integer
---@return Aseprite.AsepriteTileset|nil
function Aseprite.AsepriteFile:getTileset(index)
    return self.tilesets[index]
end

-- AsepriteFrame - Represents a single frame in the animation
---@class Aseprite.AsepriteFrame
---@field name string
---@field width integer
---@field height integer
---@field duration integer
---@field cels (Aseprite.AsepriteCel|Aseprite.AsepriteImageCel|Aseprite.AsepriteLinkedCel|Aseprite.AsepriteTilemapCel)[]
Aseprite.AsepriteFrame = {}
Aseprite.AsepriteFrame.__index = Aseprite.AsepriteFrame

---@param name string
---@param width integer
---@param height integer
---@param duration integer
---@param cels (Aseprite.AsepriteCel|Aseprite.AsepriteImageCel|Aseprite.AsepriteLinkedCel|Aseprite.AsepriteTilemapCel)[]
---@return Aseprite.AsepriteFrame
function Aseprite.AsepriteFrame.new(name, width, height, duration, cels)
    return setmetatable({
        name = name or "",
        width = width or 0,
        height = height or 0,
        duration = duration or 100, -- Default 100ms
        cels = cels or {}
    }, Aseprite.AsepriteFrame)
end

---@return integer
function Aseprite.AsepriteFrame:getCelCount()
    return #self.cels
end

---@param index integer
---@return Aseprite.AsepriteCel|Aseprite.AsepriteImageCel|Aseprite.AsepriteLinkedCel|Aseprite.AsepriteTilemapCel
function Aseprite.AsepriteFrame:getCel(index)
    return self.cels[index]
end

-- AsepriteLayer - Base class for all layer types
---@class Aseprite.AsepriteLayer
---@field name string
---@field layerType integer
---@field flags integer
---@field blendMode Common.AsepriteBlendMode
---@field opacity integer
---@field childLevel integer
---@field userData Aseprite.AsepriteUserData
Aseprite.AsepriteLayer = {}
Aseprite.AsepriteLayer.__index = Aseprite.AsepriteLayer

---@param name string
---@param layerType integer
---@param flags integer
---@param blendMode Common.AsepriteBlendMode
---@param opacity integer
---@param childLevel integer
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteLayer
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

---@return boolean
function Aseprite.AsepriteLayer:isVisible()
    return Common.hasFlag(self.flags, 1) -- ASE_LAYER_FLAGS_VISIBLE
end

---@return boolean
function Aseprite.AsepriteLayer:isEditable()
    return Common.hasFlag(self.flags, 2) -- ASE_LAYER_FLAGS_EDITABLE
end

---@return boolean
function Aseprite.AsepriteLayer:isBackground()
    return Common.hasFlag(self.flags, 8) -- ASE_LAYER_FLAGS_BACKGROUND
end

-- AsepriteImageLayer - Layer containing image data
---@class Aseprite.AsepriteImageLayer: Aseprite.AsepriteLayer
Aseprite.AsepriteImageLayer = {}
Aseprite.AsepriteImageLayer.__index = Aseprite.AsepriteImageLayer
setmetatable(Aseprite.AsepriteImageLayer, {__index = Aseprite.AsepriteLayer})

---@param name string
---@param flags integer
---@param blendMode Common.AsepriteBlendMode
---@param opacity integer
---@param childLevel integer
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteImageLayer
function Aseprite.AsepriteImageLayer.new(name, flags, blendMode, opacity, childLevel, userData)
    local layer = Aseprite.AsepriteLayer.new(name, 0, flags, blendMode, opacity, childLevel, userData) -- ASE_LAYER_TYPE_NORMAL
    return setmetatable(layer, Aseprite.AsepriteImageLayer)
end

-- AsepriteGroupLayer - Layer that groups other layers
---@class Aseprite.AsepriteGroupLayer: Aseprite.AsepriteLayer
Aseprite.AsepriteGroupLayer = {}
Aseprite.AsepriteGroupLayer.__index = Aseprite.AsepriteGroupLayer
setmetatable(Aseprite.AsepriteGroupLayer, {__index = Aseprite.AsepriteLayer})

---@param name string
---@param flags integer
---@param blendMode Common.AsepriteBlendMode
---@param opacity integer
---@param childLevel integer
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteGroupLayer
function Aseprite.AsepriteGroupLayer.new(name, flags, blendMode, opacity, childLevel, userData)
    local layer = Aseprite.AsepriteLayer.new(name, 1, flags, blendMode, opacity, childLevel, userData) -- ASE_LAYER_TYPE_GROUP
    return setmetatable(layer, Aseprite.AsepriteGroupLayer)
end

-- AsepriteTilemapLayer - Layer containing tilemap data
---@class Aseprite.AsepriteTilemapLayer: Aseprite.AsepriteLayer
Aseprite.AsepriteTilemapLayer = {}
Aseprite.AsepriteTilemapLayer.__index = Aseprite.AsepriteTilemapLayer
setmetatable(Aseprite.AsepriteTilemapLayer, {__index = Aseprite.AsepriteLayer})

---@param name string
---@param flags integer
---@param blendMode Common.AsepriteBlendMode
---@param opacity integer
---@param childLevel integer
---@param tileset Aseprite.AsepriteTileset
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteTilemapLayer
function Aseprite.AsepriteTilemapLayer.new(name, flags, blendMode, opacity, childLevel, tileset, userData)
    local layer = Aseprite.AsepriteLayer.new(name, 2, flags, blendMode, opacity, childLevel, userData) -- ASE_LAYER_TYPE_TILEMAP
    layer.tileset = tileset
    return setmetatable(layer, Aseprite.AsepriteTilemapLayer)
end

-- AsepriteCel - Base class for all cel types
---@class Aseprite.AsepriteCel
---@field layerIndex integer
---@field x integer
---@field y integer
---@field opacity integer
---@field celType integer
---@field zIndex integer
---@field userData Aseprite.AsepriteUserData
Aseprite.AsepriteCel = {}
Aseprite.AsepriteCel.__index = Aseprite.AsepriteCel

---@param layerIndex integer
---@param x integer
---@param y integer
---@param opacity integer
---@param celType integer
---@param zIndex integer
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteCel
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
---@class Aseprite.AsepriteImageCel: Aseprite.AsepriteCel
---@field width integer
---@field height integer
---@field pixels string|userdata
Aseprite.AsepriteImageCel = {}
Aseprite.AsepriteImageCel.__index = Aseprite.AsepriteImageCel
setmetatable(Aseprite.AsepriteImageCel, {__index = Aseprite.AsepriteCel})

---@param layerIndex integer
---@param x integer
---@param y integer
---@param opacity integer
---@param zIndex integer
---@param width integer
---@param height integer
---@param pixels string|userdata
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteImageCel
function Aseprite.AsepriteImageCel.new(layerIndex, x, y, opacity, zIndex, width, height, pixels, userData)
    local cel = Aseprite.AsepriteCel.new(layerIndex, x, y, opacity, 0, zIndex, userData) -- ASE_CEL_TYPE_RAW or COMPRESSED
    cel.width = width or 0
    cel.height = height or 0
    cel.pixels = pixels or {}
    return setmetatable(cel, Aseprite.AsepriteImageCel)
end

-- AsepriteLinkedCel - Cel that references another cel
---@class Aseprite.AsepriteLinkedCel: Aseprite.AsepriteCel
---@field linkedFrame integer
Aseprite.AsepriteLinkedCel = {}
Aseprite.AsepriteLinkedCel.__index = Aseprite.AsepriteLinkedCel
setmetatable(Aseprite.AsepriteLinkedCel, {__index = Aseprite.AsepriteCel})

---@param layerIndex integer
---@param x integer
---@param y integer
---@param opacity integer
---@param zIndex integer
---@param linkedFrame integer
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteLinkedCel
function Aseprite.AsepriteLinkedCel.new(layerIndex, x, y, opacity, zIndex, linkedFrame, userData)
    local cel = Aseprite.AsepriteCel.new(layerIndex, x, y, opacity, 1, zIndex, userData) -- ASE_CEL_TYPE_LINKED
    cel.linkedFrame = linkedFrame or 0
    return setmetatable(cel, Aseprite.AsepriteLinkedCel)
end

-- AsepriteTilemapCel - Cel containing tilemap data
---@class Aseprite.AsepriteTilemapCel: Aseprite.AsepriteCel
---@field width integer
---@field height integer
---@field bitsPerTile integer
---@field bitmaskForTileId integer
---@field tiles Aseprite.AsepriteTile[]
Aseprite.AsepriteTilemapCel = {}
Aseprite.AsepriteTilemapCel.__index = Aseprite.AsepriteTilemapCel
setmetatable(Aseprite.AsepriteTilemapCel, {__index = Aseprite.AsepriteCel})

---@param layerIndex integer
---@param x integer
---@param y integer
---@param opacity integer
---@param zIndex integer
---@param width integer
---@param height integer
---@param bitsPerTile integer
---@param bitmaskForTileId integer
---@param tiles Aseprite.AsepriteTile[]
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteTilemapCel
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
---@class Aseprite.AsepriteTag
---@field name string
---@field fromFrame integer
---@field toFrame integer
---@field loopDirection Common.AsepriteLoopDirection
---@field repeat_ integer
---@field color Common.Rgba32
---@field userData Aseprite.AsepriteUserData
Aseprite.AsepriteTag = {}
Aseprite.AsepriteTag.__index = Aseprite.AsepriteTag

---@param name string
---@param fromFrame integer
---@param toFrame integer
---@param loopDirection Common.AsepriteLoopDirection
---@param repeat_ integer
---@param color Common.Rgba32
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteTag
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

---@return integer
function Aseprite.AsepriteTag:getFrameCount()
    return self.toFrame - self.fromFrame + 1
end

-- AsepriteSlice - 9-slice or pivot information
---@class Aseprite.AsepriteSlice
---@field name string
---@field isNinePatch boolean
---@field hasPivot boolean
---@field keys Aseprite.AsepriteSliceKey[]
---@field userData Aseprite.AsepriteUserData
Aseprite.AsepriteSlice = {}
Aseprite.AsepriteSlice.__index = Aseprite.AsepriteSlice

---@param name string
---@param isNinePatch boolean
---@param hasPivot boolean
---@param keys Aseprite.AsepriteSliceKey[]
---@param userData Aseprite.AsepriteUserData
---@return Aseprite.AsepriteSlice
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
---@class Aseprite.AsepriteSliceKey
---@field frameNumber integer
---@field bounds Common.Rectangle
---@field ninePatch Common.Rectangle|nil
---@field pivot Common.Point|nil
Aseprite.AsepriteSliceKey = {}
Aseprite.AsepriteSliceKey.__index = Aseprite.AsepriteSliceKey

---@param frameNumber integer
---@param bounds Common.Rectangle
---@param ninePatch Common.Rectangle|nil
---@param pivot Common.Point|nil
---@return Aseprite.AsepriteSliceKey
function Aseprite.AsepriteSliceKey.new(frameNumber, bounds, ninePatch, pivot)
    return setmetatable({
        frameNumber = frameNumber or 0,
        bounds = bounds or Common.Rectangle.new(0, 0, 0, 0),
        ninePatch = ninePatch,
        pivot = pivot
    }, Aseprite.AsepriteSliceKey)
end

-- AsepriteTileset - Tileset data
---@class Aseprite.AsepriteTileset
---@field id integer
---@field name string
---@field tileCount integer
---@field tileWidth integer
---@field tileHeight integer
---@field baseIndex integer
---@field pixels string|userdata
Aseprite.AsepriteTileset = {}
Aseprite.AsepriteTileset.__index = Aseprite.AsepriteTileset

---@param id integer
---@param name string
---@param tileCount integer
---@param tileWidth integer
---@param tileHeight integer
---@param baseIndex integer
---@param pixels string|userdata
---@return Aseprite.AsepriteTileset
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
---@class Aseprite.AsepriteTile
---@field id integer
---@field flipX boolean
---@field flipY boolean
---@field rotate90CW boolean
Aseprite.AsepriteTile = {}
Aseprite.AsepriteTile.__index = Aseprite.AsepriteTile

---@param id integer
---@param flipX boolean
---@param flipY boolean
---@param rotate90CW boolean
---@return Aseprite.AsepriteTile
function Aseprite.AsepriteTile.new(id, flipX, flipY, rotate90CW)
    return setmetatable({
        id = id or 0,
        flipX = flipX or false,
        flipY = flipY or false,
        rotate90CW = rotate90CW or false
    }, Aseprite.AsepriteTile)
end

-- AsepritePalette - Color palette
---@class Aseprite.AsepritePalette
---@field colors Common.Rgba32[]
Aseprite.AsepritePalette = {}
Aseprite.AsepritePalette.__index = Aseprite.AsepritePalette

---@param colors Common.Rgba32[]
---@return Aseprite.AsepritePalette
function Aseprite.AsepritePalette.new(colors)
    return setmetatable({
        colors = colors or {}
    }, Aseprite.AsepritePalette)
end

---@param index integer
---@return Common.Rgba32
function Aseprite.AsepritePalette:getColor(index)
    return self.colors[index + 1] -- Lua is 1-indexed
end

---@param index integer
---@param color Common.Rgba32
---@return void
function Aseprite.AsepritePalette:setColor(index, color)
    self.colors[index + 1] = color -- Lua is 1-indexed
end

---@return integer
function Aseprite.AsepritePalette:getColorCount()
    return #self.colors
end

---@return integer
function Aseprite.AsepritePalette:getSize()
    return #self.colors
end

---@param newSize integer
---@return void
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
---@class Aseprite.AsepriteUserData
---@field text string
---@field color Common.Rgba32
---@field properties table<string, any>
Aseprite.AsepriteUserData = {}
Aseprite.AsepriteUserData.__index = Aseprite.AsepriteUserData

---@param text string
---@param color Common.Rgba32
---@param properties table<string, any>
---@return Aseprite.AsepriteUserData
function Aseprite.AsepriteUserData.new(text, color, properties)
    return setmetatable({
        text = text or "",
        color = color,
        properties = properties or {}
    }, Aseprite.AsepriteUserData)
end

return Aseprite