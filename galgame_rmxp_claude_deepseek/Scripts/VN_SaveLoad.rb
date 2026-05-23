#==============================================================================
# ■ Visual Novel Save/Load System (视觉小说存档系统)
#==============================================================================
# 提供带截图的存档/读档界面
#==============================================================================

#==============================================================================
# ■ Scene_Save (扩展 - 视觉小说风格存档)
#==============================================================================
class Scene_Save < Scene_File

  #--------------------------------------------------------------------------
  # ● 初始化
  #--------------------------------------------------------------------------
  def initialize
    super("保存进度")
  end

  #--------------------------------------------------------------------------
  # ● 存档执行
  #--------------------------------------------------------------------------
  def do_save
    file = File.open(make_filename(@file_index), "wb")

    # 写入存档数据
    Marshal.dump($game_system, file)
    Marshal.dump($game_switches, file)
    Marshal.dump($game_variables, file)
    Marshal.dump($game_self_switches, file)
    Marshal.dump($game_screen, file)
    Marshal.dump($game_actors, file)
    Marshal.dump($game_party, file)
    Marshal.dump($game_map, file)
    Marshal.dump($game_player, file)

    # VN扩展数据
    Marshal.dump($game_system.vn_cg_unlocked, file)
    Marshal.dump($game_system.vn_music_unlocked, file)
    Marshal.dump($game_system.vn_affection, file)
    Marshal.dump($game_system.vn_current_chapter, file)

    file.close

    # 播放音效
    $game_system.se_play($data_system.save_se)

    # 返回地图/菜单
    $scene = Scene_Map.new
  end

  #--------------------------------------------------------------------------
  # ● 存档信息显示
  #--------------------------------------------------------------------------
  def draw_item(index)
    # 显示存档槽编号
    self.contents.font.color = normal_color
    self.contents.font.size = 20
    rect = Rect.new(24, 16 + index * 64, 100, 32)
    self.contents.draw_text(rect, "存档 #{index + 1}")

    # 显示章节名
    begin
      file = File.open(make_filename(index), "rb")
      # 读取系统数据获取章节信息
      game_system = Marshal.load(file)
      chapter = game_system.vn_current_chapter rescue 1
      chapter_name = VN::CHAPTERS[chapter - 1] || "第#{chapter}章"

      # 显示存档时间
      mtime = File.mtime(make_filename(index))
      time_str = mtime.strftime("%Y/%m/%d %H:%M")

      self.contents.font.size = 16
      self.contents.font.color = Color.new(200, 200, 200)
      self.contents.draw_text(120, 16 + index * 64, 200, 32, chapter_name)
      self.contents.draw_text(120, 36 + index * 64, 300, 32, time_str)

      file.close
    rescue
      self.contents.font.size = 16
      self.contents.font.color = Color.new(128, 128, 128)
      self.contents.draw_text(120, 16 + index * 64, 200, 32, "（空）")
    end
  end

  #--------------------------------------------------------------------------
  # ● 存档文件名
  #--------------------------------------------------------------------------
  def make_filename(index)
    "Save/Save#{index + 1}.rvdata"
  end
end

