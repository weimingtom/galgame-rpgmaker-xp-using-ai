#==============================================================================
# ■ Visual Novel Core Engine (视觉小说核心引擎)
#==============================================================================
# 提供对话显示、姓名框、选项分支等核心功能
#==============================================================================

#==============================================================================
# ■ Game_Temp (扩展)
#==============================================================================
class Game_Temp
  attr_accessor :vn_speaker_name   # 当前说话者姓名
  attr_accessor :vn_auto_mode      # 自动模式
  attr_accessor :vn_skip_mode      # 跳过模式
  attr_accessor :vn_text_done      # 文字显示完毕
  attr_accessor :vn_choices         # 当前选项列表

  alias vn_initialize initialize
  def initialize
    vn_initialize
    @vn_speaker_name = ""
    @vn_auto_mode = false
    @vn_skip_mode = false
    @vn_text_done = false
    @vn_choices = []
  end
end

#==============================================================================
# ■ Game_Screen (扩展)
#==============================================================================
class Game_Screen
  attr_accessor :vn_name_visible   # 姓名框是否可见

  alias vn_initialize initialize
  def initialize
    vn_initialize
    @vn_name_visible = false
  end
end

#==============================================================================
# ■ Game_System (扩展)
#==============================================================================
class Game_System
  attr_accessor :vn_text_speed       # 文字速度
  attr_accessor :vn_auto_delay       # 自动模式延迟
  attr_accessor :vn_cg_unlocked      # CG解锁记录
  attr_accessor :vn_music_unlocked   # 音乐解锁记录
  attr_accessor :vn_current_chapter  # 当前章节
  attr_accessor :vn_affection        # 好感度数组

  alias vn_initialize initialize
  def initialize
    vn_initialize
    @vn_text_speed = VN::TEXT_SPEED
    @vn_auto_delay = VN::AUTO_MODE_DELAY
    @vn_cg_unlocked = {}
    @vn_music_unlocked = {}
    @vn_current_chapter = 1
    @vn_affection = {}
  end
end

