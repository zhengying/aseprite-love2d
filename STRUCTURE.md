# Aseprite Love2D Port - Project Structure

This document outlines the structure of the Love2D port of AsepriteDotNet.

## Directory Structure

```
aseprite-love2d/
├── init.lua                    # Main entry point and convenience functions
├── README.md                   # Comprehensive documentation
├── STRUCTURE.md                # This file - project structure overview
│
├── src/                        # Source modules
│   ├── aseprite.lua            # Core Aseprite data structures and types
│   ├── binary_reader.lua       # Binary data reader utilities
│   ├── common.lua              # Shared utility functions
│   ├── document.lua            # Low-level file and chunk structures
│   ├── file_loader.lua         # Main Aseprite file parsing logic
│   ├── processor.lua           # Love2D conversions (images, quads, animations, sprites)
│   └── types.lua               # Constants, enums, and helpers
│
└── examples/                   # Example projects
    ├── basic_sprite/           # Simple sprite loading example
    │   ├── character.aseprite
    │   ├── conf.lua
    │   └── main.lua
    └── sprite_sheet/           # Advanced sprite sheet example
        ├── character.aseprite
        └── main.lua
```

## Module Overview

### Core Parsing (src/)

**binary_reader.lua**
- Handles binary data reading with proper endianness
- Supports Aseprite data types (bytes, words, dwords, strings)
- Provides file seeking and buffer utilities

**file_loader.lua**
- Main file parsing logic
- Reads and validates headers
- Processes all chunk types (layers, cels, tags, palette, slices, tilesets, user data)
- Handles frame iteration and data collection

### Data Structures (src/)

**aseprite.lua** - Core Aseprite objects:
- `AsepriteFile` - Main file container
- `AsepriteFrame` - Individual animation frames
- `AsepriteLayer` - Layer hierarchy (Image, Group, Tilemap)
- `AsepriteCel` - Frame content (Image, Linked, Tilemap)
- `AsepriteTag` - Animation definitions
- `AsepriteSlice` - 9-patch and UI data
- `AsepriteTileset` - Tile collections
- `AsepritePalette` - Color palettes
- `AsepriteUserData` - Custom metadata

**document.lua** - Low-level structures:
- File and frame headers
- Chunk headers and properties
- Property structures for different chunk types

**types.lua** - Constants and utilities:
- Magic numbers and chunk type constants
- Layer, cel, and blend mode enums
- Flag definitions and helper functions

### Love2D Integration (src/)

**processor.lua** - Love2D conversion:
- Converts pixel data to Love2D ImageData/Images with pixel-perfect filtering
- Advanced layer compositing including linked cel support (cel type 1)
- Creates sprite sheets with optimal layouts
- Generates Love2D Quads for frame access
- Builds animation data from Aseprite tags
- Provides complete sprite objects with playback methods
- Nearest-neighbor filtering for crisp pixel art rendering

### Utilities (src/)

**common.lua**
- Shared utility functions
- Zlib decompression helper via Love2D's `love.data.decompress`

## Key Updates Compared to Earlier Layouts

- Consolidated modules under `src/` instead of nested directories like `io/`, `aseprite/`, `compression/`, and `love2d/`
- `init.lua` now uses module-relative requires derived from `(...)`, e.g., `require(path .. ".src.file_loader")`
- Added LuaCATS annotations across core modules (`document.lua`, `file_loader.lua`, `processor.lua`, `types.lua`, `init.lua`) to improve IDE tooling and type hints
- Fixed inconsistent references to decompression helpers to consistently use Love2D's `love.data.decompress`

## Usage Patterns

### Simple Usage
```lua
local AsepriteLove2D = require('aseprite-love2d')
local sprite, err = AsepriteLove2D.loadSprite("character.aseprite")
if sprite then
  sprite:setAnimation("walk")
  sprite:play()
end
```

### Advanced Usage
```lua
local asepriteFile = AsepriteLove2D.loadFile("character.aseprite")
local spriteSheet, quads = AsepriteLove2D.createSpriteSheet(asepriteFile)
local animations = AsepriteLove2D.createAnimations(asepriteFile)
-- Custom sprite management...
```

## Compatibility

- Love2D Version: 11.0+ (uses modern Love2D APIs including `love.data.decompress`)
- Aseprite: Supports official file format features
- Platforms: All platforms supported by Love2D

## Extension Points

- Custom processors for alternative outputs
- Additional chunk types as Aseprite evolves
- New sprite object types and animation systems
- Performance enhancements (caching, streaming)