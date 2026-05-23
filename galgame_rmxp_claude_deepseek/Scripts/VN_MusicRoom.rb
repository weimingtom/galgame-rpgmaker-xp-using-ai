#==============================================================================
# ■ Visual Novel Music Room (音乐鉴赏室)
#==============================================================================
# 提供BGM试听功能，随游戏进度解锁更多曲目
#==============================================================================

#==============================================================================
# ■ Game_System (扩展 - 音乐解锁记录)
#==============================================================================
class Game_System
  attr_accessor :vn_music_unlocked
end

#==============================================================================
# ■ Scene_MusicRoom (音乐鉴赏室)
#==============================================================================
class Scene_MusicRoom

  def main
    # 构建音乐列表
    @music_list = build_music_list
    @index = 0
    @playing = false

    # 背景
    @bg_sprite = Sprite.new
    @bg_sprite.bitmap = Bitmap.new(640, 480)
    @bg_sprite.bitmap.fill_rect(0, 0, 640, 480, Color.new(20, 0, 40))
    @bg_sprite.z = 0

    # 装饰行
    for i in 0..10
      y = i * 48
      @bg_sprite.bitmap.fill_rect(0, y, 640, 1, Color.new(40, 20, 60, 100))
    end

    # 标题
    @title = Sprite.new
    @title.bitmap = Bitmap.new(640, 50)
    @title.bitmap.font.size = 24
    @title.bitmap.font.color = Color.new(255, 255, 255)
    @title.bitmap.draw_text(0, 0, 640, 50, "—— 音乐鉴赏 ——", 1)
    @title.y = 20
    @title.z = 10

    # 列表窗口
    @music_window = Window_MusicList.new(40, 80, 560, 340)
    @music_window.index = @index
    @music_window.active = true

    # 操作提示
    @help = Sprite.new
    @help.bitmap = Bitmap.new(640, 30)
    @help.bitmap.font.size = 16
    @help.bitmap.font.color = Color.new(180, 180, 180)
    @help.bitmap.draw_text(0, 0, 640, 30, "↑↓:选择  C:播放/停止  A:自动播放  ESC:返回", 1)
    @help.y = 480 - 30 - 10
    @help.z = 10

    # 状态显示
    @status = Sprite.new
    @status.bitmap = Bitmap.new(640, 30)
    @status.bitmap.font.size = 16
    @status.bitmap.font.color = Color.new(255, 200, 100)
    @status.y = 400
    @status.z = 10
    update_status

    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      break if $scene != self
    end
    Graphics.freeze

    # 停止音乐
    Audio.bgm_stop

    @bg_sprite.dispose
    @title.dispose
    @help.dispose
    @status.dispose
    @music_window.dispose if @music_window
  end

  #--------------------------------------------------------------------------
  # ● 构建音乐列表
  #--------------------------------------------------------------------------
  def build_music_list
    list = []
    # 从 Game_System 中读取已解锁的音乐
    $game_system.vn_music_unlocked.each do |name, unlocked|
      list.push({ :name => name, :unlocked => true }) if unlocked
    end
    # 添加一些默认曲目
    if list.empty?
      list.push({ :name => "Sample_BGM", :unlocked => true, :display => "示例曲目" })
    end
    list
  end

  #--------------------------------------------------------------------------
  # ● 更新状态显示
  #--------------------------------------------------------------------------
  def update_status
    return unless @status
    @status.bitmap.clear
    if @playing && @music_list[@index]
      info = @music_list[@index]
      display = info[:display] || info[:name]
      @status.bitmap.draw_text(0, 0, 640, 30, "▶ 正在播放: #{display}", 1)
    else
      @status.bitmap.draw_text(0, 0, 640, 30, "■ 已停止", 1)
    end
  end

  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    @music_window.update

    # 返回
    if Input.trigger?(Input::B)
      Audio.bgm_stop
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Map.new
      return
    end

    # 上下移动
    if Input.repeat?(Input::DOWN)
      if @index < @music_list.size - 1
        $game_system.se_play($data_system.cursor_se)
        @index += 1
        @music_window.index = @index
        play_current if @playing
      end
    end
    if Input.repeat?(Input::UP)
      if @index > 0
        $game_system.se_play($data_system.cursor_se)
        @index -= 1
        @music_window.index = @index
        play_current if @playing
      end
    end

    # 确认键: 播放/停止
    if Input.trigger?(Input::C)
      if @playing
        Audio.bgm_stop
        @playing = false
      else
        play_current
        @playing = true
      end
      update_status
    end

    # A键: 自动播放(顺序播放列表)
    if Input.trigger?(Input::A)
      @playing = true
      play_current
      update_status
    end
  end

  #--------------------------------------------------------------------------
  # ● 播放当前选中曲目
  #--------------------------------------------------------------------------
  def play_current
    return unless @music_list[@index]
    info = @music_list[@index]
    begin
      Audio.bgm_play("Audio/BGM/#{info[:name]}", 100, 100)
    rescue
      # 文件不存在, 静默处理
    end
  end
end

#==============================================================================
# ■ Window_MusicList (音乐列表窗口)
#==============================================================================
class Window_MusicList < Window_Selectable

  def initialize(x, y, width, height)
    super(x, y, width, height)
    @item_max = 20
    self.index = 0
    self.contents = Bitmap.new(width - 32, height - 32)
    self.opacity = 160
    self.back_opacity = 160
    refresh
  end

  #--------------------------------------------------------------------------
  # ● 设置音乐数据
  #--------------------------------------------------------------------------
  def set_music_list(list)
    @music_list = list
    @item_max = list.size
    refresh
  end

  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    return unless self.contents
    self.contents.clear

    list = $scene.is_a?(Scene_MusicRoom) ? $scene.instance_variable_get(:@music_list) : []

    list.each_with_index do |info, i|
      next if i >= @item_max
      y = i * 32

      if info[:unlocked]
        # 已解锁
        display = info[:display] || info[:name]
        self.contents.font.color = Color.new(255, 255, 255)
        self.contents.font.size = 20
        self.contents.draw_text(30, y, width - 60, 32, "#{i + 1}. #{display}")
      else
        # 未解锁
        self.contents.font.color = Color.new(100, 100, 100)
        self.contents.font.size = 20
        self.contents.draw_text(30, y, width - 60, 32, "#{i + 1}. ??? (未解锁)")
      end
    end
  end

  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    super
    refresh if @last_index != self.index
    @last_index = self.index
  end
end
