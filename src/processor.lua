-- Love2D Aseprite Processor
-- Converts parsed Aseprite data into Love2D-compatible formats

---@class Processor
local Processor = {}

-- -- Convert RGBA pixel data to Love2D ImageData
-- ---@param pixelData string|love.Data|userdata
-- ---@param width integer
-- ---@param height integer
-- ---@param colorDepth integer # 8=indexed, 16=grayscale, 32=rgba
-- ---@return love.ImageData
-- function Processor.createImageData(pixelData, width, height, colorDepth)
--     -- Convert Love2D Data object to string if needed
--     if type(pixelData) == "userdata" then
--         pixelData = pixelData:getString()
--     end
    
--     local imageData = love.image.newImageData(width, height)
    
--     if colorDepth == 32 then
--         -- RGBA format (4 bytes per pixel)
--         for y = 0, height - 1 do
--             for x = 0, width - 1 do
--                 local index = (y * width + x) * 4
--                 local r = string.byte(pixelData, index + 1) or 0
--                 local g = string.byte(pixelData, index + 2) or 0
--                 local b = string.byte(pixelData, index + 3) or 0
--                 local a = string.byte(pixelData, index + 4) or 255
                
--                 imageData:setPixel(x, y, r / 255, g / 255, b / 255, a / 255)
--             end
--         end
--     elseif colorDepth == 16 then
--         -- Grayscale + Alpha format (2 bytes per pixel)
--         for y = 0, height - 1 do
--             for x = 0, width - 1 do
--                 local index = (y * width + x) * 2
--                 local gray = string.byte(pixelData, index + 1) or 0
--                 local a = string.byte(pixelData, index + 2) or 255
                
--                 imageData:setPixel(x, y, gray / 255, gray / 255, gray / 255, a / 255)
--             end
--         end
--     elseif colorDepth == 8 then
--         -- Indexed color format (1 byte per pixel)
--         -- Note: This requires a palette to convert properly
--         -- For now, treat as grayscale
--         for y = 0, height - 1 do
--             for x = 0, width - 1 do
--                 local index = y * width + x
--                 local gray = string.byte(pixelData, index + 1) or 0
                
--                 imageData:setPixel(x, y, gray / 255, gray / 255, gray / 255, 1.0)
--             end
--         end
--     end
    
--     return imageData
-- end

local ffi = require("ffi")

---@param pixelData string|love.Data|userdata
---@param width integer
---@param height integer
---@param colorDepth integer # 8=indexed, 16=grayscale+alpha, 32=rgba
---@return love.ImageData
function Processor.createImageData(pixelData, width, height, colorDepth)
    -- Normalize to raw Lua string if needed
    if type(pixelData) == "userdata" or type(pixelData) == "love.Data" then
        pixelData = pixelData:getString()
    end

    local inPtr  = ffi.cast("const uint8_t*", pixelData)
    local outLen = width * height * 4

    -- Allocate ByteData for output and grab pointer
    local byteData = love.data.newByteData(outLen)
    local outPtr   = ffi.cast("uint8_t*", byteData:getFFIPointer())

    if colorDepth == 32 then
        -- Direct copy (already RGBA8)
        ffi.copy(outPtr, inPtr, outLen)

    elseif colorDepth == 16 then
        -- Grayscale + Alpha → expand to RGBA
        local src = 0
        local dst = 0
        for i = 0, width * height - 1 do
            local gray = inPtr[src]; src = src + 1
            local a    = inPtr[src]; src = src + 1

            outPtr[dst] = gray; dst = dst + 1
            outPtr[dst] = gray; dst = dst + 1
            outPtr[dst] = gray; dst = dst + 1
            outPtr[dst] = a;    dst = dst + 1
        end

    elseif colorDepth == 8 then
        -- Indexed (no palette → treat as grayscale)
        local src = 0
        local dst = 0
        for i = 0, width * height - 1 do
            local gray = inPtr[src]; src = src + 1

            outPtr[dst] = gray; dst = dst + 1
            outPtr[dst] = gray; dst = dst + 1
            outPtr[dst] = gray; dst = dst + 1
            outPtr[dst] = 255;  dst = dst + 1
        end
    end

    -- Create ImageData directly from ByteData (no extra copy)
    return love.image.newImageData(width, height, "rgba8", byteData)