#==============================================================================
# ■ Interpreter (扩展 - 核心命令)
#==============================================================================
class Interpreter

  #--------------------------------------------------------------------------
  # ● 说话者设定 (name: 姓名, face: 头像文件名, position: 位置)
  #--------------------------------------------------------------------------
  def speaker(name, face = nil, position = 0)
    $game_temp.vn_speaker_name = name
    $game_screen.vn_name_visible = (name != "")
    # 注: face(头像)显示由 Viewport 扩展处理
    # position: 0=中间, 1=左边, 2=右边
    return true
  end

  #--------------------------------------------------------------------------
  # ● 对话显示 (自动加上说话者)
  #--------------------------------------------------------------------------
  def say(text)
    if $game_temp.vn_speaker_name != ""
      $game_temp.message_text = "" if $game_temp.message_text.nil?
      # 使用RMXP原生消息系统
      @message_waiting = true
      $game_temp.message_proc = Proc.new { @message_waiting = false }
      # 设置消息
      $game_temp.message_text = text
    else
      # 旁白/内心独白 (灰色文字)
      $game_temp.message_text = text
    end
    return true
  end

  #--------------------------------------------------------------------------
  # ● 选项分支
  #    用法: choice("选项1文本" => 1, "选项2文本" => 2)
  #    取消分支: cancel_branch => 标签编号
  #--------------------------------------------------------------------------
  def show_choices(choices_hash, cancel_branch = 0)
    choices = []
    index = 0
    choices_hash.each do |text, branch|
      choices.push([text, branch, index])
      index += 1
    end
    $game_temp.vn_choices = choices
    $game_temp.choice_cancel_type = cancel_branch

    # 设置分支处理
    setup_choices(choices.collect { |c| c[0] })

    return true
  end

  #--------------------------------------------------------------------------
  # ● 获取上一步选项结果 (在选项后使用)
  #--------------------------------------------------------------------------
  def get_choice_result
    @branch[@indent]
  end

  #--------------------------------------------------------------------------
  # ● 章节切换
  #--------------------------------------------------------------------------
  def chapter_start(number, name = "")
    $game_system.vn_current_chapter = number
    # 显示章节标题
    chapter_name = name.empty? ? "第#{number}章" : name
    show_chapter_title(chapter_name)
    return true
  end

  #--------------------------------------------------------------------------
  # ● 显示章节标题画面
  #--------------------------------------------------------------------------
  def show_chapter_title(name)
    # 使用画面特效显示章节标题
    $game_temp.message_text = "—— #{name} ——"
    return true
  end

  #--------------------------------------------------------------------------
  # ● 更改好感度
  #--------------------------------------------------------------------------
  def change_affection(character_id, amount)
    $game_system.vn_affection[character_id] ||= 0
    $game_system.vn_affection[character_id] += amount
    # 可在此处添加好感度变化提示
    name = VN::AFFECTION_NAMES[character_id] || "角色#{character_id}"
    return true
  end

  #--------------------------------------------------------------------------
  # ● 获取好感度
  #--------------------------------------------------------------------------
  def get_affection(character_id)
    $game_system.vn_affection[character_id] ||= 0
    return $game_system.vn_affection[character_id]
  end

  #--------------------------------------------------------------------------
  # ● CG解锁
  #--------------------------------------------------------------------------
  def unlock_cg(cg_id)
    $game_system.vn_cg_unlocked[cg_id] = true
    # 可在此处添加CG解锁提示
    return true
  end

  #--------------------------------------------------------------------------
  # ● 音乐解锁
  #--------------------------------------------------------------------------
  def unlock_music(music_name)
    $game_system.vn_music_unlocked[music_name] = true
    return true
  end

  #--------------------------------------------------------------------------
  # ● 画面淡入/淡出 (带颜色)
  #--------------------------------------------------------------------------
  def fade_out(duration = 20)
    $game_screen.start_tone_change(Tone.new(0, 0, 0, 0), 0)
    screen.start_fadeout(duration)
    wait(duration)
    return true
  end

  def fade_in(duration = 20)
    screen.start_fadein(duration)
    wait(duration)
    return true
  end

  #--------------------------------------------------------------------------
  # ● 背景切换 (带渐变)
  #--------------------------------------------------------------------------
  def change_bg(filename, duration = 20)
    # 切换 Panorama (远景图作为背景)
    $game_map.change_panorama(filename, 0)
    if $scene.is_a?(Scene_Map)
      $scene.spriteset = Spriteset_Map.new
    end
    wait(duration)
    return true
  end

  #--------------------------------------------------------------------------
  # ● 立绘显示
  #    用法: show_picture(picture_id, filename, x, y, opacity, scale)
  #--------------------------------------------------------------------------
  def show_picture(id, filename, x = 320, y = 240, opacity = 255, scale = 100)
    $game_screen.pictures[id].show(filename, 0, x, y, scale, scale, opacity, 0)
    return true
  end

  def hide_picture(id, duration = 10)
    $game_screen.pictures[id].erase
    wait(duration)
    return true
  end

  #--------------------------------------------------------------------------
  # ● 特效 - 画面震动
  #--------------------------------------------------------------------------
  def screen_shake(power = 4, speed = 10, duration = 20)
    $game_screen.start_shake(power, speed, duration)
    wait(duration)
    return true
  end

  #--------------------------------------------------------------------------
  # ● 特效 - 画面闪烁
  #--------------------------------------------------------------------------
  def screen_flash(color, duration = 20)
    $game_screen.start_flash(color, duration)
    wait(duration)
    return true
  end

  #--------------------------------------------------------------------------
  # ● 等待输入 (等待玩家按键/点击)
  #--------------------------------------------------------------------------
  def wait_for_input
    @wait_count = 0
    loop do
      Input.update
      break if Input.trigger?(Input::C) || Input.trigger?(Input::B)
      Graphics.update
      @wait_count += 1
      break if @wait_count > 9999  # 超时保护
    end
    return true
  end

  #--------------------------------------------------------------------------
  # ● 场景跳转
  #--------------------------------------------------------------------------
  def goto_title
    $scene = Scene_Title.new
    return true
  end

  def goto_map(map_id, x = 0, y = 0)
    $game_temp.player_new_map_id = map_id
    $game_temp.player_new_x = x
    $game_temp.player_new_y = y
    $scene = Scene_Map.new
    return true
  end

  #--------------------------------------------------------------------------
  # ● 游戏结束
  #--------------------------------------------------------------------------
  def game_end
    $scene = nil
    return true
  end
