--[[
Aseprite File Loader for AsepriteLove2D
Main parser that loads and processes Aseprite files with the same granularity as the original C# implementation
]]

-- Get the module path using the standard Love2D pattern
local path = (...):gsub("%.src%.file_loader$", "")
-- Handle the case where this is called from the root
if path == "" then
    path = ""
else
    path = path .. "."
end

local AsepriteBinaryReader = require(path .. "src.binary_reader")
local Document = require(path .. "src.document")
local Types = require(path .. "src.types")
local Aseprite = require(path .. "src.aseprite")
local Common = require(path .. "src.common")

---@class AsepriteFileLoader
local AsepriteFileLoader = {}

-- Load an Aseprite file from a file path
---@param filePath string
---@return Aseprite.AsepriteFile
function AsepriteFileLoader.fromFile(filePath)
    local fileData = love.filesystem.read(filePath)
    if not fileData then
        -- Fallback to reading from absolute OS path
        local f = io.open(filePath, "rb")
        if f then
            fileData = f:read("*a")
            f:close()
        end
    end
    if not fileData then
        error("Failed to read file: " .. filePath)
    end
    
    local fileName = filePath:match("([^/\\]+)%.%w+$") or filePath
    return AsepriteFileLoader.fromData(fileData, fileName)
end

-- Load an Aseprite file from binary data
---@param data string
---@param fileName? string
---@return Aseprite.AsepriteFile
function AsepriteFileLoader.fromData(data, fileName)
    fileName = fileName or "sprite"
    local reader = AsepriteBinaryReader.new(data)
    
    return AsepriteFileLoader.loadFile(reader, fileName)
end

-- Read only tags from an Aseprite file
---@param filePath string
---@return Aseprite.AsepriteTag[]
function AsepriteFileLoader.readTags(filePath)
    local fileData = love.filesystem.read(filePath)
    if not fileData then
        error("Failed to read file: " .. filePath)
    end
    
    local reader = AsepriteBinaryReader.new(fileData)
    local tags = {}
    
    -- Read file header
    local fileHeader = Document.AsepriteFileHeader.readFrom(reader)
    
    -- Validate magic number
    if fileHeader.magicNumber ~= Types.ASE_HEADER_MAGIC then
        error(string.format("Invalid file header magic number: 0x%04X. This does not appear to be a valid Aseprite file.", fileHeader.magicNumber))
    end
    
    -- Read first frame header (tags are in the first frame)
    local frameHeader = Document.AsepriteFrameHeader.readFrom(reader)
    
    -- Validate frame magic number
    if frameHeader.magicNumber ~= Types.ASE_FRAME_MAGIC then
        error(string.format("Frame 0 contains an invalid magic number: 0x%04X", frameHeader.magicNumber))
    end
    
    -- Determine chunk count
    local chunkCount = frameHeader.oldChunkCount
    if chunkCount == 0xFFFF and chunkCount < frameHeader.newChunkCount then
        chunkCount = frameHeader.newChunkCount
    end
    
    -- Read chunks until we find tags
    for chunkNum = 1, chunkCount do
        local chunkStart = reader:getPosition()
        local chunkHeader = Document.AsepriteChunkHeader.readFrom(reader)
        local chunkEnd = chunkStart + chunkHeader.size
        
        if chunkHeader.chunkType == Types.ASE_CHUNK_TAGS then
            local tagCount = reader:readWord()
            reader:skip(8) -- Skip reserved bytes
            
            for i = 1, tagCount do
                local tagProps = Document.AsepriteTagProperties.readFrom(reader)
                
                -- Validate loop direction
                if not Common.AsepriteLoopDirection[tagProps.loopDirection] then
                    error(string.format("Unknown loop direction: %d", tagProps.loopDirection))
                end
                
                local tagName = reader:readString()
                local color = Common.Rgba32.new(tagProps.r, tagProps.g, tagProps.b, 255)
                
                local tag = Aseprite.AsepriteTag.new(
                    tagName,
                    tagProps.fromFrame,
                    tagProps.toFrame,
                    tagProps.loopDirection,
                    tagProps.repeat_,
                    color
                )
                
                table.insert(tags, tag)
            end
            break
        end
        
        -- Skip to next chunk
        reader:seek(chunkEnd)
    end
    
    reader:close()
    return tags