end

-- Convert Aseprite cel to Love2D Image
---@param cel Aseprite.AsepriteCel
---@param asepriteFile Aseprite.AsepriteFile
---@return love.Image|nil
function Processor.celToImage(cel, asepriteFile)
    if cel.celType ~= 0 and cel.celType ~= 2 then -- Only ASE_CEL_TYPE_RAW or ASE_CEL_TYPE_COMPRESSED
        return nil -- Only image cels can be converted to images
    end
    
    local imageData = Processor.createImageData(
        cel.pixels,
        cel.width, 
        cel.height, 
        asepriteFile.colorDepth
    )
    
    local image = love.graphics.newImage(imageData)
    -- Set nearest neighbor filtering for pixel-perfect rendering
    image:setFilter("nearest", "nearest")
    
    return image
end

-- Create a quad for a specific frame/cel
---@param cel Aseprite.AsepriteCel
---@param canvasWidth integer
---@param canvasHeight integer
---@return love.Quad
function Processor.createQuad(cel, canvasWidth, canvasHeight)
    return love.graphics.newQuad(
        cel.x, 
        cel.y, 
        cel.width, 
        cel.height, 
        canvasWidth, 
        canvasHeight
    )
end

-- Convert an entire Aseprite frame to a Love2D Image
---@param frame Aseprite.AsepriteFrame
---@param asepriteFile Aseprite.AsepriteFile
---@return love.Image
function Processor.frameToImage(frame, asepriteFile)
    local canvasWidth = asepriteFile.canvasWidth
    local canvasHeight = asepriteFile.canvasHeight
    local colorDepth = asepriteFile.colorDepth
    
    -- Create a canvas to composite all visible cels
    local canvas = love.graphics.newCanvas(canvasWidth, canvasHeight, { dpiscale = 1 })
    local oldCanvas = love.graphics.getCanvas()
    
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 0) -- Transparent background
    
    -- Render each visible cel in the frame
    for _, cel in ipairs(frame.cels) do
        local layer = asepriteFile:getLayer(cel.layerIndex + 1) -- Convert 0-based to 1-based indexing
        
        if layer and layer:isVisible() then
            local celImage = nil
            local celX, celY = cel.x, cel.y
            
            if cel.celType == 0 or cel.celType == 2 then -- ASE_CEL_TYPE_RAW or ASE_CEL_TYPE_COMPRESSED
                celImage = Processor.celToImage(cel, asepriteFile)
            elseif cel.celType == 1 then -- ASE_CEL_TYPE_LINKED
                -- Find the original cel in the linked frame
                local linkedFrame = asepriteFile.frames[cel.linkedFrame + 1] -- Convert 0-based to 1-based
                if linkedFrame then
                    for _, linkedCel in ipairs(linkedFrame.cels) do
                        if linkedCel.layerIndex == cel.layerIndex and (linkedCel.celType == 0 or linkedCel.celType == 2) then
                            celImage = Processor.celToImage(linkedCel, asepriteFile)
                            break
                        end
                    end
                end
            end
            
            if celImage then
                -- Apply layer opacity and blend mode
                local oldBlendMode = love.graphics.getBlendMode()
                local blendMode = Processor.convertBlendMode(layer.blendMode)
                
                love.graphics.setBlendMode(blendMode)
                love.graphics.setColor(1, 1, 1, layer.opacity / 255)
                love.graphics.draw(celImage, celX, celY)
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.setBlendMode(oldBlendMode)
            end
        end
    end
    
    love.graphics.setCanvas(oldCanvas)
    
    -- Convert canvas to image
    local imageData = canvas:newImageData()
    local image = love.graphics.newImage(imageData)
    
    -- Set nearest neighbor filtering for pixel-perfect rendering
    image:setFilter("nearest", "nearest")
    
    canvas:release()
    
    return image
end

