--[[
Aseprite document structures for AsepriteLove2D
These represent the raw file format structures as defined in the Aseprite specification
]]

local Document = {}

-- File header structure (128 bytes)
Document.AsepriteFileHeader = {}
Document.AsepriteFileHeader.__index = Document.AsepriteFileHeader
Document.AsepriteFileHeader.STRUCT_SIZE = 128

---@class Document.AsepriteFileHeader
---@field fileSize integer
---@field magicNumber integer
---@field frameCount integer
---@field canvasWidth integer
---@field canvasHeight integer
---@field depth integer
---@field flags integer
---@field speed integer
---@field transparentIndex integer
---@field numberOfColors integer
---@field pixelWidth integer
---@field pixelHeight integer
---@field gridX integer
---@field gridY integer
---@field gridWidth integer
---@field gridHeight integer
function Document.AsepriteFileHeader.new()
    return setmetatable({
        fileSize = 0,           -- uint32 (4 bytes)
        magicNumber = 0,        -- uint16 (2 bytes) - should be 0xA5E0
        frameCount = 0,         -- uint16 (2 bytes)
        canvasWidth = 0,        -- uint16 (2 bytes)
        canvasHeight = 0,       -- uint16 (2 bytes)
        depth = 0,              -- uint16 (2 bytes) - color depth (8, 16, 32)
        flags = 0,              -- uint32 (4 bytes)
        speed = 0,              -- uint16 (2 bytes) - deprecated
        -- reserved1 = 0,       -- uint32 (4 bytes) - set to 0
        -- reserved2 = 0,       -- uint32 (4 bytes) - set to 0
        transparentIndex = 0,   -- uint8 (1 byte)
        -- ignored = {},        -- 3 bytes ignored
        numberOfColors = 0,     -- uint16 (2 bytes)
        pixelWidth = 0,         -- uint8 (1 byte)
        pixelHeight = 0,        -- uint8 (1 byte)
        gridX = 0,              -- int16 (2 bytes)
        gridY = 0,              -- int16 (2 bytes)
        gridWidth = 0,          -- uint16 (2 bytes)
        gridHeight = 0,         -- uint16 (2 bytes)
        -- futureBytes = {}     -- 84 bytes for future use
    }, Document.AsepriteFileHeader)
end

function Document.AsepriteFileHeader.readFrom(reader)
    local header = Document.AsepriteFileHeader.new()
    
    header.fileSize = reader:readDword()
    header.magicNumber = reader:readWord()
    header.frameCount = reader:readWord()
    header.canvasWidth = reader:readWord()
    header.canvasHeight = reader:readWord()
    header.depth = reader:readWord()
    header.flags = reader:readDword()
    header.speed = reader:readWord()
    
    -- Skip reserved bytes (8 bytes)
    reader:skip(8)
    
    header.transparentIndex = reader:readByte()
    
    -- Skip ignored bytes (3 bytes)
    reader:skip(3)
    
    header.numberOfColors = reader:readWord()
    header.pixelWidth = reader:readByte()
    header.pixelHeight = reader:readByte()
    header.gridX = reader:readShort()
    header.gridY = reader:readShort()
    header.gridWidth = reader:readWord()
    header.gridHeight = reader:readWord()
    
    -- Skip future bytes (84 bytes)
    reader:skip(84)
    
    return header
end

-- Frame header structure
Document.AsepriteFrameHeader = {}
Document.AsepriteFrameHeader.__index = Document.AsepriteFrameHeader
Document.AsepriteFrameHeader.STRUCT_SIZE = 16

---@class Document.AsepriteFrameHeader
---@field length integer
---@field magicNumber integer
---@field oldChunkCount integer
---@field duration integer
---@field newChunkCount integer
function Document.AsepriteFrameHeader.new()
    return setmetatable({
        length = 0,         -- uint32 (4 bytes)
        magicNumber = 0,    -- uint16 (2 bytes) - should be 0xF1FA
        oldChunkCount = 0,  -- uint16 (2 bytes) - deprecated
        duration = 0,       -- uint16 (2 bytes)
        -- reserved = {},   -- 2 bytes reserved
        newChunkCount = 0   -- uint32 (4 bytes)
    }, Document.AsepriteFrameHeader)
end