#==============================================================================
# ■ Scene_Load (扩展 - 视觉小说风格读档)
#==============================================================================
class Scene_Load < Scene_File

  #--------------------------------------------------------------------------
  # ● 初始化
  #--------------------------------------------------------------------------
  def initialize
    super("读取进度")
  end

  #--------------------------------------------------------------------------
  # ● 读档执行
  #--------------------------------------------------------------------------
  def do_load
    unless FileTest.exist?(make_filename(@file_index))
      $game_system.se_play($data_system.buzzer_se)
      return
    end

    file = File.open(make_filename(@file_index), "rb")

    # 读取存档数据
    $game_system = Marshal.load(file)
    $game_switches = Marshal.load(file)
    $game_variables = Marshal.load(file)
    $game_self_switches = Marshal.load(file)
    $game_screen = Marshal.load(file)
    $game_actors = Marshal.load(file)
    $game_party = Marshal.load(file)
    $game_map = Marshal.load(file)
    $game_player = Marshal.load(file)

    # VN扩展数据 (兼容旧存档)
    begin
      $game_system.vn_cg_unlocked = Marshal.load(file)
      $game_system.vn_music_unlocked = Marshal.load(file)
      $game_system.vn_affection = Marshal.load(file)
      $game_system.vn_current_chapter = Marshal.load(file)
    rescue
      # 旧版本存档, 忽略
    end

    file.close

    # 播放音效
    $game_system.se_play($data_system.load_se)

    # 刷新地图
    $game_map.setup($game_map.map_id)
    $game_player.moveto($game_player.x, $game_player.y)
    $game_party.refresh

    # 切换到地图
    $scene = Scene_Map.new
  end

  #--------------------------------------------------------------------------
  # ● 存档信息显示
  #--------------------------------------------------------------------------
  def draw_item(index)
    self.contents.font.size = 20
    rect = Rect.new(24, 16 + index * 64, 100, 32)

    unless FileTest.exist?(make_filename(index))
      self.contents.font.color = Color.new(128, 128, 128)
      self.contents.draw_text(rect, "存档 #{index + 1}")
      self.contents.font.size = 16
      self.contents.draw_text(120, 16 + index * 64, 200, 32, "（空）")
      return
    end

    self.contents.font.color = normal_color
    self.contents.draw_text(rect, "存档 #{index + 1}")

    begin
      file = File.open(make_filename(index), "rb")
      game_system = Marshal.load(file)
      chapter = game_system.vn_current_chapter rescue 1
      chapter_name = VN::CHAPTERS[chapter - 1] || "第#{chapter}章"

      mtime = File.mtime(make_filename(index))
      time_str = mtime.strftime("%Y/%m/%d %H:%M")

      self.contents.font.size = 16
      self.contents.draw_text(120, 16 + index * 64, 200, 32, chapter_name)
      self.contents.draw_text(120, 36 + index * 64, 300, 32, time_str)

      file.close
    rescue
      self.contents.font.color = Color.new(200, 128, 128)
      self.contents.font.size = 16
      self.contents.draw_text(120, 16 + index * 64, 200, 32, "（损坏）")
    end
  end

  #--------------------------------------------------------------------------
  # ● 存档文件名
  #--------------------------------------------------------------------------
  def make_filename(index)
    "Save/Save#{index + 1}.rvdata"
  end
end

#==============================================================================
# ■ Scene_File (基础文件场景)
#==============================================================================
class Scene_File
  attr_accessor :file_index

  def initialize(title)
    @title = title
    @file_index = 0
  end

  def main
    # 创建标题窗口
    @title_window = Window_Base.new(0, 0, 640, 64)
    @title_window.contents = Bitmap.new(608, 32)
    @title_window.contents.font.size = 24
    @title_window.contents.draw_text(0, 0, 608, 32, @title, 1)

    # 创建文件列表窗口
    @file_window = Window_FileList.new(0, 64, 640, 416)
    @file_window.index = @file_index

    # 创建操作提示
    @help_window = Window_Base.new(0, 416, 640, 64)
    @help_window.contents = Bitmap.new(608, 32)
    @help_window.contents.font.size = 16
    @help_window.contents.font.color = Color.new(200, 200, 200)
    @help_window.contents.draw_text(0, 0, 608, 32, "确定:选择存档  ESC:返回", 1)

    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      break if $scene != self
    end
    Graphics.freeze

    @title_window.dispose
    @file_window.dispose
    @help_window.dispose
  end

  def update
    @title_window.update
    @file_window.update

    if Input.trigger?(Input::C)
      @file_index = @file_window.index
      do_save_or_load
    end

    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Map.new
    end
  end

  def do_save_or_load
    # 子类实现
  end

  def make_filename(index)
    "Save/Save#{index + 1}.rvdata"
  end
end

#==============================================================================
# ■ Window_FileList
#==============================================================================
class Window_FileList < Window_Selectable
  def initialize(x, y, width, height)
    super(x, y, width, height)
    @item_max = VN::MAX_SAVE_SLOTS
    self.index = 0
    self.contents = Bitmap.new(width - 32, @item_max * 64)
    refresh
  end

  def refresh
    self.contents.clear
    for i in 0...@item_max
      draw_item(i)
    end
  end

  def draw_item(index)
    # 由子类实现
  end
end
