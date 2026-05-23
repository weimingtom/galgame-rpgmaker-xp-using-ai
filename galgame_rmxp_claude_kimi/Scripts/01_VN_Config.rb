#===============================================================================
#  VN_Config
#  Configuration module for the Visual Novel system
#===============================================================================

module VN_Config
  # Screen dimensions (RMXP default)
  SCREEN_WIDTH  = 640
  SCREEN_HEIGHT = 480

  # Text window settings
  TEXT_BOX_HEIGHT = 140
  TEXT_BOX_Y      = SCREEN_HEIGHT - TEXT_BOX_HEIGHT - 10
  TEXT_BOX_X      = 20
  TEXT_BOX_WIDTH  = SCREEN_WIDTH - 40

  # Name box settings
  NAME_BOX_WIDTH  = 160
  NAME_BOX_HEIGHT = 36
  NAME_BOX_X      = TEXT_BOX_X + 10
  NAME_BOX_Y      = TEXT_BOX_Y - NAME_BOX_HEIGHT + 8

  # Portrait positions (x coordinate for center of portrait)
  PORTRAIT_LEFT   = 120
  PORTRAIT_CENTER = 320
  PORTRAIT_RIGHT  = 520
  PORTRAIT_Y      = 80

  # Typing speed (frames per character)
  DEFAULT_TYPE_SPEED = 2

  # Colors
  TEXT_COLOR       = Color.new(255, 255, 255)
  NAME_COLOR       = Color.new(255, 240, 200)
  SHADOW_COLOR     = Color.new(0, 0, 0, 128)
  CHOICE_TEXT_COLOR = Color.new(255, 255, 255)

  # Windowskin
  WINDOWSKIN = "vn_skin"

  # Audio
  TYPE_SE = "type_se"       # Sound effect for typing (optional)
  SELECT_SE = "decision"    # Sound effect for choice selection
  CONFIRM_SE = "decision"   # Sound effect for confirming choice

  # Transition duration
  TRANSITION_DURATION = 30
end
