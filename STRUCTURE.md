# Aseprite Love2D Port - Project Structure

This document outlines the complete structure of the Love2D port of AsepriteDotNet.

## Directory Structure

```
aseprite-love2d/
├── init.lua                    # Main entry point and convenience functions
├── README.md                   # Comprehensive documentation
├── STRUCTURE.md               # This file - project structure overview
│
├── io/                        # Input/Output modules
│   ├── AsepriteBinaryReader.lua   # Binary data reading utilities
│   └── AsepriteFileLoader.lua     # Main file parsing logic
│
├── aseprite/                  # Core Aseprite data structures
│   ├── init.lua               # Main Aseprite data types (AsepriteFile, etc.)
│   ├── document/              # Document-level structures
│   │   └── init.lua           # Properties and headers (FileHeader, etc.)
│   └── types/                 # Type definitions and constants
│       └── init.lua           # Enums, constants, and type utilities
│
├── compression/               # Compression utilities
│   └── zlib.lua              # Zlib decompression support
│
├── common/                    # Common utilities
│   └── init.lua              # Shared utility functions
│
├── love2d/                    # Love2D-specific modules
│   └── processor.lua         # Converts Aseprite data to Love2D objects
│
└── examples/                  # Example projects
    ├── basic_sprite/          # Simple sprite loading example
    │   └── main.lua
    └── sprite_sheet/          # Advanced sprite sheet example
        └── main.lua
```

## Module Overview

### Core Parsing (`io/`)

**AsepriteBinaryReader.lua**
- Handles binary data reading with proper endianness
- Supports all Aseprite data types (bytes, words, dwords, strings, etc.)
- Manages file seeking and compression
- Provides Love2D-compatible data reading

**AsepriteFileLoader.lua**
- Main file parsing logic
- Reads file headers and validates format
- Processes all chunk types (layers, cels, tags, palette, etc.)
- Handles frame iteration and data collection

### Data Structures (`aseprite/`)

**init.lua** - Core Aseprite objects:
- `AsepriteFile` - Main file container
- `AsepriteFrame` - Individual animation frames
- `AsepriteLayer` - Layer hierarchy (Image, Group, Tilemap)
- `AsepriteCel` - Frame content (Image, Linked, Tilemap)
- `AsepriteTag` - Animation definitions
- `AsepriteSlice` - 9-patch and UI data
- `AsepriteTileset` - Tile collections
- `AsepritePalette` - Color palettes
- `AsepriteUserData` - Custom metadata

**document/init.lua** - Low-level structures:
- File and frame headers
- Chunk headers and properties
- All property structures for different chunk types

**types/init.lua** - Constants and utilities:
- Magic numbers and chunk type constants
- Layer, cel, and blend mode enums
- Flag definitions and helper functions

### Love2D Integration (`love2d/`)

**processor.lua** - Love2D conversion:
- Converts pixel data to Love2D ImageData/Images with pixel-perfect filtering
- Advanced layer compositing including linked cel support (cel type 1)
- Creates sprite sheets with optimal layouts
- Generates Love2D Quads for frame access
- Builds animation data from Aseprite tags
- Provides complete sprite objects with playback methods
- Automatic nearest-neighbor filtering for crisp pixel art rendering

### Utilities

**compression/zlib.lua**
- Zlib decompression using Love2D's built-in functions
- Fallback error handling for unsupported compression

**common/init.lua**
- Shared utility functions
- Common data structures and helpers

## Key Features Implemented

### ✅ Complete Aseprite Format Support
- All chunk types (Layer, Cel, Tags, Palette, Slice, Tileset, User Data)
- All color depths (8-bit indexed, 16-bit grayscale, 32-bit RGBA)
- Compression support (Zlib)
- Layer compositing with blend modes and opacity
- Animation timing and loop directions

### ✅ Love2D Integration
- Native Love2D Image and Quad generation
- Sprite sheet creation with optimal packing
- Animation system with proper timing
- Blend mode conversion (where supported)
- Memory-efficient pixel data handling

### ✅ Developer Experience
- Simple API for basic usage (`loadSprite()`)
- Advanced API for custom processing
- Comprehensive documentation with examples
- Error handling and debugging support
- Performance optimizations for Love2D

## Usage Patterns

### Simple Usage
```lua
local AsepriteLove2D = require('aseprite-love2d')
local sprite = AsepriteLove2D.loadSprite("character.aseprite")
sprite:setAnimation("walk")
sprite:play()
```

### Advanced Usage
```lua
local asepriteFile = AsepriteLove2D.loadFile("character.aseprite")
local spriteSheet, quads = AsepriteLove2D.createSpriteSheet(asepriteFile)
local animations = AsepriteLove2D.createAnimations(asepriteFile)
-- Custom sprite management...
```

## Performance Characteristics

- **Memory Efficient**: Converts data to Love2D's native formats
- **CPU Optimized**: Minimal processing during gameplay
- **GPU Friendly**: Uses Love2D's optimized rendering pipeline
- **Scalable**: Supports both single sprites and sprite sheets

## Compatibility

- **Love2D Version**: 11.0+ (uses modern Love2D APIs)
- **Aseprite Version**: All versions (follows official file format spec)
- **Platforms**: All platforms supported by Love2D
- **Color Modes**: RGBA, Grayscale+Alpha, Indexed (with conversion)

## Extension Points

The architecture allows for easy extension:

1. **Custom Processors**: Add new Love2D conversion methods
2. **Additional Chunk Types**: Extend parsing for new Aseprite features
3. **Output Formats**: Create new sprite object types
4. **Optimization**: Add caching or streaming for large files

This port maintains the same level of detail and functionality as the original C# implementation while being fully adapted for Love2D's ecosystem and performance characteristics.