end

-- Main file loading function
---@param reader AsepriteBinaryReader
---@param fileName string
---@return Aseprite.AsepriteFile
function AsepriteFileLoader.loadFile(reader, fileName)
    local warnings = {}
    
    -- Read file header
    local fileHeader = Document.AsepriteFileHeader.readFrom(reader)
    
    -- Validate magic number
    if fileHeader.magicNumber ~= Types.ASE_HEADER_MAGIC then
        error(string.format("Invalid file header magic number: 0x%04X. This does not appear to be a valid Aseprite file.", fileHeader.magicNumber))
    end
    
    -- Initialize collections
    local frames = {}
    local layers = {}
    local tags = {}
    local slices = {}
    local tilesets = {}
    local palette = Aseprite.AsepritePalette.new()
    local spriteUserData = Aseprite.AsepriteUserData.new()
    
    -- Determine color depth
    local colorDepth = Common.AsepriteColorDepth.RGBA
    if fileHeader.depth == 8 then
        colorDepth = Common.AsepriteColorDepth.Indexed
    elseif fileHeader.depth == 16 then
        colorDepth = Common.AsepriteColorDepth.Grayscale
    elseif fileHeader.depth == 32 then
        colorDepth = Common.AsepriteColorDepth.RGBA
    else
        error(string.format("Unsupported color depth: %d", fileHeader.depth))
    end
    
    -- Initialize default palette for indexed mode
    if colorDepth == Common.AsepriteColorDepth.Indexed then
        -- Create default grayscale palette
        for i = 0, 255 do
            palette:setColor(i, Common.Rgba32.new(i, i, i, 255))
        end
    end
    
    -- Read all frames
    for frameNum = 0, fileHeader.frameCount - 1 do
        local frameData = AsepriteFileLoader.readFrame(reader, frameNum, fileName, fileHeader, layers, tags, slices, tilesets, palette, spriteUserData, warnings)
        table.insert(frames, frameData.frame)
        
        -- Update collections from first frame
        if frameNum == 0 then
            layers = frameData.layers
            tags = frameData.tags
            slices = frameData.slices
            tilesets = frameData.tilesets
            palette = frameData.palette
            spriteUserData = frameData.spriteUserData
        end
    end
    
    -- Validate palette size
    if palette:getColorCount() ~= fileHeader.numberOfColors then
        table.insert(warnings, string.format("Number of colors in file header (%d) does not match the final palette count (%d)", 
            fileHeader.numberOfColors, palette:getColorCount()))
    end
    
    return Aseprite.AsepriteFile.new(
        fileName,
        palette,
        fileHeader.canvasWidth,
        fileHeader.canvasHeight,
        colorDepth,
        frames,
        layers,
        tags,
        slices,
        tilesets,
        spriteUserData,
        warnings
    )
end

