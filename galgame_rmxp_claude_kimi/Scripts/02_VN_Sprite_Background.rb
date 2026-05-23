#===============================================================================
#  VN_Sprite_Background
#  Handles background image display with fade transitions
#===============================================================================

class VN_Sprite_Background < Sprite
  attr_reader :target_bitmap

  def initialize(viewport = nil)
    super(viewport)
    self.x = 0
    self.y = 0
    self.z = 0
    @target_bitmap = nil
    @fade_count = 0
    @fade_duration = 0
    @old_bitmap = nil
    @transition_type = :fade  # :fade, :cut
  end

  def set_background(filename, transition = :fade, duration = 30)
    if @target_bitmap && !@target_bitmap.disposed?
      @old_bitmap = @target_bitmap.dup
    end
    path = "Graphics/Pictures/#{filename}"
    @target_bitmap = RPG::Cache.picture(filename)
    self.bitmap = @target_bitmap
    @transition_type = transition
    @fade_duration = duration
    @fade_count = 0

    if transition == :fade && @old_bitmap
      self.opacity = 0
    else
      self.opacity = 255
      if @old_bitmap
        @old_bitmap.dispose rescue nil
        @old_bitmap = nil
      end
    end
  end

  def update
    super
    if @transition_type == :fade && @fade_count < @fade_duration && @old_bitmap
      @fade_count += 1
      self.opacity = (@fade_count * 255.0 / @fade_duration).to_i
      if @fade_count >= @fade_duration
        @old_bitmap.dispose rescue nil
        @old_bitmap = nil
        self.opacity = 255
      end
    end
  end

  def dispose
    @old_bitmap.dispose rescue nil if @old_bitmap
    super
  end
end
