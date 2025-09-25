-- Basic Aseprite Sprite Example for Love2D
-- This example demonstrates how to load and animate an Aseprite file

-- Add the aseprite-love2d library to the package path
package.path = package.path .. ";../../../?.lua;../../../?/init.lua"


local AsepriteLove2D = require('aseprite-love2d')

local sprite
local errorMessage

function love.load()
    love.graphics.setBackgroundColor(0.3, 0.3, 0.3)
    -- Try to load an Aseprite file
    -- Replace "character.aseprite" with your actual Aseprite file
    sprite, errorMessage = AsepriteLove2D.loadSprite("character.aseprite")
    
    if not sprite then
        print("Failed to load sprite: " .. (errorMessage or "Unknown error"))
        -- Create a fallback sprite for demonstration
        createFallbackSprite()
    else
        print("Sprite loaded successfully!")
        print(string.format("Sprite dimensions: %dx%d", sprite.canvasWidth or 0, sprite.canvasHeight or 0))
        print(string.format("Frame count: %d", sprite.frameCount or 0))
        
        -- List available animations
        local animationNames = {}
        for name, _ in pairs(sprite.animations) do
            table.insert(animationNames, name)
        end
        print("Available animations: " .. table.concat(animationNames, ", "))
        
        -- Start playing the first animation
        if #animationNames > 0 then
            sprite:setAnimation(animationNames[1])
            sprite:play()
            print(string.format("Playing animation: %s", animationNames[1]))
        end
    end
end

function love.update(dt)
    if sprite then
        sprite:update(dt)
    end
end

function love.draw()
    if sprite then
        -- Scale up the sprite to make it more visible
        local scale = 1
        local scaledWidth = (sprite.canvasWidth or 32) * scale
        local scaledHeight = (sprite.canvasHeight or 32) * scale
        
        -- Draw the sprite at the center of the screen
        local x = love.graphics.getWidth() / 2 - scaledWidth / 2
        local y = love.graphics.getHeight() / 2 - scaledHeight / 2
        
        -- Draw the sprite scaled up
        love.graphics.setColor(1, 1, 1, 1)
        sprite:draw(x, y, 0, scale, scale)
        
        -- Draw the whole spritesheet as a preview
        if sprite.spriteSheet then
            local sheet = sprite.spriteSheet
            local sw, sh = sheet:getWidth(), sheet:getHeight()
            local maxW = love.graphics.getWidth() * 0.4
            local maxH = love.graphics.getHeight() * 0.4
            local s = math.min(1, maxW / sw, maxH / sh)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.print("Spritesheet preview:", 10, 110)
            love.graphics.draw(sheet, 10, 130, 0, s, s)
        end
        
        -- Draw some debug information
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print("Current Animation: " .. (sprite.currentAnimation or "None"), 10, 10)
        love.graphics.print("Current Frame: " .. sprite.currentFrame, 10, 30)
        love.graphics.print("Is Playing: " .. tostring(sprite.isPlaying), 10, 50)
        love.graphics.print("Press SPACE to play/pause", 10, 70)
        love.graphics.print("Press 1-9 to switch animations", 10, 90)
    else
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.print("Error: " .. (errorMessage or "Failed to load sprite"), 10, 10)
        love.graphics.print("Place a .aseprite file named 'character.aseprite' in this directory", 10, 30)
    end
end

function love.keypressed(key)
    if not sprite then return end
    
    if key == "space" then
        if sprite.isPlaying then
            sprite:pause()
        else
            sprite:play()
        end
    elseif key >= "1" and key <= "9" then
        local animationNames = {}
        for name, _ in pairs(sprite.animations) do
            table.insert(animationNames, name)
        end
        
        local index = tonumber(key)
        if animationNames[index] then
            sprite:setAnimation(animationNames[index])
            sprite:play()
        end
    end
end

function createFallbackSprite()
    -- Create a simple fallback sprite for demonstration when no Aseprite file is available
    local imageData = love.image.newImageData(32, 32)
    
    -- Create a simple pattern
    for y = 0, 31 do
        for x = 0, 31 do
            local r = (x / 31)
            local g = (y / 31)
            local b = ((x + y) % 2)
            imageData:setPixel(x, y, r, g, b, 1)
        end
    end
    
    local image = love.graphics.newImage(imageData)
    local quad = love.graphics.newQuad(0, 0, 32, 32, 32, 32)
    
    sprite = {
        spriteSheet = image,
        quads = {quad},
        animations = {
            default = {
                name = "default",
                frames = {{index = 1, duration = 1.0}},
                totalDuration = 1.0,
                loopDirection = 0
            }
        },
        canvasWidth = 32,
        canvasHeight = 32,
        frameCount = 1,
        currentAnimation = "default",
        currentFrame = 1,
        animationTime = 0,
        isPlaying = true,
        
        setAnimation = function(self, name)
            if self.animations[name] then
                self.currentAnimation = name
                self.currentFrame = 1
                self.animationTime = 0
                return true
            end
            return false
        end,
        
        play = function(self) self.isPlaying = true end,
        pause = function(self) self.isPlaying = false end,
        stop = function(self) self.isPlaying = false; self.currentFrame = 1; self.animationTime = 0 end,
        
        update = function(self, dt)
            -- Simple fallback update
        end,
        
        draw = function(self, x, y)
            love.graphics.draw(self.spriteSheet, self.quads[1], x or 0, y or 0)
        end
    }
end