function Document.AsepriteFrameHeader.readFrom(reader)
    local header = Document.AsepriteFrameHeader.new()
    
    header.length = reader:readDword()
    header.magicNumber = reader:readWord()
    header.oldChunkCount = reader:readWord()
    header.duration = reader:readWord()
    
    -- Skip reserved bytes (2 bytes)
    reader:skip(2)
    
    header.newChunkCount = reader:readDword()
    
    return header
end

-- Chunk header structure
Document.AsepriteChunkHeader = {}
Document.AsepriteChunkHeader.__index = Document.AsepriteChunkHeader
Document.AsepriteChunkHeader.STRUCT_SIZE = 6

---@class Document.AsepriteChunkHeader
---@field size integer
---@field chunkType integer
function Document.AsepriteChunkHeader.new()
    return setmetatable({
        size = 0,       -- uint32 (4 bytes)
        chunkType = 0   -- uint16 (2 bytes)
    }, Document.AsepriteChunkHeader)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteChunkHeader
function Document.AsepriteChunkHeader.readFrom(reader)
    local header = Document.AsepriteChunkHeader.new()
    
    header.size = reader:readDword()
    header.chunkType = reader:readWord()
    
    return header
end

-- Cel properties structure
Document.AsepriteCelProperties = {}
Document.AsepriteCelProperties.__index = Document.AsepriteCelProperties
Document.AsepriteCelProperties.STRUCT_SIZE = 16

