#===============================================================================
#  VN_Window_Text
#  Text display window with typing effect and skip support
#===============================================================================

class VN_Window_Text < Window_Base
  attr_reader :text_finished
  attr_reader :typing
  attr_accessor :type_speed

  def initialize
    super(VN_Config::TEXT_BOX_X, VN_Config::TEXT_BOX_Y,
          VN_Config::TEXT_BOX_WIDTH, VN_Config::TEXT_BOX_HEIGHT)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.z = 200
    self.windowskin = RPG::Cache.windowskin(VN_Config::WINDOWSKIN)
    @full_text = ""
    @displayed_chars = 0
    @type_speed = VN_Config::DEFAULT_TYPE_SPEED
    @type_timer = 0
    @text_finished = true
    @typing = false
    @line_height = 24
    @margin_x = 12
    @margin_y = 8
  end

  def set_text(text)
    @full_text = text.to_s.clone
    @displayed_chars = 0
    @type_timer = 0
    @text_finished = false
    @typing = true
    refresh
  end

  def skip_typing
    @displayed_chars = @full_text.length
    @typing = false
    @text_finished = true
    refresh
  end

  def clear
    @full_text = ""
    @displayed_chars = 0
    @text_finished = true
    @typing = false
    refresh
  end

  def refresh
    self.contents.clear
    display_text = @full_text[0, @displayed_chars]
    draw_text_ex(@margin_x, @margin_y, display_text)
  end

  def draw_text_ex(x, y, text)
    return if text.nil? || text.empty?

    # Simple word wrapping
    words = text.split(/( )/)
    cx = x
    cy = y
    max_width = self.contents.width - @margin_x * 2

    words.each do |word|
      word_width = self.contents.text_size(word).width

      if cx + word_width > x + max_width && cx > x
        cx = x
        cy += @line_height
      end

      # Draw shadow
      self.contents.font.color = VN_Config::SHADOW_COLOR
      self.contents.draw_text(cx + 1, cy + 1, word_width, @line_height, word)

      # Draw text
      self.contents.font.color = VN_Config::TEXT_COLOR
      self.contents.draw_text(cx, cy, word_width, @line_height, word)

      cx += word_width
    end
  end

  def update
    super
    return unless @typing

    @type_timer += 1
    if @type_timer >= @type_speed
      @type_timer = 0
      @displayed_chars += 1

      # Play typing SE (optional, every few chars)
      if @displayed_chars % 4 == 0 && VN_Config::TYPE_SE
        # Audio.se_play("Audio/SE/#{VN_Config::TYPE_SE}", 60, 100) rescue nil
      end

      if @displayed_chars >= @full_text.length
        @displayed_chars = @full_text.length
        @typing = false
        @text_finished = true
      end
      refresh
    end
  end
end
