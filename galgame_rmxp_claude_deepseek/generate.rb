#==============================================================================
# ■ RPG Maker XP 视觉小说模板 - 数据文件生成器
#==============================================================================
# 使用方法:
#   1. 安装 Ruby (推荐 Ruby 2.5+)
#   2. 在命令行中运行: ruby generate.rb
#   3. 生成的文件会自动放到 Data/ 目录下
#==============================================================================

require 'zlib'

DATA_DIR = File.join(File.dirname(__FILE__), "Data")
Dir.mkdir(DATA_DIR) unless Dir.exist?(DATA_DIR)

#==============================================================================
# ■ RPG 数据结构定义
#==============================================================================
module RPG

  class Actor
    attr_accessor :id, :name, :class_id, :initial_level, :final_level,
                  :exp_basis, :exp_inflation, :character_name, :character_hue,
                  :battler_name, :battler_hue, :parameters, :weapon_id,
                  :armor1_id, :armor2_id, :armor3_id, :armor4_id,
                  :weapon_fix, :armor1_fix, :armor2_fix, :armor3_fix, :armor4_fix
    def initialize
      @id = 0; @name = ""; @class_id = 1; @initial_level = 1
      @final_level = 99; @exp_basis = 30; @exp_inflation = 30
      @character_name = ""; @character_hue = 0
      @battler_name = ""; @battler_hue = 0
      @parameters = Table.new(6, 100)
      (1..5).each { |i| @parameters[i, 1] = 10 }
      @weapon_id = 0; @armor1_id = 0; @armor2_id = 0
      @armor3_id = 0; @armor4_id = 0
      @weapon_fix = false; @armor1_fix = false; @armor2_fix = false
      @armor3_fix = false; @armor4_fix = false
    end
  end

  class Class
    attr_accessor :id, :name, :position, :weapon_set, :armor_set,
                  :element_ranks, :state_ranks, :learnings
    def initialize
      @id = 0; @name = ""; @position = 0
      @weapon_set = []; @armor_set = []
      @element_ranks = Table.new(1); @state_ranks = Table.new(1)
      @learnings = []
    end
  end

  class Learning
    attr_accessor :level, :skill_id
    def initialize; @level = 1; @skill_id = 1; end
  end

  class Skill
    attr_accessor :id, :name, :icon_name, :description, :scope, :occasion,
                  :animation1_id, :animation2_id, :menu_se, :common_event_id,
                  :sp_cost, :power, :atk_f, :eva_f, :str_f, :dex_f, :agi_f,
                  :int_f, :hit, :pdef_f, :mdef_f, :variance,
                  :element_set, :plus_state_set, :minus_state_set
    def initialize
      @id = 0; @name = ""; @icon_name = ""; @description = ""
      @scope = 0; @occasion = 0
      @animation1_id = 0; @animation2_id = 0
      @menu_se = RPG::AudioFile.new("", 80); @common_event_id = 0
      @sp_cost = 0; @power = 0; @atk_f = 0; @eva_f = 0
      @str_f = 0; @dex_f = 0; @agi_f = 0; @int_f = 0
      @hit = 100; @pdef_f = 0; @mdef_f = 0; @variance = 15
      @element_set = []; @plus_state_set = []; @minus_state_set = []
    end
  end

  class Item
    attr_accessor :id, :name, :icon_name, :description, :scope, :occasion,
                  :animation1_id, :animation2_id, :menu_se, :common_event_id,
                  :price, :consumable, :parameter_type, :parameter_points,
                  :recover_hp_rate, :recover_hp, :recover_sp_rate, :recover_sp,
                  :hit, :pdef_f, :mdef_f, :variance,
                  :element_set, :plus_state_set, :minus_state_set
    def initialize
      @id = 0; @name = ""; @icon_name = ""; @description = ""
      @scope = 0; @occasion = 0
      @animation1_id = 0; @animation2_id = 0
      @menu_se = RPG::AudioFile.new("", 80); @common_event_id = 0
      @price = 0; @consumable = true
      @parameter_type = 0; @parameter_points = 0
      @recover_hp_rate = 0; @recover_hp = 0; @recover_sp_rate = 0; @recover_sp = 0
      @hit = 100; @pdef_f = 0; @mdef_f = 0; @variance = 0
      @element_set = []; @plus_state_set = []; @minus_state_set = []
    end
  end

  class Weapon
    attr_accessor :id, :name, :icon_name, :description, :animation1_id,
                  :animation2_id, :price, :atk, :pdef, :mdef, :str_plus,
                  :dex_plus, :agi_plus, :int_plus,
                  :element_set, :plus_state_set, :minus_state_set
    def initialize
      @id = 0; @name = ""; @icon_name = ""; @description = ""
      @animation1_id = 0; @animation2_id = 0; @price = 0
      @atk = 0; @pdef = 0; @mdef = 0
      @str_plus = 0; @dex_plus = 0; @agi_plus = 0; @int_plus = 0
      @element_set = []; @plus_state_set = []; @minus_state_set = []
    end
  end

  class Armor
    attr_accessor :id, :name, :icon_name, :description, :kind,
                  :auto_state_id, :price, :pdef, :mdef, :eva,
                  :str_plus, :dex_plus, :agi_plus, :int_plus,
                  :guard_element_set, :guard_state_set
    def initialize
      @id = 0; @name = ""; @icon_name = ""; @description = ""
      @kind = 0; @auto_state_id = 0; @price = 0
      @pdef = 0; @mdef = 0; @eva = 0
      @str_plus = 0; @dex_plus = 0; @agi_plus = 0; @int_plus = 0
      @guard_element_set = []; @guard_state_set = []
    end
  end

  class Enemy
    attr_accessor :id, :name, :battler_name, :battler_hue, :maxhp, :maxsp,
                  :str, :dex, :agi, :int, :atk, :pdef, :mdef, :eva,
                  :animation1_id, :animation2_id, :element_ranks,
                  :state_ranks, :actions, :exp, :gold, :item_id,
                  :weapon_id, :armor_id, :treasure_prob
    def initialize
      @id = 0; @name = ""; @battler_name = ""; @battler_hue = 0
      @maxhp = 10; @maxsp = 10; @str = 10; @dex = 10
      @agi = 10; @int = 10; @atk = 10; @pdef = 10; @mdef = 10; @eva = 0
      @animation1_id = 0; @animation2_id = 0
      @element_ranks = Table.new(1); @state_ranks = Table.new(1)
      @actions = [RPG::Enemy::Action.new]; @exp = 0; @gold = 0
      @item_id = 0; @weapon_id = 0; @armor_id = 0; @treasure_prob = 0
    end
    class Action
      attr_accessor :kind, :basic, :skill_id, :condition_turn_a,
                    :condition_turn_b, :condition_hp, :condition_level,
                    :condition_switch_id, :rating
      def initialize
        @kind = 0; @basic = 0; @skill_id = 1
        @condition_turn_a = 0; @condition_turn_b = 1
        @condition_hp = 100; @condition_level = 1
        @condition_switch_id = 0; @rating = 5
      end
    end
  end

  class Troop
    attr_accessor :id, :name, :members, :pages
    def initialize
      @id = 0; @name = ""; @members = []; @pages = [RPG::Troop::Page.new]
    end
    class Member
      attr_accessor :enemy_id, :x, :y, :hidden, :immortal
      def initialize
        @enemy_id = 1; @x = 0; @y = 0; @hidden = false; @immortal = false
      end
    end
    class Page
      attr_accessor :condition, :span, :list
      def initialize
        @condition = RPG::Troop::Page::Condition.new
        @span = 0; @list = [RPG::EventCommand.new]
      end
      class Condition
        attr_accessor :turn_valid, :enemy_valid, :actor_valid,
                      :switch_valid, :turn_a, :turn_b, :enemy_index,
                      :enemy_hp, :actor_id, :actor_hp, :switch_id
        def initialize
          @turn_valid = false; @enemy_valid = false
          @actor_valid = false; @switch_valid = false
          @turn_a = 0; @turn_b = 0; @enemy_index = 0
          @enemy_hp = 100; @actor_id = 1; @actor_hp = 100; @switch_id = 1
        end
      end
    end
  end

  class State
    attr_accessor :id, :name, :animation_id, :restriction, :nonresistance,
                  :zero_hp, :cant_get_exp, :cant_evade, :slip_damage,
                  :rating, :hit_rate, :maxhp_rate, :maxsp_rate,
                  :str_rate, :dex_rate, :agi_rate, :int_rate,
                  :atk_rate, :pdef_rate, :mdef_rate, :eva,
                  :battle_only, :hold_turn, :auto_release_prob,
                  :shock_release_prob, :guard_element_set, :plus_state_set,
                  :minus_state_set
    def initialize
      @id = 0; @name = ""; @animation_id = 0; @restriction = 0
      @nonresistance = false; @zero_hp = false; @cant_get_exp = false
      @cant_evade = false; @slip_damage = false; @rating = 5
      @hit_rate = 100; @maxhp_rate = 100; @maxsp_rate = 100
      @str_rate = 100; @dex_rate = 100; @agi_rate = 100; @int_rate = 100
      @atk_rate = 100; @pdef_rate = 100; @mdef_rate = 100; @eva = 0
      @battle_only = true; @hold_turn = 0; @auto_release_prob = 0
      @shock_release_prob = 0
      @guard_element_set = []; @plus_state_set = []; @minus_state_set = []
    end
  end

  class Animation
    attr_accessor :id, :name, :animation_name, :animation_hue, :position,
                  :frame_max, :frames, :timings
    def initialize
      @id = 0; @name = ""; @animation_name = ""; @animation_hue = 0
      @position = 1; @frame_max = 1
      @frames = [RPG::Animation::Frame.new]; @timings = []
    end
    class Frame
      attr_accessor :cell_max, :cell_data
      def initialize; @cell_max = 0; @cell_data = Table.new(1); end
    end
    class Timing
      attr_accessor :frame, :se, :flash_scope, :flash_color,
                    :flash_duration, :condition
      def initialize
        @frame = 0; @se = RPG::AudioFile.new("", 80)
        @flash_scope = 0
        @flash_color = Color.new(255, 255, 255, 255)
        @flash_duration = 5; @condition = 0
      end
    end
  end

  class Tileset
    attr_accessor :id, :name, :tileset_name, :autotile_names,
                  :panorama_name, :panorama_hue, :fog_name, :fog_hue,
                  :fog_opacity, :fog_blend_type, :fog_zoom, :fog_sx, :fog_sy,
                  :battleback_name, :passages, :priorities, :terrain_tags
    def initialize
      @id = 0; @name = ""; @tileset_name = ""
      @autotile_names = [""] * 7
      @panorama_name = ""; @panorama_hue = 0
      @fog_name = ""; @fog_hue = 0; @fog_opacity = 64
      @fog_blend_type = 0; @fog_zoom = 200; @fog_sx = 0; @fog_sy = 0
      @battleback_name = ""
      @passages = Table.new(1); @priorities = Table.new(1); @terrain_tags = Table.new(1)
    end
  end

  class CommonEvent
    attr_accessor :id, :name, :trigger, :switch_id, :list
    def initialize
      @id = 0; @name = ""; @trigger = 0; @switch_id = 1
      @list = [RPG::EventCommand.new]
    end
  end

  class System
    attr_accessor :magic_number, :party_members, :elements, :switches,
                  :variables, :windowskin_name, :title_name, :gameover_name,
                  :battle_transition, :title_bgm, :battle_bgm, :battle_end_me,
                  :gameover_me, :cursor_se, :decision_se, :cancel_se,
                  :buzzer_se, :equip_se, :shop_se, :save_se, :load_se,
                  :battle_start_se, :escape_se, :actor_collapse_se,
                  :enemy_collapse_se, :words, :test_battlers,
                  :test_troop_id, :start_map_id, :start_x, :start_y, :edit_map_id
    def initialize
      @magic_number = 0
      @party_members = [1]
      @elements = ["", "Fire", "Ice", "Thunder", "Water", "Wind", "Earth"]
      @switches = Array.new(101, ""); @switches[0] = nil
      @switches[1] = "VN_Switch_1"
      @variables = Array.new(101, ""); @variables[0] = nil
      @variables[1] = "Chapter"
      @variables[2] = "Affection"
      @windowskin_name = "001-Blue01"
      @title_name = ""; @gameover_name = ""; @battle_transition = ""
      @title_bgm = RPG::AudioFile.new("", 100)
      @battle_bgm = RPG::AudioFile.new("", 100)
      @battle_end_me = RPG::AudioFile.new("", 100)
      @gameover_me = RPG::AudioFile.new("", 100)
      @cursor_se = RPG::AudioFile.new("056-Right01", 80)
      @decision_se = RPG::AudioFile.new("056-Right01", 80)
      @cancel_se = RPG::AudioFile.new("056-Right01", 80)
      @buzzer_se = RPG::AudioFile.new("056-Right01", 80)
      @equip_se = RPG::AudioFile.new("056-Right01", 80)
      @shop_se = RPG::AudioFile.new("056-Right01", 80)
      @save_se = RPG::AudioFile.new("056-Right01", 80)
      @load_se = RPG::AudioFile.new("056-Right01", 80)
      @battle_start_se = RPG::AudioFile.new("056-Right01", 80)
      @escape_se = RPG::AudioFile.new("056-Right01", 80)
      @actor_collapse_se = RPG::AudioFile.new("056-Right01", 80)
      @enemy_collapse_se = RPG::AudioFile.new("056-Right01", 80)
      @words = RPG::System::Words.new
      @test_battlers = []; @test_troop_id = 1
      @start_map_id = 1; @start_x = 10; @start_y = 7; @edit_map_id = 1
    end
    class Words
      attr_accessor :gold, :hp, :sp, :str, :dex, :agi, :int, :atk, :pdef,
                    :mdef, :weapon, :armor1, :armor2, :armor3, :armor4,
                    :attack, :skill, :guard, :item, :equip
      def initialize
        @gold = "Gold"; @hp = "HP"; @sp = "SP"
        @str = "Str"; @dex = "Dex"; @agi = "Agi"; @int = "Int"
        @atk = "Atk"; @pdef = "PDef"; @mdef = "MDef"
        @weapon = "Weapon"; @armor1 = "Shield"; @armor2 = "Helmet"
        @armor3 = "Armor"; @armor4 = "Accessory"
        @attack = "Attack"; @skill = "Skill"; @guard = "Guard"
        @item = "Item"; @equip = "Equip"
      end
    end
    class TestBattler
      attr_accessor :actor_id, :level, :weapon_id, :armor1_id,
                    :armor2_id, :armor3_id, :armor4_id
      def initialize
        @actor_id = 1; @level = 1; @weapon_id = 0
        @armor1_id = 0; @armor2_id = 0; @armor3_id = 0; @armor4_id = 0
      end
    end
  end

  class Map
    attr_accessor :tileset_id, :width, :height, :autoplay_bgm, :bgm,
                  :autoplay_bgs, :bgs, :encounter_list, :encounter_step,
                  :data, :events
    def initialize(width = 20, height = 15)
      @tileset_id = 1; @width = width; @height = height
      @autoplay_bgm = false; @bgm = RPG::AudioFile.new("", 100)
      @autoplay_bgs = false; @bgs = RPG::AudioFile.new("", 100)
      @encounter_list = []; @encounter_step = 30
      @data = Table.new(3, width, height)
      @events = {}
    end
  end

  class MapInfo
    attr_accessor :name, :parent_id, :order, :expanded, :scroll_x, :scroll_y
    def initialize
      @name = ""; @parent_id = 0; @order = 0
      @expanded = false; @scroll_x = 0; @scroll_y = 0
    end
  end

  class Event
    attr_accessor :id, :name, :x, :y, :pages
    def initialize(x = 0, y = 0)
      @id = 0; @name = ""; @x = x; @y = y; @pages = [RPG::Event::Page.new]
    end
    class Page
      attr_accessor :condition, :graphic, :move_type, :move_speed,
                    :move_frequency, :move_route, :walk_anime, :step_anime,
                    :direction_fix, :through, :always_on_top, :trigger, :list
      def initialize
        @condition = RPG::Event::Page::Condition.new
        @graphic = RPG::Event::Page::Graphic.new
        @move_type = 0; @move_speed = 3; @move_frequency = 3
        @move_route = RPG::MoveRoute.new
        @walk_anime = true; @step_anime = false
        @direction_fix = false; @through = false; @always_on_top = false
        @trigger = 0; @list = [RPG::EventCommand.new]
      end
      class Condition
        attr_accessor :switch1_valid, :switch2_valid, :variable_valid,
                      :self_switch_valid, :switch1_id, :switch2_id,
                      :variable_id, :variable_value, :self_switch_ch
        def initialize
          @switch1_valid = false; @switch2_valid = false
          @variable_valid = false; @self_switch_valid = false
          @switch1_id = 1; @switch2_id = 1; @variable_id = 1
          @variable_value = 0; @self_switch_ch = "A"
        end
      end
      class Graphic
        attr_accessor :tile_id, :character_name, :character_hue,
                      :direction, :pattern, :opacity, :blend_type
        def initialize
          @tile_id = 0; @character_name = ""; @character_hue = 0
          @direction = 2; @pattern = 0; @opacity = 255; @blend_type = 0
        end
      end
    end
  end

  class EventCommand
    attr_accessor :code, :indent, :parameters
    def initialize(code = 0, indent = 0, parameters = [])
      @code = code; @indent = indent; @parameters = parameters
    end
  end

  class MoveRoute
    attr_accessor :repeat, :skippable, :list
    def initialize
      @repeat = true; @skippable = false; @list = [RPG::MoveCommand.new]
    end
  end

  class MoveCommand
    attr_accessor :code, :parameters
    def initialize(code = 0, parameters = [])
      @code = code; @parameters = parameters
    end
  end

  class AudioFile
    attr_accessor :name, :volume, :pitch
    def initialize(name = "", volume = 100, pitch = 100)
      @name = name; @volume = volume; @pitch = pitch
    end
  end
