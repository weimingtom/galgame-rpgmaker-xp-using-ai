#===============================================================================
#  Scene_VisualNovel
#  Main scene for running visual novel sequences
#===============================================================================

class Scene_VisualNovel
  def initialize(script_commands = nil, return_scene = Scene_Map)
    @script_commands = script_commands
    @return_scene = return_scene
  end

  def main
    # Create viewport
    @viewport = Viewport.new(0, 0, 640, 480)
    @viewport.z = 100

    # Create sprites and windows
    @background = VN_Sprite_Background.new(@viewport)
    @portraits = {}  # position => VN_Sprite_Portrait
    @text_window = VN_Window_Text.new
    @name_window = VN_Window_Name.new
    @choice_window = VN_Window_Choices.new

    # Interpreter
    @interpreter = VN_ScriptInterpreter.new
    @interpreter.load_script(@script_commands) if @script_commands

    # State
    @processing_command = false
    @wait_for_input = false
    @phase = :running

    # Fade in
    Graphics.transition(20)

    # Main loop
    loop do
      Graphics.update
      Input.update
      update
      if $scene != self
        break
      end
    end

    # Cleanup
    Graphics.freeze
    @viewport.dispose
    @text_window.dispose
    @name_window.dispose
    @choice_window.dispose
  end

  def update
    @background.update
    @portraits.values.each { |p| p.update }
    @text_window.update
    @choice_window.update

    case @phase
    when :running
      update_running
    when :waiting_input
      update_waiting_input
    when :waiting_choice
      update_waiting_choice
    when :exiting
      update_exiting
    end
  end

  def update_running
    return if @interpreter.waiting

    cmd = @interpreter.current_command

    if cmd.nil? || @interpreter.finished?
      @phase = :exiting
      return
    end

    #print("cmd[:type]: ", cmd[:type])
    case cmd[:type]
    when :bg
      @background.set_background(cmd[:file], cmd[:transition] || :fade, cmd[:duration] || 30)
      @interpreter.next_command

    when :portrait
      pos = cmd[:position] || :center
      @portraits[pos] = VN_Sprite_Portrait.new(@viewport) unless @portraits[pos]
      @portraits[pos].set_portrait(cmd[:name], cmd[:emotion] || "neutral", pos, cmd[:active] != false)
      # Deactivate other portraits
      if cmd[:active] != false
        @portraits.each { |k, v| v.set_active(false) unless k == pos }
      end
      @interpreter.next_command

    when :portrait_exit
      pos = cmd[:position] || :center
      if @portraits[pos]
        @portraits[pos].exit
      end
      @interpreter.next_command

    when :portrait_move
      pos = cmd[:position] || :center
      new_pos = cmd[:to] || :center
      if @portraits[pos]
        @portraits.delete(pos)
        @portraits[new_pos] = @portraits[pos]
        @portraits[new_pos].move_to(new_pos)
      end
      @interpreter.next_command

    when :portrait_active
      pos = cmd[:position] || :center
      @portraits.each { |k, v| v.set_active(k == pos) }
      @interpreter.next_command

    when :name
      @name_window.set_name(cmd[:name] || "")
      @interpreter.next_command

    when :text
      @text_window.set_text(cmd[:text])
      @phase = :waiting_input
      @interpreter.next_command

    when :clear_text
      @text_window.clear
      @name_window.clear
      @interpreter.next_command

    when :wait_input
      @phase = :waiting_input
      @interpreter.next_command

    when :choices
      @choice_window.set_choices(cmd[:options])
      @phase = :waiting_choice
      @interpreter.next_command

    when :bgm
      if cmd[:file]
        Audio.bgm_play("Audio/BGM/#{cmd[:file]}", cmd[:volume] || 100, cmd[:pitch] || 100)
      else
        Audio.bgm_stop
      end
      @interpreter.next_command

    when :se
      Audio.se_play("Audio/SE/#{cmd[:file]}", cmd[:volume] || 80, cmd[:pitch] || 100) if cmd[:file]
      @interpreter.next_command

    when :wait
      @interpreter.wait(cmd[:frames] || 30)

    when :label
      @interpreter.next_command

    when :jump
      @interpreter.jump_to_label(cmd[:label])

    when :if_switch
      if @interpreter.switch?(cmd[:name])
        @interpreter.next_command
        @interpreter.set_switch(cmd[:name], false)
      else
        # Skip to matching :end_if or :else
        skip_conditional_blocks(false)
      end

    when :else
      # Skip to matching :end_if or :else
      skip_conditional_blocks(true)      
      
    when :set_switch
      @interpreter.set_switch(cmd[:name], cmd[:value])
      @interpreter.next_command

    when :set_variable
      @interpreter.set_variable(cmd[:name], cmd[:value])
      @interpreter.next_command

    when :screen_tone
      tone = Tone.new(cmd[:r] || 0, cmd[:g] || 0, cmd[:b] || 0, cmd[:gray] || 0)
      duration = cmd[:duration] || 30
      @viewport.tone = tone  # Simple immediate; RGSS1 doesn't have tone transitions
      @interpreter.wait(duration)

    when :shake
      # Simple shake effect
      @viewport.ox = rand(8) - 4
      @viewport.oy = rand(8) - 4
      @interpreter.wait(cmd[:duration] || 20)
      @viewport.ox = 0
      @viewport.oy = 0

    when :fade_out
      Graphics.freeze
      Graphics.transition((cmd[:duration] || 30), "Graphics/Transitions/#{cmd[:transition] || 'fade'}")
      @interpreter.next_command

    when :fade_in
      Graphics.transition((cmd[:duration] || 30))
      @interpreter.next_command

    when :transition
      Graphics.freeze
      Graphics.transition((cmd[:duration] || 30), "Graphics/Transitions/#{cmd[:file] || 'fade'}")
      @interpreter.next_command

    when :end
      @phase = :exiting

    else
      @interpreter.next_command
    end
  end

  def skip_conditional_blocks(looking_for_end_if) #looking_for_else)
    depth = 1
    while depth > 0 && @interpreter.current_command
      @interpreter.next_command
      cmd = @interpreter.current_command
      break if cmd.nil?
      case cmd[:type]
      when :if_switch
        depth += 1
      when :else
        if depth == 1 && !looking_for_end_if
          @interpreter.next_command
          return
        end
      when :end_if
        depth -= 1
        if depth == 0
          @interpreter.next_command
          return
        end
      end
    end
  end

  def update_waiting_input
    if Input.trigger?(Input::C) || Input.trigger?(Input::B)
      if @text_window.typing
        @text_window.skip_typing
      else
        @phase = :running
      end
    end
  end

  def update_waiting_choice
    if !@choice_window.active && !@choice_window.visible
      #print("@choice_window.result==", @choice_window.result)
      @interpreter.set_choice_result(@choice_window.result)
      @phase = :running
    end
  end

  def update_exiting
    Audio.bgm_stop
    Graphics.freeze
    $scene = @return_scene.new
    Graphics.transition(20)
  end
end