-- Read a single frame
---@param reader AsepriteBinaryReader
---@param frameNum integer
---@param fileName string
---@param fileHeader Document.AsepriteFileHeader
---@param layers Aseprite.AsepriteLayer[]
---@param tags Aseprite.AsepriteTag[]
---@param slices Aseprite.AsepriteSlice[]
---@param tilesets Aseprite.AsepriteTileset[]
---@param palette Aseprite.AsepritePalette
---@param spriteUserData Aseprite.AsepriteUserData
---@param warnings string[]
---@return { frame: Aseprite.AsepriteFrame, layers: Aseprite.AsepriteLayer[], tags: Aseprite.AsepriteTag[], slices: Aseprite.AsepriteSlice[], tilesets: Aseprite.AsepriteTileset[], palette: Aseprite.AsepritePalette, spriteUserData: Aseprite.AsepriteUserData }
function AsepriteFileLoader.readFrame(reader, frameNum, fileName, fileHeader, layers, tags, slices, tilesets, palette, spriteUserData, warnings)
    local cels = {}
    local paletteRead = false
    local currentUserData = nil
    local lastReadChunkType = nil
    
    -- Read frame header
    local frameHeader = Document.AsepriteFrameHeader.readFrom(reader)
    
    -- Validate frame magic number
    if frameHeader.magicNumber ~= Types.ASE_FRAME_MAGIC then
        error(string.format("Frame %d contains an invalid magic number: 0x%04X", frameNum, frameHeader.magicNumber))
    end
    
    -- Determine chunk count
    local chunkCount = frameHeader.oldChunkCount
    if chunkCount == 0xFFFF and chunkCount < frameHeader.newChunkCount then
        chunkCount = frameHeader.newChunkCount
    end
    
    -- Read all chunks in this frame
    for chunkNum = 1, chunkCount do
        local chunkStart = reader:getPosition()
        local chunkHeader = Document.AsepriteChunkHeader.readFrom(reader)
        local chunkEnd = chunkStart + chunkHeader.size
        
        -- Process chunk based on type
        if chunkHeader.chunkType == Types.ASE_CHUNK_LAYER then
            AsepriteFileLoader.readLayerChunk(reader, layers, tilesets)
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_CEL then
            local cel = AsepriteFileLoader.readCelChunk(reader, chunkEnd, layers, cels)
            if cel then
                table.insert(cels, cel)
            end
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_TAGS then
            AsepriteFileLoader.readTagsChunk(reader, tags)
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_PALETTE then
            AsepriteFileLoader.readPaletteChunk(reader, palette)
            paletteRead = true
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_USER_DATA then
            AsepriteFileLoader.readUserDataChunk(reader, currentUserData, lastReadChunkType, tags, spriteUserData)
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_SLICE then
            AsepriteFileLoader.readSliceChunk(reader, slices)
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_TILESET then
            AsepriteFileLoader.readTilesetChunk(reader, tilesets)
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_OLD_PALETTE1 or chunkHeader.chunkType == Types.ASE_CHUNK_OLD_PALETTE2 then
            if not paletteRead then
                AsepriteFileLoader.readOldPaletteChunk(reader, chunkHeader.chunkType, palette)
                paletteRead = true
            end
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_CEL_EXTRA then
            table.insert(warnings, string.format("Cel Extra Chunk 0x%04X ignored.", chunkHeader.chunkType))
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_COLOR_PROFILE then
            table.insert(warnings, string.format("Color Profile Chunk 0x%04X ignored.", chunkHeader.chunkType))
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_EXTERNAL_FILES then
            table.insert(warnings, string.format("External Files Chunk 0x%04X ignored.", chunkHeader.chunkType))
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_MASK then
            table.insert(warnings, string.format("Mask Chunk 0x%04X ignored.", chunkHeader.chunkType))
            
        elseif chunkHeader.chunkType == Types.ASE_CHUNK_PATH then
            table.insert(warnings, string.format("Path Chunk 0x%04X ignored.", chunkHeader.chunkType))
            
        else
            table.insert(warnings, string.format("Unknown chunk type 0x%04X encountered. Ignored", chunkHeader.chunkType))
        end
        
        lastReadChunkType = chunkHeader.chunkType
        
        -- Skip to next chunk
        reader:seek(chunkEnd)
    end
    
    local frame = Aseprite.AsepriteFrame.new(
        string.format("%s%d", fileName, frameNum),
        fileHeader.canvasWidth,
        fileHeader.canvasHeight,
        frameHeader.duration,
        cels
    )
    
    return {
        frame = frame,
        layers = layers,
        tags = tags,
        slices = slices,
        tilesets = tilesets,
        palette = palette,
        spriteUserData = spriteUserData
    }
end

