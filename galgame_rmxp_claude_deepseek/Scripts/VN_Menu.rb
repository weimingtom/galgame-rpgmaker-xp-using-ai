#==============================================================================
# ■ Visual Novel Menu System (视觉小说菜单系统)
#==============================================================================
# 替换默认RMXP菜单, 提供视觉小说专用的简洁菜单
#==============================================================================

#==============================================================================
# ■ Scene_Menu (重定义 - 视觉小说菜单)
#==============================================================================
class Scene_Menu

  def main
    # 背景(当前画面截图)
    @background = Spriteset_Map.new

    # 菜单选项
    @commands = [
      "继续游戏",
      "存档",
      "读档",
      "CG画廊",
      "音乐鉴赏",
      "设置",
      "返回标题",
      "退出游戏"
    ]
    @command_index = 0

    # 装饰性背景遮罩
    @overlay = Sprite.new
    @overlay.bitmap = Bitmap.new(640, 480)
    @overlay.bitmap.fill_rect(0, 0, 640, 480, Color.new(0, 0, 0, 160))
    @overlay.z = 100

    # 标题
    @title = Sprite.new
    @title.bitmap = Bitmap.new(640, 60)
    @title.bitmap.font.size = 28
    @title.bitmap.font.name = VN::NAME_FONT_NAME
    @title.bitmap.font.color = Color.new(255, 255, 255)
    @title.bitmap.draw_text(0, 0, 640, 60, VN::TITLE_TEXT, 1)
    @title.y = 40
    @title.z = 200

    # 章节显示
    chapter = $game_system.vn_current_chapter rescue 1
    chapter_name = VN::CHAPTERS[chapter - 1] || "第#{chapter}章"
    @chapter = Sprite.new
    @chapter.bitmap = Bitmap.new(640, 30)
    @chapter.bitmap.font.size = 18
    @chapter.bitmap.font.color = Color.new(200, 200, 200)
    @chapter.bitmap.draw_text(0, 0, 640, 30, chapter_name, 1)
    @chapter.y = 100
    @chapter.z = 200

    # 命令窗口
    @command_window = Window_Command.new(200, @commands)
    @command_window.x = 220
    @command_window.y = 150
    @command_window.z = 200
    @command_window.back_opacity = 160
    @command_window.index = @command_index

    # 好感度显示(简易)
    @affection_sprite = Sprite.new
    @affection_sprite.bitmap = Bitmap.new(200, 200)
    @affection_sprite.bitmap.font.size = 16
    @affection_sprite.bitmap.font.color = Color.new(255, 200, 200)
    @affection_sprite.x = 20
    @affection_sprite.y = 150
    @affection_sprite.z = 200
    draw_affection

    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      break if $scene != self
    end
    Graphics.freeze

    @overlay.dispose
    @title.dispose
    @chapter.dispose
    @command_window.dispose
    @affection_sprite.dispose
    @background.dispose
  end

  #--------------------------------------------------------------------------
  # ● 绘制好感度
  #--------------------------------------------------------------------------
  def draw_affection
    @affection_sprite.bitmap.clear

    y = 0
    for i in 1...VN::AFFECTION_NAMES.size
      name = VN::AFFECTION_NAMES[i]
      next if name.empty?
      value = $game_system.vn_affection[i] || 0

      @affection_sprite.bitmap.draw_text(0, y, 200, 20, name)

      # 简易进度条
      bar_width = 180
      @affection_sprite.bitmap.fill_rect(0, y + 18, bar_width, 8, Color.new(60, 60, 60))
      fill = (value / 100.0 * bar_width).to_i
      fill = [fill, bar_width].min
      @affection_sprite.bitmap.fill_rect(0, y + 18, fill, 8, Color.new(255, 150, 150))

      @affection_sprite.bitmap.font.size = 14
      @affection_sprite.bitmap.draw_text(0, y + 24, bar_width, 16, "#{value}", 2)

      y += 44
    end
  end

  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    @command_window.update
    @background.update

    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Map.new
      return
    end

    if Input.trigger?(Input::C)
      case @command_window.index
      when 0  # 继续游戏
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Map.new
      when 1  # 存档
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Save.new
      when 2  # 读档
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Load.new
      when 3  # CG画廊
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_CGGallery.new
      when 4  # 音乐鉴赏
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_MusicRoom.new
      when 5  # 设置
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_VNSettings.new
      when 6  # 返回标题
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Title.new
      when 7  # 退出
        $game_system.se_play($data_system.decision_se)
        $scene = nil
      end
    end
  end