end

#==============================================================================
# ■ 辅助类
#==============================================================================
class Color
  attr_accessor :red, :green, :blue, :alpha
  def initialize(r = 0, g = 0, b = 0, a = 255)
    @red = r; @green = g; @blue = b; @alpha = a
  end
end

class Table
  attr_accessor :data
  def initialize(*args)
    if args.size == 1
      s = args[0]
      @data = [1, 0, 0, 0, 0, s]
      s.times { @data.push(0) }
    elsif args.size == 2
      s, d1 = args
      @data = [2, s, 0, 0, 0, d1]
      d1.times { @data.push(0) }
    elsif args.size == 3
      s, d1, d2 = args
      @data = [3, s, d1, 0, 0, d2]
      (d1*d2).times { @data.push(0) }
    end
  end
  def [](x, y = 0, z = 0)
    dim = @data[0]
    if dim == 1; @data[5 + x]
    elsif dim == 2; @data[5 + x + y * @data[1]]
    elsif dim == 3; @data[5 + x + y * @data[1] + z * @data[1] * @data[2]]
    end
  end
  def []=(x, y = 0, z = 0, v)
    dim = @data[0]
    if dim == 1; @data[5 + x] = v
    elsif dim == 2; @data[5 + x + y * @data[1]] = v
    elsif dim == 3; @data[5 + x + y * @data[1] + z * @data[1] * @data[2]] = v
    end
  end
  def _dump(depth); Marshal.dump(@data); end
  def self._load(str)
    t = Table.new(1); t.data = Marshal.load(str); t
  end