end

#==============================================================================
# ■ Window_Message (扩展 - 显示说话者姓名)
#==============================================================================
class Window_Message < Window_Selectable

  #--------------------------------------------------------------------------
  # ● 初始化(扩展)
  #--------------------------------------------------------------------------
  alias vn_initialize initialize
  def initialize
    vn_initialize
    @name_window = Window_NameBox.new
  end

  #--------------------------------------------------------------------------
  # ● 释放(扩展)
  #--------------------------------------------------------------------------
  alias vn_dispose dispose
  def dispose
    @name_window.dispose if @name_window
    vn_dispose
  end

  #--------------------------------------------------------------------------
  # ● 更新(扩展)
  #--------------------------------------------------------------------------
  alias vn_update update
  def update
    vn_update
    @name_window.update if @name_window
  end

  #--------------------------------------------------------------------------
  # ● 可见性设置(扩展)
  #--------------------------------------------------------------------------
  alias vn_visible= visible=
  def visible=(value)
    self.vn_visible = value
    @name_window.visible = value && $game_screen.vn_name_visible if @name_window
  end

  #--------------------------------------------------------------------------
  # ● 刷新(扩展)
  #--------------------------------------------------------------------------
  alias vn_refresh refresh
  def refresh
    vn_refresh
    if @name_window && $game_screen.vn_name_visible
      @name_window.set_name($game_temp.vn_speaker_name)
      @name_window.visible = self.visible
    end
  end

  #--------------------------------------------------------------------------
  # ● 位置调整(扩展) - 对话框上移给姓名框留空间
  #--------------------------------------------------------------------------
  alias vn_reset_window reset_window
  def reset_window
    vn_reset_window
    if $game_screen.vn_name_visible && @name_window
      # 对话框稍微上移
      self.y = 304 - 20
      self.height = 176
      @name_window.visible = self.visible
      @name_window.x = self.x + 8
      @name_window.y = self.y - 32
    end
  end
end

#==============================================================================
# ■ Window_NameBox (姓名框窗口)
#==============================================================================
class Window_NameBox < Window_Base
  #--------------------------------------------------------------------------
  # ● 初始化
  #--------------------------------------------------------------------------
  def initialize
    super(0, 264, 200, 40)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.name = VN::NAME_FONT_NAME
    self.contents.font.size = VN::NAME_FONT_SIZE
    self.opacity = VN::NAME_BOX_OPACITY
    self.back_opacity = VN::NAME_BOX_OPACITY
    @name = ""
  end

  #--------------------------------------------------------------------------
  # ● 设置姓名
  #--------------------------------------------------------------------------
  def set_name(name)
    return if @name == name
    @name = name
    refresh
  end

  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    self.contents.font.color = Color.new(255, 255, 200)
    self.contents.draw_text(0, 0, self.contents.width, 28, @name, 1)
  end
end

#==============================================================================
# ■ Scene_Map (扩展)
#==============================================================================
class Scene_Map

  #--------------------------------------------------------------------------
  # ● 自动/跳过模式切换
  #--------------------------------------------------------------------------
  alias vn_update update
  def update
    vn_update

    # 按下 A 键切换自动模式
    if Input.trigger?(Input::A)
      $game_temp.vn_auto_mode = !$game_temp.vn_auto_mode
      if $game_temp.vn_auto_mode
        print "自动模式: ON"
      else
        print "自动模式: OFF"
      end
    end

    # 按下 S 键切换跳过模式
    if Input.trigger?(Input::L)
      $game_temp.vn_skip_mode = !$game_temp.vn_skip_mode
      if $game_temp.vn_skip_mode
        print "跳过模式: ON"
      else
        print "跳过模式: OFF"
      end
    end
  end
end
