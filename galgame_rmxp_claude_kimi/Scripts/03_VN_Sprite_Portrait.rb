#===============================================================================
#  VN_Sprite_Portrait
#  Handles character portrait display with slide/fade animations
#===============================================================================

class VN_Sprite_Portrait < Sprite
  attr_reader :character_name
  attr_reader :emotion
  attr_reader :position
  attr_reader :active

  def initialize(viewport = nil)
    super(viewport)
    self.z = 100
    @character_name = ""
    @emotion = ""
    @position = :center
    @active = false
    @target_x = 0
    @target_y = 0
    @target_opacity = 255
    @slide_speed = 8
    @fade_speed = 12
  end

  def set_portrait(char_name, emotion, position = :center, active = true)
    @character_name = char_name
    @emotion = emotion
    @position = position
    @active = active

    filename = "portrait_#{char_name}_#{emotion}"
    begin
      self.bitmap = RPG::Cache.picture(filename)
    rescue
      # Fallback to neutral if emotion missing
      filename = "portrait_#{char_name}_neutral"
      self.bitmap = RPG::Cache.picture(filename)
    end

    # Center the sprite
    self.ox = self.bitmap.width / 2 if self.bitmap
    self.oy = self.bitmap.height / 2 if self.bitmap

    # Set target position
    case position
    when :left
      @target_x = VN_Config::PORTRAIT_LEFT
    when :right
      @target_x = VN_Config::PORTRAIT_RIGHT
    else
      @target_x = VN_Config::PORTRAIT_CENTER
    end
    @target_y = VN_Config::PORTRAIT_Y

    # Start off-screen or faded if entering
    if self.x == 0 && self.y == 0
      self.x = @target_x + (position == :left ? -80 : (position == :right ? 80 : 0))
      self.y = @target_y + 20
      self.opacity = 0
    end

    update_active_state
  end

  def move_to(position)
    @position = position
    case position
    when :left
      @target_x = VN_Config::PORTRAIT_LEFT
    when :right
      @target_x = VN_Config::PORTRAIT_RIGHT
    else
      @target_x = VN_Config::PORTRAIT_CENTER
    end
  end

  def set_active(active)
    @active = active
    update_active_state
  end

  def update_active_state
    if @active
      self.tone = Tone.new(0, 0, 0, 0)
    else
      self.tone = Tone.new(-40, -40, -40, 0)  # Darken inactive portraits
    end
  end

  def exit
    @target_opacity = 0
    case @position
    when :left
      @target_x = VN_Config::PORTRAIT_LEFT - 80
    when :right
      @target_x = VN_Config::PORTRAIT_RIGHT + 80
    else
      @target_y = VN_Config::PORTRAIT_Y + 40
    end
  end

  def update
    super
    return unless self.bitmap

    # Smooth slide
    if (self.x - @target_x).abs > @slide_speed
      self.x += (@target_x > self.x) ? @slide_speed : -@slide_speed
    else
      self.x = @target_x
    end

    if (self.y - @target_y).abs > @slide_speed
      self.y += (@target_y > self.y) ? @slide_speed : -@slide_speed
    else
      self.y = @target_y
    end

    # Smooth fade
    if self.opacity < @target_opacity
      self.opacity = [self.opacity + @fade_speed, @target_opacity].min
    elsif self.opacity > @target_opacity
      self.opacity = [self.opacity - @fade_speed, @target_opacity].max
    end
  end

  def fully_visible?
    self.opacity >= @target_opacity && self.x == @target_x && self.y == @target_y
  end

  def exited?
    @target_opacity == 0 && self.opacity <= 0
  end
end
