#==============================================================================
# ■ Visual Novel Title Screen (视觉小说标题画面)
#==============================================================================
# 替换默认标题画面，提供New Game / Continue / Load / CG / Music / Exit选项
#==============================================================================

#==============================================================================
# ■ Scene_Title (重定义)
#==============================================================================
class Scene_Title

  def main
    # 检查存档是否存在
    @continue_enabled = false
    for i in 1..VN::MAX_SAVE_SLOTS
      if FileTest.exist?("Save/Save#{i}.rvdata")
        @continue_enabled = true
        break
      end
    end

    
    if $BTEST
      battle_test
      return
    end
    $data_actors        = load_data("Data/Actors.rxdata")
    $data_classes       = load_data("Data/Classes.rxdata")
    $data_skills        = load_data("Data/Skills.rxdata")
    $data_items         = load_data("Data/Items.rxdata")
    $data_weapons       = load_data("Data/Weapons.rxdata")
    $data_armors        = load_data("Data/Armors.rxdata")
    $data_enemies       = load_data("Data/Enemies.rxdata")
    $data_troops        = load_data("Data/Troops.rxdata")
    $data_states        = load_data("Data/States.rxdata")
    $data_animations    = load_data("Data/Animations.rxdata")
    $data_tilesets      = load_data("Data/Tilesets.rxdata")
    $data_common_events = load_data("Data/CommonEvents.rxdata")
    $data_system        = load_data("Data/System.rxdata")
    $game_system        = Game_System.new    
    
    
    
    # 标题背景(尝试加载Title图片)
    @sprite = Sprite.new
    begin
      @sprite.bitmap = RPG::Cache.title($data_system.title_name)
    rescue
      # 默认黑色背景 + 标题文字
      @sprite.bitmap = Bitmap.new(640, 480)
      @sprite.bitmap.fill_rect(0, 0, 640, 480, Color.new(0, 0, 0))
      @sprite.bitmap.font.size = 36
      @sprite.bitmap.font.name = VN::NAME_FONT_NAME
      @sprite.bitmap.font.color = Color.new(255, 255, 255)
      @sprite.bitmap.draw_text(0, 100, 640, 80, VN::TITLE_TEXT, 1)
    end

    # 版本/版权
    @version = Sprite.new
    @version.bitmap = Bitmap.new(640, 30)
    @version.bitmap.font.size = 14
    @version.bitmap.font.color = Color.new(160, 160, 160)
    @version.bitmap.draw_text(0, 0, 630, 30, "v1.0", 2)
    @version.y = 480 - 30 - 10
    @version.z = 10

    # 命令窗口
    commands = @continue_enabled ?
      ["新游戏", "继续游戏", "读取进度", "CG画廊", "退出"] :
      ["新游戏", "读取进度", "CG画廊", "退出"]

    @command_window = Window_Command.new(180, commands)
    @command_window.x = 320 - 90
    @command_window.y = 260
    @command_window.z = 200
    @command_window.back_opacity = 160

    # 播放标题BGM
    if $data_system.title_bgm.name != ""
      Audio.bgm_play("Audio/BGM/#{$data_system.title_bgm.name}",
                      $data_system.title_bgm.volume,
                      $data_system.title_bgm.pitch)
    end

    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      break if $scene != self
    end
    Graphics.freeze

    @sprite.dispose
    @version.dispose
    @command_window.dispose
  end

  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    @command_window.update

    if Input.trigger?(Input::C)
      cmd_offset = @continue_enabled ? 0 : -1

      case @command_window.index
      when 0  # 新游戏
        $game_system.se_play($data_system.decision_se)
        command_new_game
      when 1  # 继续游戏 或 读取进度
        if @continue_enabled
          $game_system.se_play($data_system.decision_se)
          command_continue
        else
          $game_system.se_play($data_system.decision_se)
          command_load
        end
      when 2  # 读取进度 或 CG画廊
        if @continue_enabled
          $game_system.se_play($data_system.decision_se)
          command_load
        else
          $game_system.se_play($data_system.decision_se)
          command_cg_gallery
        end
      when 3  # CG画廊 或 退出
        if @continue_enabled
          $game_system.se_play($data_system.decision_se)
          command_cg_gallery
        else
          $game_system.se_play($data_system.decision_se)
          command_shutdown
        end
      when 4
        $game_system.se_play($data_system.decision_se)
        command_shutdown
      end
    end
  end

  #--------------------------------------------------------------------------
  # ● 新游戏
  #--------------------------------------------------------------------------
  def command_new_game
    Audio.bgm_stop
    $game_temp = Game_Temp.new
    $game_system = Game_System.new
    $game_switches = Game_Switches.new
    $game_variables = Game_Variables.new
    $game_self_switches = Game_SelfSwitches.new
    $game_screen = Game_Screen.new
    $game_actors = Game_Actors.new
    $game_party = Game_Party.new
    $game_party.setup_starting_members
    $game_map = Game_Map.new
    $game_player = Game_Player.new

    # 设置初始位置
    $game_map.setup($data_system.start_map_id)
    $game_player.moveto($data_system.start_x, $data_system.start_y)
    $game_party.refresh

    # 确保Save目录存在
    #Dir.mkdir("Save") unless Dir.exist?("Save")

    $scene = Scene_Map.new
  end

  #--------------------------------------------------------------------------
  # ● 继续游戏
  #--------------------------------------------------------------------------
  def command_continue
    # 找到最新的存档
    latest_save = 1
    latest_time = Time.at(0)

    for i in 1..VN::MAX_SAVE_SLOTS
      filename = "Save/Save#{i}.rvdata"
      if FileTest.exist?(filename)
        mtime = File.mtime(filename)
        if mtime > latest_time
          latest_time = mtime
          latest_save = i
        end
      end
    end

    # 加载最新存档
    file = File.open("Save/Save#{latest_save}.rvdata", "rb")
    $game_system = Marshal.load(file)
    $game_switches = Marshal.load(file)
    $game_variables = Marshal.load(file)
    $game_self_switches = Marshal.load(file)
    $game_screen = Marshal.load(file)
    $game_actors = Marshal.load(file)
    $game_party = Marshal.load(file)
    $game_map = Marshal.load(file)
    $game_player = Marshal.load(file)

    begin
      $game_system.vn_cg_unlocked = Marshal.load(file)
      $game_system.vn_music_unlocked = Marshal.load(file)
      $game_system.vn_affection = Marshal.load(file)
      $game_system.vn_current_chapter = Marshal.load(file)
    rescue
    end

    file.close

    $game_map.setup($game_map.map_id)
    $game_player.moveto($game_player.x, $game_player.y)
    $game_party.refresh

    Audio.bgm_stop
    $scene = Scene_Map.new
  end

  #--------------------------------------------------------------------------
  # ● 读取进度
  #--------------------------------------------------------------------------
  def command_load
    Audio.bgm_stop
    $scene = Scene_Load.new
  end

  #--------------------------------------------------------------------------
  # ● CG画廊
  #--------------------------------------------------------------------------
  def command_cg_gallery
    Audio.bgm_stop
    $scene = Scene_CGGallery.new
  end

  #--------------------------------------------------------------------------
  # ● 退出
  #--------------------------------------------------------------------------
  def command_shutdown
    $scene = nil
  end
end
