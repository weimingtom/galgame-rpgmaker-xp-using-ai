#==============================================================================
# ■ Visual Novel Backlog System (视觉小说文本回顾)
#==============================================================================
# 提供对话历史回顾功能，按右键或特定按键查看之前的对话
#==============================================================================

#==============================================================================
# ■ Game_Temp (扩展 - 对话历史记录)
#==============================================================================
class Game_Temp
  attr_accessor :vn_backlog

  alias vn_backlog_initialize initialize
  def initialize
    vn_backlog_initialize
    @vn_backlog = []
  end
end

#==============================================================================
# ■ Interpreter (扩展 - 记录对话)
#==============================================================================
class Interpreter

  #--------------------------------------------------------------------------
  # ● 记录对话到回顾
  #--------------------------------------------------------------------------
  def command_101
    # 在显示对话前记录
    if $game_temp.vn_speaker_name != ""
      speaker_name = $game_temp.vn_speaker_name
    else
      speaker_name = "旁白"
    end
    # 记录下一行的对话文本
    vn_backlog_command_101
  end
  alias vn_backlog_command_101 command_101

  #--------------------------------------------------------------------------
  # ● 记录消息到回顾
  #--------------------------------------------------------------------------
  def command_401
    text = @list[@index].parameters[0]
    speaker = $game_temp.vn_speaker_name != "" ? $game_temp.vn_speaker_name : ""
    $game_temp.vn_backlog.push({ :speaker => speaker, :text => text })
    # 限制回顾数量
    if $game_temp.vn_backlog.size > 200
      $game_temp.vn_backlog.shift
    end
    vn_backlog_command_401
  end
  alias vn_backlog_command_401 command_401
end

#==============================================================================
# ■ Scene_Backlog (文本回顾画面)
#==============================================================================
class Scene_Backlog

  def main
    @backlog = $game_temp.vn_backlog.dup

    # 背景
    @sprite = Sprite.new
    @sprite.bitmap = Bitmap.new(640, 480)
    @sprite.bitmap.fill_rect(0, 0, 640, 480, Color.new(0, 0, 0, 200))
    @sprite.z = 0

    # 标题
    @title_sprite = Sprite.new
    @title_sprite.bitmap = Bitmap.new(640, 40)
    @title_sprite.bitmap.font.size = 20
    @title_sprite.bitmap.font.color = Color.new(255, 255, 255)
    @title_sprite.bitmap.draw_text(0, 0, 640, 40, "—— 对话回顾 ——", 1)
    @title_sprite.y = 0
    @title_sprite.z = 10

    # 操作提示
    @help_sprite = Sprite.new
    @help_sprite.bitmap = Bitmap.new(640, 30)
    @help_sprite.bitmap.font.size = 16
    @help_sprite.bitmap.font.color = Color.new(180, 180, 180)
    @help_sprite.bitmap.draw_text(0, 0, 640, 30, "↑↓:滚动  ESC:返回", 1)
    @help_sprite.y = 480 - 30 - 10
    @help_sprite.z = 10

    # 内容窗口(使用Viewport实现滚动)
    @scroll_index = [@backlog.size - 1, 0].max  # 从最新对话开始
    @viewport = Viewport.new(20, 50, 600, 400)
    @viewport.z = 5

    @contents = Sprite.new
    @contents.viewport = @viewport
    @contents.bitmap = Bitmap.new(600, [@backlog.size * 60, 400].max)
    @contents.bitmap.font.size = 18
    @contents.y = 0

    draw_backlog

    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      break if $scene != self
    end
    Graphics.freeze

    @sprite.dispose
    @title_sprite.dispose
    @help_sprite.dispose
    @contents.dispose
    @viewport.dispose
  end

  #--------------------------------------------------------------------------
  # ● 绘制回顾内容
  #--------------------------------------------------------------------------
  def draw_backlog
    @contents.bitmap.clear
    y = 0

    @backlog.each_with_index do |entry, index|
      next if entry.nil?

      if entry[:speaker] != "" && !entry[:speaker].nil?
        # 有说话者
        @contents.bitmap.font.color = Color.new(255, 200, 100)
        @contents.bitmap.font.size = 16
        @contents.bitmap.draw_text(0, y, 600, 20, "【#{entry[:speaker]}】")
        y += 22

        @contents.bitmap.font.color = Color.new(255, 255, 255)
        @contents.bitmap.font.size = 18
        @contents.bitmap.draw_text(10, y, 580, 30, entry[:text])
        y += 35
      else
        # 旁白
        @contents.bitmap.font.color = Color.new(200, 200, 200)
        @contents.bitmap.font.size = 18
        @contents.bitmap.draw_text(0, y, 600, 30, entry[:text])
        y += 35
      end
    end

    # 更新viewport位置显示最新对话
    total_height = @backlog.size * 60
    if total_height > 400
      @viewport.oy = [total_height - 400, 0].max
    end
  end

  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    # 滚动
    if Input.repeat?(Input::UP)
      @viewport.oy = [@viewport.oy - 20, 0].max
    end
    if Input.repeat?(Input::DOWN)
      max_oy = [@contents.bitmap.height - 400, 0].max
      @viewport.oy = [@viewport.oy + 20, max_oy].min
    end

    # 返回
    if Input.trigger?(Input::B) || Input.trigger?(Input::R)
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Map.new
    end
  end
end

#==============================================================================
# ■ Scene_Map (扩展 - R键打开回顾)
#==============================================================================
class Scene_Map
  alias vn_backlog_update update
  def update
    vn_backlog_update

    # R 键打开对话回顾
    if Input.trigger?(Input::R) && !$game_temp.message_window_showing
      $game_temp.vn_backlog_scene = true
      $scene = Scene_Backlog.new
    end
  end
end