-- Convert Aseprite blend mode to Love2D blend mode
---@param asepriteBlendMode integer
---@return love.BlendMode|string
function Processor.convertBlendMode(asepriteBlendMode)
    local blendModes = {
        [0] = "alpha",      -- Normal
        [1] = "multiply",   -- Multiply
        [2] = "screen",     -- Screen
        [3] = "add",        -- Addition
        [4] = "subtract",   -- Subtract
        [5] = "alpha",      -- Divide (fallback to alpha)
        [6] = "alpha",      -- Darken (fallback to alpha)
        [7] = "alpha",      -- Lighten (fallback to alpha)
        [8] = "alpha",      -- Color Dodge (fallback to alpha)
        [9] = "alpha",      -- Color Burn (fallback to alpha)
        [10] = "alpha",     -- Hard Light (fallback to alpha)
        [11] = "alpha",     -- Soft Light (fallback to alpha)
        [12] = "alpha",     -- Difference (fallback to alpha)
        [13] = "alpha",     -- Exclusion (fallback to alpha)
    }
    
    return blendModes[asepriteBlendMode] or "alpha"
end

-- Create a sprite sheet from all frames
---@param asepriteFile Aseprite.AsepriteFile
---@return love.Image, love.Quad[]
function Processor.createSpriteSheet(asepriteFile)
    local frames = asepriteFile.frames
    local frameCount = #frames
    
    if frameCount == 0 then
        return nil, {}
    end
    
    local canvasWidth = asepriteFile.canvasWidth
    local canvasHeight = asepriteFile.canvasHeight
    
    -- Calculate sprite sheet dimensions (arrange in a grid)
    local cols = math.ceil(math.sqrt(frameCount))
    local rows = math.ceil(frameCount / cols)
    
    local sheetWidth = cols * canvasWidth
    local sheetHeight = rows * canvasHeight
    
    -- Create sprite sheet canvas
    local canvas = love.graphics.newCanvas(sheetWidth, sheetHeight, { dpiscale = 1 })
    local oldCanvas = love.graphics.getCanvas()
    
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 0)
    
    local quads = {}
    
    -- Render each frame to the sprite sheet
    for i, frame in ipairs(frames) do
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        local x = col * canvasWidth
        local y = row * canvasHeight
        
        -- Create frame image
        local frameImage = Processor.frameToImage(frame, asepriteFile)
        love.graphics.draw(frameImage, x, y)
        
        -- Create quad for this frame
        quads[i] = love.graphics.newQuad(x, y, canvasWidth, canvasHeight, sheetWidth, sheetHeight)
    end
    
    love.graphics.setCanvas(oldCanvas)
    
    -- Convert canvas to image
    local imageData = canvas:newImageData()
    local spriteSheet = love.graphics.newImage(imageData)
    
    -- Set nearest neighbor filtering for pixel-perfect rendering
    spriteSheet:setFilter("nearest", "nearest")
    
    canvas:release()
    
    return spriteSheet, quads
end

-- Create animation data from Aseprite tags
---@param asepriteFile Aseprite.AsepriteFile
---@return table<string, Processor.Animation>
function Processor.createAnimations(asepriteFile)
    local animations = {}
    
    for _, tag in ipairs(asepriteFile.tags) do
        local animation = {
            name = tag.name,
            frames = {},
            totalDuration = 0,
            loopDirection = tag.loopDirection
        }
        
        -- Collect frames for this animation
        for frameIndex = tag.fromFrame, tag.toFrame do
            local frame = asepriteFile.frames[frameIndex + 1] -- Lua is 1-indexed
            if frame then
                table.insert(animation.frames, {
                    index = frameIndex + 1,
                    duration = frame.duration / 1000.0 -- Convert to seconds
                })
                animation.totalDuration = animation.totalDuration + (frame.duration / 1000.0)
            end
        end
        
        animations[tag.name] = animation
    end
    
    -- If no tags exist, create a default animation with all frames
    if #asepriteFile.tags == 0 and #asepriteFile.frames > 0 then
        local animation = {
            name = "default",
            frames = {},
            totalDuration = 0,
            loopDirection = 0 -- Forward
        }
        
        for i, frame in ipairs(asepriteFile.frames) do
            table.insert(animation.frames, {
                index = i,
                duration = frame.duration / 1000.0
            })
            animation.totalDuration = animation.totalDuration + (frame.duration / 1000.0)
        end
        
        animations["default"] = animation
    end
    
    return animations
