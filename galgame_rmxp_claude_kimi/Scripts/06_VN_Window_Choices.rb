#===============================================================================
#  VN_Window_Choices
#  Choice selection window for branching decisions
#===============================================================================

class VN_Window_Choices < Window_Selectable
  attr_reader :choices
  attr_reader :index_vn
  attr_reader :index_backup
  
  def initialize
    super(0, 0, 320, 160)
    self.z = 300
    self.windowskin = RPG::Cache.windowskin(VN_Config::WINDOWSKIN)
    @choices = []
    @index_vn = -1 #0
#print("VN_Window_Choices index_vn=0 1");
    self.visible = false
    self.active = false
    refresh
  end

  def set_choices(choice_array)
    @choices = choice_array
    @index_vn = -1 #0
    @index_backup = @index_vn
#print("VN_Window_Choices index_vn=0 2");
    
    # Resize window based on choice count
    item_count = @choices.length
    new_height = [item_count * 32 + 64, 200].min
    new_width = 320

    #####FIXME: move here
    if self.contents
      self.contents.dispose
    end
    self.contents = Bitmap.new(new_width - 32, new_height - 32)
    #####
    
    # Find widest choice
    @choices.each do |c|
      w = self.contents.text_size(c.to_s).width + 64
      new_width = w if w > new_width
    end
    new_width = [new_width, VN_Config::SCREEN_WIDTH - 40].min

    self.width = new_width
    self.height = new_height
    self.x = (VN_Config::SCREEN_WIDTH - new_width) / 2
    self.y = (VN_Config::SCREEN_HEIGHT - new_height) / 2

#    if self.contents
#      self.contents.dispose
#    end
#    self.contents = Bitmap.new(new_width - 32, new_height - 32)

    refresh
    self.visible = true
    self.active = true
  end

  def refresh
    if self.contents
      self.contents.clear
      @choices.each_with_index do |choice, i|
        draw_choice(i, choice)
      end
    end
  end

  def draw_choice(index_vn, choice)
    rect = item_rect(index_vn)
    self.contents.fill_rect(rect, Color.new(20, 20, 40, 180))

    #print("draw_choice|index_vn==", index_vn, "|@index_vn==", @index_vn)
    if index_vn == @index_vn
      self.contents.fill_rect(rect, Color.new(100, 80, 60, 120))
    end

    self.contents.font.color = VN_Config::CHOICE_TEXT_COLOR
    self.contents.draw_text(rect.x + 8, rect.y, rect.width - 16, rect.height, choice)
  end

  def item_rect(index_vn)
    Rect.new(4, index_vn * 32 + 4, self.contents.width - 8, 28)
  end

  def update
    super
    return unless self.active

    if Input.trigger?(Input::UP) #and Input.repeat?(Input::UP)
#      print("VN_Window_Choices 1 pre:", @index_vn, "|", @choices.length, "|", @index_backup) 
      @index_vn = (@index_backup - 1) #% @choices.length
      if @index_vn < 0
        @index_vn = 0
      end
      refresh
      @index_backup = @index_vn
      $game_system.se_play($data_system.cursor_se)
#      print("VN_Window_Choices 1:", @index_vn, "|", @choices.length)
    elsif Input.trigger?(Input::DOWN) #and Input.repeat?(Input::DOWN)
 #+ @choices.length     
#      print("VN_Window_Choices 2 pre:", @index_vn, "|", @choices.length, "|", @index_backup) 
      @index_vn = (@index_backup + 1) #% @choices.length
      if @index_vn > @choices.length - 1
        @index_vn = @choices.length - 1
      end
      @index_backup = @index_vn
      refresh
      $game_system.se_play($data_system.cursor_se)
#      print("VN_Window_Choices 2:", @index_vn, "|", @choices.length)  
    elsif Input.trigger?(Input::C) #Keyboard Enter
      #print("VN_Window_Choices 3")
      if @index_vn >= 0 and @index_vn < @choices.length
        $game_system.se_play($data_system.decision_se)
        self.active = false
        self.visible = false
      end
    end
  end

  def result
    #print("VN_Window_Choices result")
    @index_vn
  end

  def choice_count
    @choices.length
  end
end