function Document.AsepriteCelProperties.new()
    return setmetatable({
        layerIndex = 0,     -- uint16 (2 bytes)
        x = 0,              -- int16 (2 bytes)
        y = 0,              -- int16 (2 bytes)
        opacity = 0,        -- uint8 (1 byte)
        celType = 0,        -- uint16 (2 bytes)
        zIndex = 0,         -- int16 (2 bytes)
        -- reserved = {}    -- 5 bytes reserved
    }, Document.AsepriteCelProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteCelProperties
function Document.AsepriteCelProperties.readFrom(reader)
    local props = Document.AsepriteCelProperties.new()
    
    props.layerIndex = reader:readWord()
    props.x = reader:readShort()
    props.y = reader:readShort()
    props.opacity = reader:readByte()
    props.celType = reader:readWord()
    props.zIndex = reader:readShort()
    
    -- Skip reserved bytes (5 bytes)
    reader:skip(5)
    
    return props
end

-- Image cel properties structure
Document.AsepriteImageCelProperties = {}
Document.AsepriteImageCelProperties.__index = Document.AsepriteImageCelProperties
Document.AsepriteImageCelProperties.STRUCT_SIZE = 4

function Document.AsepriteImageCelProperties.new()
    return setmetatable({
        width = 0,      -- uint16 (2 bytes)
        height = 0      -- uint16 (2 bytes)
    }, Document.AsepriteImageCelProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteImageCelProperties
function Document.AsepriteImageCelProperties.readFrom(reader)
    local props = Document.AsepriteImageCelProperties.new()
    
    props.width = reader:readWord()
    props.height = reader:readWord()
    
    return props
end

-- Layer properties structure
Document.AsepriteLayerProperties = {}
Document.AsepriteLayerProperties.__index = Document.AsepriteLayerProperties
Document.AsepriteLayerProperties.STRUCT_SIZE = 16

function Document.AsepriteLayerProperties.new()
    return setmetatable({
        flags = 0,          -- uint16 (2 bytes)
        layerType = 0,      -- uint16 (2 bytes)
        childLevel = 0,     -- uint16 (2 bytes)
        defaultWidth = 0,   -- uint16 (2 bytes) - ignored
        defaultHeight = 0,  -- uint16 (2 bytes) - ignored
        blendMode = 0,      -- uint16 (2 bytes)
        opacity = 0,        -- uint8 (1 byte)
        -- reserved = {}    -- 3 bytes reserved
    }, Document.AsepriteLayerProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteLayerProperties
function Document.AsepriteLayerProperties.readFrom(reader)
    local props = Document.AsepriteLayerProperties.new()
    
    props.flags = reader:readWord()
    props.layerType = reader:readWord()
    props.childLevel = reader:readWord()
    props.defaultWidth = reader:readWord()
    props.defaultHeight = reader:readWord()
    props.blendMode = reader:readWord()
    props.opacity = reader:readByte()
    
    -- Skip reserved bytes (3 bytes)
    reader:skip(3)
    
    return props
end

-- Tag properties structure
Document.AsepriteTagProperties = {}
Document.AsepriteTagProperties.__index = Document.AsepriteTagProperties
Document.AsepriteTagProperties.STRUCT_SIZE = 17

function Document.AsepriteTagProperties.new()
    return setmetatable({
        fromFrame = 0,      -- uint16 (2 bytes)
        toFrame = 0,        -- uint16 (2 bytes)
        loopDirection = 0,  -- uint8 (1 byte)
        repeat_ = 0,        -- uint16 (2 bytes)
        -- reserved = {}    -- 6 bytes reserved
        r = 0,              -- uint8 (1 byte)
        g = 0,              -- uint8 (1 byte)
        b = 0,              -- uint8 (1 byte)
        -- extra = 0        -- uint8 (1 byte) - extra byte
    }, Document.AsepriteTagProperties)
end

function Document.AsepriteTagProperties.readFrom(reader)
    local props = Document.AsepriteTagProperties.new()
    
    props.fromFrame = reader:readWord()
    props.toFrame = reader:readWord()
    props.loopDirection = reader:readByte()
    props.repeat_ = reader:readWord()
    
    -- Skip reserved bytes (6 bytes)
    reader:skip(6)
    
    props.r = reader:readByte()
    props.g = reader:readByte()
    props.b = reader:readByte()
    
    -- Skip extra byte (1 byte)
    reader:skip(1)
    
    return props
end

-- Palette properties structure
Document.AsepritePaletteProperties = {}
Document.AsepritePaletteProperties.__index = Document.AsepritePaletteProperties
Document.AsepritePaletteProperties.STRUCT_SIZE = 20

function Document.AsepritePaletteProperties.new()
    return setmetatable({
        paletteSize = 0,        -- uint32 (4 bytes)
        firstColorIndex = 0,    -- uint32 (4 bytes)
        lastColorIndex = 0,     -- uint32 (4 bytes)
        -- reserved = {}        -- 8 bytes reserved
    }, Document.AsepritePaletteProperties)
end

function Document.AsepritePaletteProperties.readFrom(reader)
    local props = Document.AsepritePaletteProperties.new()
    
    props.paletteSize = reader:readDword()
    props.firstColorIndex = reader:readDword()
    props.lastColorIndex = reader:readDword()
    
    -- Skip reserved bytes (8 bytes)
    reader:skip(8)
    
    return props
end

-- Palette entry structure
Document.AsepritePaletteEntry = {}
Document.AsepritePaletteEntry.__index = Document.AsepritePaletteEntry
Document.AsepritePaletteEntry.STRUCT_SIZE = 6

function Document.AsepritePaletteEntry.new()
    return setmetatable({
        flags = 0,  -- uint16 (2 bytes)
        r = 0,      -- uint8 (1 byte)
        g = 0,      -- uint8 (1 byte)
        b = 0,      -- uint8 (1 byte)
        a = 0       -- uint8 (1 byte)
    }, Document.AsepritePaletteEntry)
end

function Document.AsepritePaletteEntry.readFrom(reader)
    local entry = Document.AsepritePaletteEntry.new()
    
    entry.flags = reader:readWord()
    entry.r = reader:readByte()
    entry.g = reader:readByte()
    entry.b = reader:readByte()
    entry.a = reader:readByte()
    
    return entry
end

-- User data properties structure
Document.AsepriteUserDataProperties = {}
Document.AsepriteUserDataProperties.__index = Document.AsepriteUserDataProperties
Document.AsepriteUserDataProperties.STRUCT_SIZE = 4

function Document.AsepriteUserDataProperties.new()
    return setmetatable({
        flags = 0,          -- uint32 (4 bytes)
    }, Document.AsepriteUserDataProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteUserDataProperties
function Document.AsepriteUserDataProperties.readFrom(reader)
    local props = Document.AsepriteUserDataProperties.new()
    
    props.flags = reader:readDword()
    
    return props
end

-- Slice properties structure
Document.AsepriteSliceProperties = {}
Document.AsepriteSliceProperties.__index = Document.AsepriteSliceProperties
Document.AsepriteSliceProperties.STRUCT_SIZE = 14

function Document.AsepriteSliceProperties.new()
    return setmetatable({
        keyCount = 0,       -- uint32 (4 bytes)
        flags = 0,          -- uint32 (4 bytes)
        reserved = 0,       -- uint32 (4 bytes)
        nameLen = 0,        -- uint16 (2 bytes)
    }, Document.AsepriteSliceProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteSliceProperties
function Document.AsepriteSliceProperties.readFrom(reader)
    local props = Document.AsepriteSliceProperties.new()
    
    props.keyCount = reader:readDword()
    props.flags = reader:readDword()
    props.reserved = reader:readDword()
    props.nameLen = reader:readWord()
    
    return props
end

-- Slice key properties structure
Document.AsepriteSliceKeyProperties = {}
Document.AsepriteSliceKeyProperties.__index = Document.AsepriteSliceKeyProperties
Document.AsepriteSliceKeyProperties.STRUCT_SIZE = 20

function Document.AsepriteSliceKeyProperties.new()
    return setmetatable({
        frameNumber = 0,    -- uint32 (4 bytes)
        x = 0,              -- int32 (4 bytes)
        y = 0,              -- int32 (4 bytes)
        width = 0,          -- uint32 (4 bytes)
        height = 0,         -- uint32 (4 bytes)
    }, Document.AsepriteSliceKeyProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteSliceKeyProperties
function Document.AsepriteSliceKeyProperties.readFrom(reader)
    local props = Document.AsepriteSliceKeyProperties.new()
    
    props.frameNumber = reader:readDword()
    props.x = reader:readLong()
    props.y = reader:readLong()
    props.width = reader:readDword()
    props.height = reader:readDword()
    
    return props
end

-- Nine patch properties structure
Document.AsepriteNinePatchProperties = {}
Document.AsepriteNinePatchProperties.__index = Document.AsepriteNinePatchProperties
Document.AsepriteNinePatchProperties.STRUCT_SIZE = 16

function Document.AsepriteNinePatchProperties.new()
    return setmetatable({
        x = 0,              -- int32 (4 bytes)
        y = 0,              -- int32 (4 bytes)
        width = 0,          -- uint32 (4 bytes)
        height = 0,         -- uint32 (4 bytes)
    }, Document.AsepriteNinePatchProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteNinePatchProperties
function Document.AsepriteNinePatchProperties.readFrom(reader)
    local props = Document.AsepriteNinePatchProperties.new()
    
    props.x = reader:readLong()
    props.y = reader:readLong()
    props.width = reader:readDword()
    props.height = reader:readDword()
    
    return props
end

-- Pivot properties structure
Document.AsepritePivotProperties = {}
Document.AsepritePivotProperties.__index = Document.AsepritePivotProperties
Document.AsepritePivotProperties.STRUCT_SIZE = 8

function Document.AsepritePivotProperties.new()
    return setmetatable({
        x = 0,              -- int32 (4 bytes)
        y = 0,              -- int32 (4 bytes)
    }, Document.AsepritePivotProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepritePivotProperties
function Document.AsepritePivotProperties.readFrom(reader)
    local props = Document.AsepritePivotProperties.new()
    
    props.x = reader:readLong()
    props.y = reader:readLong()
    
    return props
end

-- Tileset properties structure
Document.AsepriteTilesetProperties = {}
Document.AsepriteTilesetProperties.__index = Document.AsepriteTilesetProperties
Document.AsepriteTilesetProperties.STRUCT_SIZE = 34

function Document.AsepriteTilesetProperties.new()
    return setmetatable({
        id = 0,             -- uint32 (4 bytes)
        flags = 0,          -- uint32 (4 bytes)
        numberOfTiles = 0,  -- uint32 (4 bytes)
        tileWidth = 0,      -- uint16 (2 bytes)
        tileHeight = 0,     -- uint16 (2 bytes)
        baseIndex = 0,      -- int16 (2 bytes)
        -- reserved = {}    -- 14 bytes reserved
        nameLen = 0,        -- uint16 (2 bytes)
    }, Document.AsepriteTilesetProperties)
end

---@param reader AsepriteBinaryReader
---@return Document.AsepriteTilesetProperties
function Document.AsepriteTilesetProperties.readFrom(reader)
    local props = Document.AsepriteTilesetProperties.new()
    
    props.id = reader:readDword()
    props.flags = reader:readDword()
    props.numberOfTiles = reader:readDword()
    props.tileWidth = reader:readWord()
    props.tileHeight = reader:readWord()
    props.baseIndex = reader:readShort()
    
    -- Skip reserved bytes (14 bytes)
    reader:skip(14)
    
    props.nameLen = reader:readWord()
    
    return props
end

return Document