-- Chunk reading functions
---@param reader AsepriteBinaryReader
---@param layers Aseprite.AsepriteLayer[]
---@param tilesets Aseprite.AsepriteTileset[]
---@return Aseprite.AsepriteLayer
function AsepriteFileLoader.readLayerChunk(reader, layers, tilesets)
    local layerProps = Document.AsepriteLayerProperties.readFrom(reader)
    local nameLen = reader:readWord()
    local layerName = reader:readStringWithLength(nameLen)
    
    local layer
    if layerProps.layerType == Types.ASE_LAYER_TYPE_NORMAL then
        layer = Aseprite.AsepriteImageLayer.new(layerName, layerProps.flags, layerProps.blendMode, layerProps.opacity, layerProps.childLevel)
    elseif layerProps.layerType == Types.ASE_LAYER_TYPE_GROUP then
        layer = Aseprite.AsepriteGroupLayer.new(layerName, layerProps.flags, layerProps.blendMode, layerProps.opacity, layerProps.childLevel)
    elseif layerProps.layerType == Types.ASE_LAYER_TYPE_TILEMAP then
        local tilesetIndex = reader:readDword()
        if tilesetIndex >= #tilesets then
            error(string.format("Invalid tileset index: %d", tilesetIndex))
        end
        local tileset = tilesets[tilesetIndex + 1] -- Lua is 1-indexed
        layer = Aseprite.AsepriteTilemapLayer.new(layerName, layerProps.flags, layerProps.blendMode, layerProps.opacity, layerProps.childLevel, tileset)
    else
        error(string.format("Unknown layer type: %d", layerProps.layerType))
    end
    
    table.insert(layers, layer)
    return layer
end

---@param reader AsepriteBinaryReader
---@param chunkEnd integer
---@param layers Aseprite.AsepriteLayer[]
---@param cels Aseprite.AsepriteCel[]
---@return Aseprite.AsepriteCel
function AsepriteFileLoader.readCelChunk(reader, chunkEnd, layers, cels)
    local celProps = Document.AsepriteCelProperties.readFrom(reader)
    
    if celProps.layerIndex >= #layers then
        error(string.format("Invalid layer index: %d", celProps.layerIndex))
    end
    
    local layer = layers[celProps.layerIndex + 1] -- Lua is 1-indexed
    local cel
    
    if celProps.celType == Types.ASE_CEL_TYPE_RAW or celProps.celType == Types.ASE_CEL_TYPE_COMPRESSED then
        local imageCelProps = Document.AsepriteImageCelProperties.readFrom(reader)
        local dataLength = chunkEnd - reader:getPosition()
        local pixelData = reader:readBytes(dataLength)
        
        -- Decompress if needed
        if celProps.celType == Types.ASE_CEL_TYPE_COMPRESSED then
            pixelData = Common.decompress(pixelData)
        end
        
        cel = Aseprite.AsepriteImageCel.new(celProps.layerIndex, celProps.x, celProps.y, celProps.opacity, celProps.zIndex, imageCelProps.width, imageCelProps.height, pixelData)
        
    elseif celProps.celType == Types.ASE_CEL_TYPE_LINKED then
        local linkedFrame = reader:readWord()
        cel = Aseprite.AsepriteLinkedCel.new(celProps.layerIndex, celProps.x, celProps.y, celProps.opacity, celProps.zIndex, linkedFrame)
        
    elseif celProps.celType == Types.ASE_CEL_TYPE_COMPRESSED_TILEMAP then
        local imageCelProps = Document.AsepriteImageCelProperties.readFrom(reader)
        local bitsPerTile = reader:readWord()
        local bitmaskForTileId = reader:readDword()
        local bitmaskForXFlip = reader:readDword()
        local bitmaskForYFlip = reader:readDword()
        local bitmaskForDFlip = reader:readDword()
        reader:skip(10) -- Reserved bytes
        
        local dataLength = chunkEnd - reader:getPosition()
        local tileData = reader:readBytes(dataLength)
        tileData = Common.decompress(tileData)
        
        cel = Aseprite.AsepriteTilemapCel.new(celProps.layerIndex, celProps.x, celProps.y, celProps.opacity, celProps.zIndex,
                                            imageCelProps.width, imageCelProps.height, 
                                            bitsPerTile, bitmaskForTileId, tileData)
    else
        error(string.format("Unknown cel type: %d", celProps.celType))
    end
    
    return cel