end

#==============================================================================
# ■ Scene_VNSettings (设置画面)
#==============================================================================
class Scene_VNSettings

  def main
    @bg_sprite = Sprite.new
    @bg_sprite.bitmap = Bitmap.new(640, 480)
    @bg_sprite.bitmap.fill_rect(0, 0, 640, 480, Color.new(0, 0, 0, 200))

    @commands = [
      "文字速度: #{speed_name($game_system.vn_text_speed)}",
      "自动模式延迟: #{delay_name($game_system.vn_auto_delay)}",
      "音量设置",
      "返回"
    ]
    @command_index = 0

    @title = Sprite.new
    @title.bitmap = Bitmap.new(640, 50)
    @title.bitmap.font.size = 24
    @title.bitmap.font.color = Color.new(255, 255, 255)
    @title.bitmap.draw_text(0, 0, 640, 50, "—— 设置 ——", 1)
    @title.y = 40
    @title.z = 10

    @command_window = Window_Command.new(240, @commands)
    @command_window.x = 200
    @command_window.y = 120
    @command_window.z = 10
    @command_window.back_opacity = 160
    @command_window.index = 0

    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      break if $scene != self
    end
    Graphics.freeze

    @bg_sprite.dispose
    @title.dispose
    @command_window.dispose
  end

  def speed_name(speed)
    ["瞬间", "快速", "正常", "缓慢"][speed] || "正常"
  end

  def delay_name(delay)
    case delay
    when 40 then "快速"
    when 80 then "正常"
    when 120 then "缓慢"
    else "#{delay}帧"
    end
  end

  def update
    @command_window.update

    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Menu.new
      return
    end

    if Input.trigger?(Input::C)
      case @command_window.index
      when 0  # 文字速度
        $game_system.vn_text_speed = ($game_system.vn_text_speed + 1) % 4
        @commands[0] = "文字速度: #{speed_name($game_system.vn_text_speed)}"
        @command_window.refresh(@commands)
        $game_system.se_play($data_system.cursor_se)
      when 1  # 自动模式延迟
        case $game_system.vn_auto_delay
        when 40
          $game_system.vn_auto_delay = 80
        when 80
          $game_system.vn_auto_delay = 120
        when 120
          $game_system.vn_auto_delay = 40
        else
          $game_system.vn_auto_delay = 80
        end
        @commands[1] = "自动模式延迟: #{delay_name($game_system.vn_auto_delay)}"
        @command_window.refresh(@commands)
        $game_system.se_play($data_system.cursor_se)
      when 2  # 音量 (简化)
        $game_system.se_play($data_system.cursor_se)
        # 在实际项目中可扩展
      when 3  # 返回
        $game_system.se_play($data_system.cancel_se)
        $scene = Scene_Menu.new
      end
    end
  end
end

#==============================================================================
# ■ Scene_Map (扩展 - 按ESC打开菜单)
#==============================================================================
class Scene_Map
  alias vn_menu_update update
  def update
    vn_menu_update

    if Input.trigger?(Input::B) && !$game_temp.message_window_showing
      $game_temp.vn_backlog_scene = false
      $scene = Scene_Menu.new
    end
  end
end

#==============================================================================
# ■ Window_Command (扩展 - 支持刷新)
#==============================================================================
class Window_Command
  def refresh(commands = nil)
    @commands = commands if commands
    self.contents.clear if self.contents
    self.contents = Bitmap.new(width - 32, @commands.size * 32)
    @item_max = @commands.size
    for i in 0...@commands.size
      draw_item(i, normal_color)
    end
  end
end
