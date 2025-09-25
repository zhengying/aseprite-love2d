-- Advanced Sprite Sheet Example for Love2D
-- This example demonstrates sprite sheet creation and multiple sprite instances

-- Add the aseprite-love2d library to the package path
package.path = package.path .. ";../../../?.lua;../../../?/init.lua"


local AsepriteLove2D = require('aseprite-love2d')

local asepriteFile
local spriteSheet
local quads
local animations
local sprites = {}

function love.load()
    -- Try to load an Aseprite file
    asepriteFile, errorMessage = AsepriteLove2D.loadFile("character.aseprite")
    
    if not asepriteFile then
        print("Failed to load Aseprite file: " .. (errorMessage or "Unknown error"))
        createFallbackData()
    else
        print("Aseprite file loaded successfully!")
        print("Canvas size: " .. asepriteFile.canvasWidth .. "x" .. asepriteFile.canvasHeight)
        print("Frame count: " .. #asepriteFile.frames)
        print("Layer count: " .. #asepriteFile.layers)
        print("Tag count: " .. #asepriteFile.tags)
        
        -- Create sprite sheet and animations
        spriteSheet, quads = AsepriteLove2D.createSpriteSheet(asepriteFile)
        animations = AsepriteLove2D.createAnimations(asepriteFile)
        
        -- Create multiple sprite instances
        createSpriteInstances()
    end
end

function createSpriteInstances()
    -- Create several sprite instances with different positions and animations
    for i = 1, 5 do
        local sprite = {
            x = math.random(50, love.graphics.getWidth() - 50),
            y = math.random(50, love.graphics.getHeight() - 50),
            currentAnimation = nil,
            currentFrame = 1,
            animationTime = 0,
            isPlaying = true,
            scale = math.random(50, 150) / 100, -- Random scale between 0.5 and 1.5
            
            setAnimation = function(self, name)
                if animations[name] then
                    self.currentAnimation = name
                    self.currentFrame = 1
                    self.animationTime = 0
                    return true
                end
                return false
            end,
            
            update = function(self, dt)
                if not self.isPlaying or not self.currentAnimation then
                    return
                end
                
                local animation = animations[self.currentAnimation]
                if not animation or #animation.frames == 0 then
                    return
                end
                
                self.animationTime = self.animationTime + dt
                
                local currentFrameData = animation.frames[self.currentFrame]
                if self.animationTime >= currentFrameData.duration then
                    self.animationTime = self.animationTime - currentFrameData.duration
                    
                    -- Advance to next frame
                    self.currentFrame = self.currentFrame + 1
                    if self.currentFrame > #animation.frames then
                        self.currentFrame = 1
                    end
                end
            end,
            
            draw = function(self)
                if not self.currentAnimation then
                    return
                end
                
                local animation = animations[self.currentAnimation]
                if not animation or #animation.frames == 0 then
                    return
                end
                
                local frameData = animation.frames[self.currentFrame]
                local quad = quads[frameData.index]
                
                love.graphics.draw(spriteSheet, quad, self.x, self.y, 0, self.scale, self.scale)
            end
        }
        
        -- Set a random animation
        local animationNames = {}
        for name, _ in pairs(animations) do
            table.insert(animationNames, name)
        end
        
        if #animationNames > 0 then
            local randomAnimation = animationNames[math.random(#animationNames)]
            sprite:setAnimation(randomAnimation)
        end
        
        table.insert(sprites, sprite)
    end
end

function love.update(dt)
    for _, sprite in ipairs(sprites) do
        sprite:update(dt)
    end
end

function love.draw()
    if spriteSheet then
        -- Draw all sprite instances
        for _, sprite in ipairs(sprites) do
            sprite:draw()
        end
        
        -- Draw debug information
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print("Sprite Sheet Example", 10, 10)
        love.graphics.print("Sprite instances: " .. #sprites, 10, 30)
        
        if asepriteFile then
            love.graphics.print("Canvas: " .. asepriteFile.canvasWidth .. "x" .. asepriteFile.canvasHeight, 10, 50)
            love.graphics.print("Frames: " .. #asepriteFile.frames, 10, 70)
        end
        
        -- List available animations
        local y = 90
        love.graphics.print("Available animations:", 10, y)
        y = y + 20
        for name, animation in pairs(animations) do
            love.graphics.print("  " .. name .. " (" .. #animation.frames .. " frames)", 10, y)
            y = y + 15
        end
        
        love.graphics.print("Press R to respawn sprites", 10, love.graphics.getHeight() - 40)
        love.graphics.print("Press SPACE to toggle animation", 10, love.graphics.getHeight() - 20)
    else
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.print("Error: Failed to load Aseprite file", 10, 10)
        love.graphics.print("Place a .aseprite file named 'character.aseprite' in this directory", 10, 30)
    end
end

function love.keypressed(key)
    if key == "r" then
        sprites = {}
        if asepriteFile then
            createSpriteInstances()
        end
    elseif key == "space" then
        for _, sprite in ipairs(sprites) do
            sprite.isPlaying = not sprite.isPlaying
        end
    end
end

function createFallbackData()
    -- Create fallback data when no Aseprite file is available
    local imageData = love.image.newImageData(64, 32)
    
    -- Create two frames side by side
    for y = 0, 31 do
        for x = 0, 63 do
            local frame = math.floor(x / 32)
            local localX = x % 32
            
            local r = frame == 0 and 1 or 0.5
            local g = (localX / 31)
            local b = (y / 31)
            imageData:setPixel(x, y, r, g, b, 1)
        end
    end
    
    spriteSheet = love.graphics.newImage(imageData)
    quads = {
        love.graphics.newQuad(0, 0, 32, 32, 64, 32),
        love.graphics.newQuad(32, 0, 32, 32, 64, 32)
    }
    
    animations = {
        default = {
            name = "default",
            frames = {
                {index = 1, duration = 0.5},
                {index = 2, duration = 0.5}
            },
            totalDuration = 1.0,
            loopDirection = 0
        }
    }
    
    asepriteFile = {
        canvasWidth = 32,
        canvasHeight = 32,
        frames = {{}, {}}
    }
    
    createSpriteInstances()
end