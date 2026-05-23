#===============================================================================
#  VN_Window_Name
#  Name tag window above text box
#===============================================================================

class VN_Window_Name < Window_Base
  attr_reader :name

  def initialize
    super(VN_Config::NAME_BOX_X, VN_Config::NAME_BOX_Y,
          VN_Config::NAME_BOX_WIDTH, VN_Config::NAME_BOX_HEIGHT)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.z = 210
    self.windowskin = RPG::Cache.windowskin(VN_Config::WINDOWSKIN)
    @name = ""
  end

  def set_name(name)
    @name = name.to_s
    refresh
    self.visible = !@name.empty?
  end

  def clear
    @name = ""
    self.visible = false
    refresh
  end

  def refresh
    self.contents.clear
    return if @name.empty?
    self.contents.font.color = VN_Config::NAME_COLOR
    self.contents.font.bold = true
    self.contents.draw_text(4, 0, self.contents.width - 8, 20, @name, 1)
    self.contents.font.bold = false
  end
end