end

# 注册所有 RPG 类到 Marshal
module RPG
  MarshalConstant = {}
  [Actor, Class, Learning, Skill, Item, Weapon, Armor, Enemy,
   Enemy::Action, Troop, Troop::Member, Troop::Page,
   Troop::Page::Condition, State, Animation, Animation::Frame,
   Animation::Timing, Tileset, CommonEvent, System, System::Words,
   System::TestBattler, Map, MapInfo, Event, Event::Page,
   Event::Page::Condition, Event::Page::Graphic, EventCommand,
   MoveRoute, MoveCommand, AudioFile].each do |klass|
    MarshalConstant[klass] = klass
  end
end

#==============================================================================
# ■ 数据保存
#==============================================================================
def save_data(filename, obj)
  File.open(File.join(DATA_DIR, filename), "wb") { |f| Marshal.dump(obj, f) }
  puts "  [OK] #{filename}"
end

puts ""
puts "=" * 50
puts "  RPG Maker XP - Visual Novel Template Generator"
puts "=" * 50
puts ""

# --- Actors ---
actors = [nil]
a = RPG::Actor.new
a.id = 1; a.name = "Protagonist"; a.class_id = 1
a.character_name = ""; a.battler_name = ""
actors.push(a)
save_data("Actors.rxdata", actors)

