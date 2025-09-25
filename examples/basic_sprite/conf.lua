function love.conf(t)
    -- Allow Love2D to access files outside the game directory
    t.identity = nil  -- This allows access to the source directory
    t.appendidentity = false
    t.externalstorage = false
    
    -- Window configuration
    t.window.title = "Aseprite Love2D Example"
    t.window.width = 800
    t.window.height = 600
    t.window.resizable = true
end