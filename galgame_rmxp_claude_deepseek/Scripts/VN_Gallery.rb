#==============================================================================
# ■ Visual Novel CG Gallery (CG画廊)
#==============================================================================
# 提供CG浏览功能，可在标题画面或游戏中打开
#==============================================================================

#==============================================================================
# ■ Game_System (扩展 - CG存储)
#==============================================================================
class Game_System
  attr_accessor :vn_cg_unlocked
  attr_accessor :vn_cg_viewed   # 是否已经查看过(用于"NEW"标记)

  alias vn_cg_initialize initialize
  def initialize
    vn_cg_initialize
    @vn_cg_unlocked = {}
    @vn_cg_viewed = {}
  end
end

#==============================================================================
# ■ Scene_CGGallery (CG画廊画面)
#==============================================================================
class Scene_CGGallery

  def main
    # 加载图库数据
    @cg_data = []
    for i in 1..VN::MAX_CG_COUNT
      next unless $game_system.vn_cg_unlocked[i]
      @cg_data.push({
        :id => i,
        :filename => "CG_#{sprintf('%02d', i)}",
        :viewed => $game_system.vn_cg_viewed[i] || false
      })
    end

    @page = 0
    @max_page = [(@cg_data.size - 1) / 6, 0].max  # 每页6张CG(2行x3列)

    # 背景
    @bg_sprite = Sprite.new
    @bg_sprite.bitmap = Bitmap.new(640, 480)
    @bg_sprite.bitmap.fill_rect(0, 0, 640, 480, Color.new(0, 0, 0))
    @bg_sprite.z = 0

    # 标题
    @title = Sprite.new
    @title.bitmap = Bitmap.new(640, 40)
    @title.bitmap.font.size = 22
    @title.bitmap.font.color = Color.new(255, 255, 255)
    @title.bitmap.draw_text(0, 0, 640, 40, "—— CG画廊 ——", 1)
    @title.y = 10
    @title.z = 10

    # 信息
    @info = Sprite.new
    @info.bitmap = Bitmap.new(640, 30)
    @info.bitmap.font.size = 16
    @info.bitmap.font.color = Color.new(200, 200, 200)
    @info.bitmap.draw_text(0, 0, 640, 30, "← →:翻页  ESC:返回", 1)
    @info.y = 480 - 30 - 10
    @info.z = 10

    # CG窗口
    @cg_sprites = []
    draw_cg_selection

    # 大图预览(初始无)
    @fullscreen_sprite = nil
    @fullscreen_mode = false
    @selected_cg_index = -1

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
    @info.dispose
    @cg_sprites.each { |s| s.dispose if s }
    @fullscreen_sprite.dispose if @fullscreen_sprite
  end

  #--------------------------------------------------------------------------
  # ● 绘制CG选择画面
  #--------------------------------------------------------------------------
  def draw_cg_selection
    # 清除旧sprite
    @cg_sprites.each { |s| s.dispose if s }
    @cg_sprites.clear

    start_index = @page * 6
    end_index = [start_index + 5, @cg_data.size - 1].min

    return if start_index > end_index

    (start_index..end_index).each_with_index do |cg_index, slot|
      cg = @cg_data[cg_index]
      col = slot % 3
      row = slot / 3

      x = 60 + col * 190
      y = 70 + row * 180

      sprite = Sprite.new
      sprite.z = 5

      # 缩略图(尝试加载图片，失败则显示占位)
      begin
        sprite.bitmap = RPG::Cache.picture(cg[:filename])
        # 缩放缩略图
        if sprite.bitmap.width > 160 || sprite.bitmap.height > 120
          scale = [160.0 / sprite.bitmap.width, 120.0 / sprite.bitmap.height].min
          sprite.zoom_x = scale
          sprite.zoom_y = scale
        end
      rescue
        # 占位缩略图
        sprite.bitmap = Bitmap.new(160, 120)
        sprite.bitmap.fill_rect(0, 0, 160, 120, Color.new(40, 40, 40))
        sprite.bitmap.font.size = 16
        sprite.bitmap.font.color = Color.new(180, 180, 180)
        sprite.bitmap.draw_text(0, 40, 160, 40, "CG ##{cg[:id]}", 1)
        sprite.bitmap.draw_text(0, 60, 160, 40, "(暂无图片)", 1)
      end

      sprite.x = x
      sprite.y = y

      # NEW标记
      unless cg[:viewed]
        new_label = Sprite.new
        new_label.bitmap = Bitmap.new(50, 20)
        new_label.bitmap.fill_rect(0, 0, 50, 20, Color.new(255, 80, 80))
        new_label.bitmap.font.size = 14
        new_label.bitmap.font.color = Color.new(255, 255, 255)
        new_label.bitmap.draw_text(0, 0, 50, 20, "NEW", 1)
        new_label.x = x + 160 - 50
        new_label.y = y
        new_label.z = 6
        @cg_sprites.push(new_label)
      end

      # 编号
      label = Sprite.new
      label.bitmap = Bitmap.new(160, 20)
      label.bitmap.font.size = 14
      label.bitmap.font.color = Color.new(200, 200, 200)
      label.bitmap.draw_text(0, 0, 160, 20, "CG ##{cg[:id]}", 1)
      label.x = x
      label.y = y + 125
      label.z = 6
      @cg_sprites.push(label)

      @cg_sprites.push(sprite)
    end

    # 页码显示
    @page_sprite = Sprite.new
    @page_sprite.bitmap = Bitmap.new(100, 30)
    @page_sprite.bitmap.font.size = 16
    @page_sprite.bitmap.font.color = Color.new(255, 255, 255)
    @page_sprite.bitmap.draw_text(0, 0, 100, 30, "#{@page + 1}/#{@max_page + 1}", 1)
    @page_sprite.x = 540
    @page_sprite.y = 440
    @page_sprite.z = 10
    @cg_sprites.push(@page_sprite)
  end

  #--------------------------------------------------------------------------
  # ● 全屏查看CG
  #--------------------------------------------------------------------------
  def show_fullscreen(cg_index)
    return if cg_index < 0 || cg_index >= @cg_data.size

    cg = @cg_data[cg_index]

    # 标记已查看
    $game_system.vn_cg_viewed[cg[:id]] = true
    cg[:viewed] = true

    @fullscreen_sprite = Sprite.new
    @fullscreen_sprite.z = 100

    begin
      @fullscreen_sprite.bitmap = RPG::Cache.picture(cg[:filename])
      # 缩放至全屏
      scale_x = 640.0 / @fullscreen_sprite.bitmap.width
      scale_y = 480.0 / @fullscreen_sprite.bitmap.height
      scale = [scale_x, scale_y].min
      @fullscreen_sprite.zoom_x = scale
      @fullscreen_sprite.zoom_y = scale
      @fullscreen_sprite.x = (640 - @fullscreen_sprite.bitmap.width * scale) / 2
      @fullscreen_sprite.y = (480 - @fullscreen_sprite.bitmap.height * scale) / 2
    rescue
      @fullscreen_sprite.bitmap = Bitmap.new(640, 480)
      @fullscreen_sprite.bitmap.fill_rect(0, 0, 640, 480, Color.new(20, 20, 20))
      @fullscreen_sprite.bitmap.font.size = 24
      @fullscreen_sprite.bitmap.font.color = Color.new(255, 255, 255)
      @fullscreen_sprite.bitmap.draw_text(0, 200, 640, 80, "CG ##{cg[:id]} 图片不存在", 1)
    end

    @fullscreen_mode = true
    @selected_cg_index = cg_index
  end

  #--------------------------------------------------------------------------
  # ● 关闭全屏
  #--------------------------------------------------------------------------
  def hide_fullscreen
    @fullscreen_sprite.dispose if @fullscreen_sprite
    @fullscreen_sprite = nil
    @fullscreen_mode = false

    # 刷新CG缩略图(NEW标记消失)
    draw_cg_selection
  end

  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    if @fullscreen_mode
      # 全屏模式: 按任何键返回
      if Input.trigger?(Input::B) || Input.trigger?(Input::C)
        $game_system.se_play($data_system.cancel_se)
        hide_fullscreen
      end
      # 左右切换CG
      if Input.trigger?(Input::RIGHT)
        next_index = @selected_cg_index + 1
        if next_index < @cg_data.size
          hide_fullscreen
          show_fullscreen(next_index)
        end
      end
      if Input.trigger?(Input::LEFT)
        prev_index = @selected_cg_index - 1
        if prev_index >= 0
          hide_fullscreen
          show_fullscreen(prev_index)
        end
      end
    else
      # 选择模式
      if Input.trigger?(Input::B)
        $game_system.se_play($data_system.cancel_se)
        $scene = Scene_Map.new
        return
      end

      # 翻页
      if Input.trigger?(Input::RIGHT)
        if @page < @max_page
          $game_system.se_play($data_system.cursor_se)
          @page += 1
          draw_cg_selection
        end
      end
      if Input.trigger?(Input::LEFT)
        if @page > 0
          $game_system.se_play($data_system.cursor_se)
          @page -= 1
          draw_cg_selection
        end
      end

      # 选择CG查看(简化: 按确认键查看当前页第一个CG)
      if Input.trigger?(Input::C)
        selected = @page * 6  # 简化选择
        if selected < @cg_data.size
          $game_system.se_play($data_system.decision_se)
          show_fullscreen(selected)
        end
      end
    end
  end
end