end

---@param reader AsepriteBinaryReader
---@param tags Aseprite.AsepriteTag[]
function AsepriteFileLoader.readTagsChunk(reader, tags)
    local tagCount = reader:readWord()
    reader:skip(8) -- Reserved bytes
    
    for i = 1, tagCount do
        local tagProps = Document.AsepriteTagProperties.readFrom(reader)
        local nameLen = reader:readWord()
        local tagName = reader:readStringWithLength(nameLen)
        
        local color = Common.Rgba32.new(tagProps.r, tagProps.g, tagProps.b, 255)
        local userData = Aseprite.AsepriteUserData.new()
        local tag = Aseprite.AsepriteTag.new(tagName, tagProps.fromFrame, tagProps.toFrame, tagProps.loopDirection, tagProps.repeat_, color, userData)
        table.insert(tags, tag)
    end
end

---@param reader AsepriteBinaryReader
---@param palette Aseprite.AsepritePalette
function AsepriteFileLoader.readPaletteChunk(reader, palette)
    local paletteProps = Document.AsepritePaletteProperties.readFrom(reader)
    
    if paletteProps.paletteSize > 0 then
        palette:resize(paletteProps.paletteSize)
        
        for i = paletteProps.firstColorIndex, paletteProps.lastColorIndex do
            local entryFlags = reader:readWord()
            local r = reader:readByte()
            local g = reader:readByte()
            local b = reader:readByte()
            local a = reader:readByte()
            
            local hasName = Common.hasFlag(entryFlags, Types.ASE_PALETTE_ENTRY_FLAGS_HAS_NAME)
            local name = ""
            if hasName then
                local nameLen = reader:readWord()
                name = reader:readStringWithLength(nameLen)
            end
            
            local color = Common.Rgba32.new(r, g, b, a)
            palette:setColor(i + 1, color, name) -- Lua is 1-indexed
        end
    end
end

