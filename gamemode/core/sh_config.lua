print("[FNaF World] Loading Config...")
-- =============================================================================
-- GAME CONFIGURATION
-- =============================================================================

-- Global scale multiplier for all 2D assets
SPRITE_SCALE = 2

-- Tile size in pixels (for the 2D world grid)
TILE_SIZE = 32 * SPRITE_SCALE

-- World dimensions in tiles (increased to cover the screen)
WORLD_WIDTH = 100
WORLD_HEIGHT = 100

-- Player movement speed in pixels per second
PLAYER_SPEED = 120

-- Animation frame duration in seconds
ANIM_FRAME_TIME = 0.25

-- Player sprite scale (how many pixels to draw the player sprite)
-- We use 40 as the base for the player to make them slightly larger than tiles
PLAYER_SPRITE_SIZE = 40 * SPRITE_SCALE

-- =============================================================================
-- DIRECTION CONSTANTS
-- =============================================================================
DIR_DOWN = 1   -- Forward (facing camera)
DIR_RIGHT = 2
DIR_LEFT = 3
DIR_UP = 4     -- Backward (away from camera)

-- Other Constants
OVERLAY_TEXTURE = "fnafworld/interface/lines/lines-small1.png"
HILLS_TEXTURE = "fnafworld/worlds/titles/hills.png"
PLAYER_NAME_FONT = "FNaFWorld_PlayerName"
MOVE_SOUND = "fnafworld/player/move.wav"

-- Cloud Configuration
CLOUD_TEXTURE = "fnafworld/worlds/details/cloud.png"
CLOUD_COUNT = 8
CLOUD_SPEED_MIN = 10
CLOUD_SPEED_MAX = 30
CLOUD_OPACITY = 120 -- 0-255
CLOUD_SCALE_MIN = 0.8
CLOUD_SCALE_MAX = 1.5

-- Bird Configuration
BIRD_TEXTURE_SIT = "fnafworld/worlds/details/bird.png"
BIRD_TEXTURE_FLY = {
    "fnafworld/effects/bird/bird1.png",
    "fnafworld/effects/bird/bird2.png",
    "fnafworld/effects/bird/bird3.png"
}
BIRD_COUNT = 15
BIRD_SCARE_DISTANCE = 150 -- Pixels
BIRD_FLY_SPEED = 300
BIRD_ANIM_SPEED = 0.1
BIRD_SCALE = 0.6

function FNaFWorld.GetWorldCenter()
    -- Offset slightly left (40, 50) to keep spawn/NPCs comfortably in Fazbear Hills (region < 60)
    return 40, 50
end

print("[FNaF World] Config Loaded.")