# --- Classes ---
classes = [nil]
c = RPG::Class.new
c.id = 1; c.name = "Protagonist"
classes.push(c)
save_data("Classes.rxdata", classes)

# --- Skills ---
skills = [nil]
save_data("Skills.rxdata", skills)

# --- Items ---
items = [nil]
save_data("Items.rxdata", items)

# --- Weapons ---
weapons = [nil]
save_data("Weapons.rxdata", weapons)

# --- Armors ---
armors = [nil]
save_data("Armors.rxdata", armors)

# --- Enemies ---
enemies = [nil]
save_data("Enemies.rxdata", enemies)

# --- Troops ---
troops = [nil]
save_data("Troops.rxdata", troops)

# --- States ---
states = [nil]
s = RPG::State.new
s.id = 1; s.name = "Death"; s.restriction = 4; s.zero_hp = true; s.battle_only = false
states.push(s)
save_data("States.rxdata", states)

# --- Animations ---
animations = [nil]
save_data("Animations.rxdata", animations)

# --- Tilesets ---
tilesets = [nil]
t = RPG::Tileset.new
t.id = 1; t.name = "Default"; t.tileset_name = ""
7.times { |i| t.autotile_names[i] = "" }
t.passages = Table.new(1, 384)
384.times { |i| t.passages[0, i] = 0x0F }  # all passable
t.priorities = Table.new(1, 384)
t.terrain_tags = Table.new(1, 384)
tilesets.push(t)
save_data("Tilesets.rxdata", tilesets)

