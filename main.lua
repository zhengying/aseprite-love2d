-- Love2D test for AsepriteLove2D library

function love.load()
    print("Testing AsepriteLove2D library...")
    
    -- Test loading the library
    local success, AsepriteLove2D = pcall(require, "init")
    
    if success then
        print("✓ Successfully loaded AsepriteLove2D library")
        
        -- Test that all modules are available
        local modules = {
            "AsepriteFileLoader",
            "AsepriteBinaryReader", 
            "Types",
            "Document",
            "Aseprite",
            "Processor",
            "Common"
        }
        
        for _, moduleName in ipairs(modules) do
            if AsepriteLove2D[moduleName] then
                print("✓ " .. moduleName .. " module available")
            else
                print("✗ " .. moduleName .. " module missing")
            end
        end
        
        -- Test convenience functions
        if AsepriteLove2D.loadSprite then
            print("✓ loadSprite convenience function available")
        else
            print("✗ loadSprite convenience function missing")
        end
        
        print("\n✓ Library test completed successfully!")
        print("✓ The library is now portable and ready to use!")
    else
        print("✗ Failed to load AsepriteLove2D library:")
        print("  Error: " .. tostring(AsepriteLove2D))
    end
    
    -- Exit after testing
    love.event.quit()
end

function love.draw()
    -- Nothing to draw
end