---@param reader AsepriteBinaryReader
---@param currentUserData Aseprite.AsepriteUserData|nil
---@param lastReadChunkType integer
---@param tags Aseprite.AsepriteTag[]
---@param spriteUserData Aseprite.AsepriteUserData
function AsepriteFileLoader.readUserDataChunk(reader, currentUserData, lastReadChunkType, tags, spriteUserData)
    local flags = reader:readDword()
    local text = ""
    local color = Common.Rgba32.new(0, 0, 0, 0)
    
    if Common.hasFlag(flags, Types.ASE_USER_DATA_FLAGS_HAS_TEXT) then
        local textLen = reader:readWord()
        text = reader:readStringWithLength(textLen)
    end
    
    if Common.hasFlag(flags, Types.ASE_USER_DATA_FLAGS_HAS_COLOR) then
        local r = reader:readByte()
        local g = reader:readByte()
        local b = reader:readByte()
        local a = reader:readByte()
        color = Common.Rgba32.new(r, g, b, a)
    end
    
    if currentUserData then
        currentUserData.text = text
        currentUserData.color = color
    elseif lastReadChunkType == Types.ASE_CHUNK_TAGS and #tags > 0 then
        -- Handle user data for tags
        local lastTag = tags[#tags]
        lastTag.userData.text = text
        lastTag.userData.color = color
    else
        -- Sprite-level user data
        spriteUserData.text = text
        spriteUserData.color = color
    end
end

---@param reader AsepriteBinaryReader
---@param slices Aseprite.AsepriteSlice[]
function AsepriteFileLoader.readSliceChunk(reader, slices)
    local sliceProps = Document.AsepriteSliceProperties.readFrom(reader)
    local sliceName = reader:readStringWithLength(sliceProps.nameLen)
    
    local isNinePatch = Common.hasFlag(sliceProps.flags, Types.ASE_SLICE_FLAGS_HAS_NINE_PATCH)
    local hasPivot = Common.hasFlag(sliceProps.flags, Types.ASE_SLICE_FLAGS_HAS_PIVOT)
    
    local keys = {}
    for i = 1, sliceProps.keyCount do
        local keyProps = Document.AsepriteSliceKeyProperties.readFrom(reader)
        
        local ninePatch = nil
        if isNinePatch then
            ninePatch = Document.AsepriteNinePatchProperties.readFrom(reader)
        end
        
        local pivot = nil
        if hasPivot then
            pivot = Document.AsepritePivotProperties.readFrom(reader)
        end
        
        local key = Aseprite.AsepriteSliceKey.new(keyProps.frameNumber, keyProps.x, keyProps.y, keyProps.width, keyProps.height, ninePatch, pivot)
        table.insert(keys, key)
    end
    
    local slice = Aseprite.AsepriteSlice.new(sliceName, isNinePatch, hasPivot, keys)
    table.insert(slices, slice)
end

---@param reader AsepriteBinaryReader
---@param tilesets Aseprite.AsepriteTileset[]
function AsepriteFileLoader.readTilesetChunk(reader, tilesets)
    local tilesetProps = Document.AsepriteTilesetProperties.readFrom(reader)
    local tilesetName = reader:readStringWithLength(tilesetProps.nameLen)
    
    -- Read external file ID if present
    local externalFileId = 0
    local externalTilesetId = 0
    if Common.hasFlag(tilesetProps.flags, Types.ASE_TILESET_FLAGS_EXTERNAL_FILE) then
        externalFileId = reader:readDword()
        externalTilesetId = reader:readDword()
    end
    
    -- Read compressed tileset data if present
    local pixels = {}
    if Common.hasFlag(tilesetProps.flags, Types.ASE_TILESET_FLAGS_EMBEDDED) then
        local dataLength = reader:readDword()
        local compressedData = reader:readBytes(dataLength)
        local pixelData = Common.decompress(compressedData)
        
        -- Convert raw pixel data to structured format
        -- This would need to be adapted based on color depth
        pixels = pixelData
    end
    
    local tileset = Aseprite.AsepriteTileset.new(tilesetProps.id, tilesetName, tilesetProps.tileWidth, 
                                               tilesetProps.tileHeight, tilesetProps.numberOfTiles, 
                                               tilesetProps.baseIndex, pixels)
    table.insert(tilesets, tileset)
end

---@param reader AsepriteBinaryReader
---@param chunkType integer
---@param palette Aseprite.AsepritePalette
function AsepriteFileLoader.readOldPaletteChunk(reader, chunkType, palette)
    local packets = reader:readWord()
    local skip = 0
    local size = 0
    
    for i = 1, packets do
        skip = skip + reader:readByte()
        size = reader:readByte()
        
        if size == 0 then
            size = 256
        end
        
        palette:resize(math.max(palette:getSize(), skip + size))
        
        for c = skip, skip + size - 1 do
            local r = reader:readByte()
            local g = reader:readByte()
            local b = reader:readByte()
            local a = 255
            
            if chunkType == Types.ASE_CHUNK_OLD_PALETTE2 then
                -- Old palette type 2 uses six bit values (0-63) that must be expanded to eight bit values
                r = bit.bor(bit.lshift(r, 2), bit.rshift(r, 4))
                g = bit.bor(bit.lshift(g, 2), bit.rshift(g, 4))
                b = bit.bor(bit.lshift(b, 2), bit.rshift(b, 4))
            end
            
            local color = Common.Rgba32.new(r, g, b, a)
            palette:setColor(c + 1, color) -- Lua is 1-indexed
        end
    end
end

return AsepriteFileLoader