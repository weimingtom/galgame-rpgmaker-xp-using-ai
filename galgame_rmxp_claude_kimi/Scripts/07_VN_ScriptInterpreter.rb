#===============================================================================
#  VN_ScriptInterpreter
#  Simple interpreter for visual novel script commands
#  Each command is a hash with :type and relevant keys
#===============================================================================

class VN_ScriptInterpreter
  attr_reader :commands
  attr_reader :index
  attr_reader :waiting
  attr_reader :wait_count
  attr_reader :choice_result

  def set_choice_result(choice_result)
    @choice_result = choice_result
    prepare_choices(@choice_result)
  end
  
  # Helper to convert choice result to switches
  def prepare_choices(choice_index)
    set_switch("choice_#{choice_index}", true)
  end  
  
  def initialize
    @commands = []
    @index = 0
    @waiting = false
    @wait_count = 0
    @choice_result = nil
    @label_map = {}
    @switches = {}      # Simple switch system: "switch_name" => true/false
    @variables = {}     # Simple variable system: "var_name" => value
  end

  def load_script(commands)
    @commands = commands
    @index = 0
    @waiting = false
    @wait_count = 0
    @choice_result = nil
    build_label_map
  end

  def build_label_map
    @label_map = {}
    @commands.each_with_index do |cmd, i|
      if cmd[:type] == :label
        @label_map[cmd[:name]] = i
      end
    end
  end

  def switch?(name)
    @switches[name] || false
  end

  def set_switch(name, value)
    @switches[name] = value
  end

  def variable(name)
    @variables[name] || 0
  end

  def set_variable(name, value)
    @variables[name] = value
  end

  def current_command
    return nil if @index >= @commands.length
    @commands[@index]
  end

  def next_command
    @index += 1 unless @index >= @commands.length
  end

  def jump_to_label(label)
    if @label_map.include?(label)
      @index = @label_map[label]
    end
  end

  def wait(frames)
    @waiting = true
    @wait_count = frames
  end

  def update
    if @waiting
      @wait_count -= 1
      if @wait_count <= 0
        @waiting = false
        @wait_count = 0
        next_command
      end
      return
    end

    cmd = current_command
    return if cmd.nil?

    case cmd[:type]
    when :text, :bg, :portrait, :portrait_exit, :portrait_move,
         :portrait_active, :name, :clear_text, :wait_input,
         :choices, :bgm, :se, :wait, :label, :jump, :if_switch,
         :set_switch, :set_variable, :screen_tone, :shake,
         :fade_out, :fade_in, :transition
      # These are handled by Scene_VisualNovel
      # They signal and wait for the scene to process them
    when :end
      # End of script
    else
      next_command
    end
  end

  def finished?
    @index >= @commands.length || current_command[:type] == :end
  end
end