end

-- Sprite type
---@class Processor.Sprite
---@field spriteSheet love.Image
---@field quads love.Quad[]
---@field animations table<string, Processor.Animation>
---@field canvasWidth integer
---@field canvasHeight integer
---@field frameCount integer
---@field currentAnimation string|nil
---@field currentFrame integer
---@field animationTime number
---@field isPlaying boolean
---@field setAnimation fun(self:Processor.Sprite, animationName:string):boolean
---@field play fun(self:Processor.Sprite)
---@field pause fun(self:Processor.Sprite)
---@field stop fun(self:Processor.Sprite)
---@field update fun(self:Processor.Sprite, dt:number)
---@field draw fun(self:Processor.Sprite, x?:number, y?:number, r?:number, sx?:number, sy?:number, ox?:number, oy?:number, kx?:number, ky?:number)

-- Create a complete Love2D sprite object
---@param asepriteFile Aseprite.AsepriteFile
---@return Processor.Sprite
function Processor.createSprite(asepriteFile)
    local spriteSheet, quads = Processor.createSpriteSheet(asepriteFile)
    local animations = Processor.createAnimations(asepriteFile)
    
    local sprite = {
        spriteSheet = spriteSheet,
        quads = quads,
        animations = animations,
        canvasWidth = asepriteFile.canvasWidth,
        canvasHeight = asepriteFile.canvasHeight,
        frameCount = #asepriteFile.frames,
        
        -- Animation state
        currentAnimation = nil,
        currentFrame = 1,
        animationTime = 0,
        isPlaying = false,
        
        -- Methods
        setAnimation = function(self, animationName)
            if self.animations[animationName] then
                self.currentAnimation = animationName
                self.currentFrame = 1
                self.animationTime = 0
                return true
            end
            return false
        end,
        
        play = function(self)
            self.isPlaying = true
        end,
        
        pause = function(self)
            self.isPlaying = false
        end,
        
        stop = function(self)
            self.isPlaying = false
            self.currentFrame = 1
            self.animationTime = 0
        end,
        
        update = function(self, dt)
            if not self.isPlaying or not self.currentAnimation then
                return
            end
            
            local animation = self.animations[self.currentAnimation]
            if not animation or #animation.frames == 0 then
                return
            end
            
            self.animationTime = self.animationTime + dt
            
            local currentFrameData = animation.frames[self.currentFrame]
            if self.animationTime >= currentFrameData.duration then
                self.animationTime = self.animationTime - currentFrameData.duration
                
                -- Advance to next frame
                if animation.loopDirection == 1 then -- Reverse
                    self.currentFrame = self.currentFrame - 1
                    if self.currentFrame < 1 then
                        self.currentFrame = #animation.frames
                    end
                elseif animation.loopDirection == 2 then -- Ping-pong
                    -- TODO: Implement ping-pong logic
                    self.currentFrame = self.currentFrame + 1
                    if self.currentFrame > #animation.frames then
                        self.currentFrame = 1
                    end
                else -- Forward (default)
                    self.currentFrame = self.currentFrame + 1
                    if self.currentFrame > #animation.frames then
                        self.currentFrame = 1
                    end
                end
            end
        end,
        
        draw = function(self, x, y, r, sx, sy, ox, oy, kx, ky)
            if not self.currentAnimation then
                print("No current animation set")
                return
            end
            
            local animation = self.animations[self.currentAnimation]
            if not animation or #animation.frames == 0 then
                print("Animation not found or has no frames")
                return
            end
            
            local frameData = animation.frames[self.currentFrame]
            local quad = self.quads[frameData.index]
            
            if not quad then
                print(string.format("Quad not found for frame index %d", frameData.index))
                return
            end
            
            if not self.spriteSheet then
                print("Sprite sheet not found")
                return
            end
            
            love.graphics.draw(self.spriteSheet, quad, x or 0, y or 0, r, sx, sy, ox, oy, kx, ky)
        end
    }
    
    -- Set default animation if available
    for name, _ in pairs(animations) do
        sprite:setAnimation(name)
        break
    end
    
    return sprite
end

return Processor