# --- CommonEvents ---
common_events = [nil]
save_data("CommonEvents.rxdata", common_events)

# --- System ---
system = RPG::System.new
system.magic_number = 0xDEADBEEF
system.party_members = [1]
system.title_name = "Title"
system.title_bgm = RPG::AudioFile.new("", 100)
system.start_map_id = 1
system.start_x = 10
system.start_y = 7
system.edit_map_id = 1
save_data("System.rxdata", system)

# --- MapInfos ---
mapinfos = {}
m = RPG::MapInfo.new
m.name = "TitleScreen"
m.parent_id = 0
m.order = 0
m.expanded = true
mapinfos[1] = m
save_data("MapInfos.rxdata", mapinfos)

# --- Map001 ---
map = RPG::Map.new(20, 15)
map.tileset_id = 1
map.autoplay_bgm = true
map.bgm = RPG::AudioFile.new("", 100)

# 自动开始事件: 初始对话
title_event = RPG::Event.new(0, 0)
title_event.id = 1
title_event.name = "AutoStart"
page = RPG::Event::Page.new
page.trigger = 1  # 自动开始
page.list = [
  RPG::EventCommand.new(101, 0, []),               # Show Text
  RPG::EventCommand.new(401, 0, ["Welcome to Visual Novel!"]),
  RPG::EventCommand.new(401, 0, ["Replace this event to build your story."]),
  RPG::EventCommand.new(0, 0, []),                  # Empty (end)
]
title_event.pages = [page]
map.events[1] = title_event
save_data("Map001.rxdata", map)

# --- Done ---
puts ""
puts "=" * 50
puts "  Data files generated successfully!"
puts ""
puts "  Next steps:"
puts "  1. Open Game.rxproj with RPG Maker XP"
puts "  2. Press F11 to open the Script Editor"
puts "  3. Import .rb files from the Scripts/ folder"
puts "     (paste them before the 'Main' script)"
puts "  4. Start building your visual novel!"
puts "=" * 50
puts ""
puts "  VN Script loading order:"
Dir[File.join(File.dirname(__FILE__), "Scripts", "*.rb")].sort.each do |f|
  puts "    -> #{File.basename(f)}"
end
puts ""
