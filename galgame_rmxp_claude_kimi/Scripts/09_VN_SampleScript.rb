#===============================================================================
#  VN_SampleScript
#  Example visual novel scene script.
#  Copy the array format into your event or modify to create your own scenes.
#===============================================================================

module VN_SampleScript
  def self.demo_scene
    [
      { :type=> :bg, :file=> "bg_room", :transition=> :fade, :duration=> 40 },
      { :type=> :bgm, :file=> "061-Slow04.mid", :volume=> 80 },
      { :type=> :name, :name=> "Narrator" },
      { :type=> :text, :text=> "It was an ordinary morning... or so it seemed." },
      { :type=> :wait_input },

      { :type=> :portrait, :name=> "hero", :emotion=> "neutral", :position=> :left, :active=> true },
      { :type=> :name, :name=> "Hero" },
      { :type=> :text, :text=> "Another day at school. I wonder if anything interesting will happen today?" },
      { :type=> :wait_input },

      { :type=> :portrait, :name=> "heroine", :emotion=> "happy", :position=> :right, :active=> true },
      { :type=> :name, :name=> "Heroine" },
      { :type=> :text, :text=> "Hey! I've been looking for you. Want to walk to class together?" },
      { :type=> :wait_input },

      { :type=> :portrait_active, :position=> :left },
      { :type=> :name, :name=> "Hero" },
      { :type=> :text, :text=> "Sure, why not? But wait... something feels different today." },
      { :type=> :wait_input },

      { :type=> :choices, :options=> ["Go to school", "Skip and go to the park", "Go to the cafe"] },

      # Branch: School
      { :type=> :if_switch, :name=> "choice_0" },
        { :type=> :bg, :file=> "bg_school", :transition=> :fade },
        { :type=> :portrait, :name=> "friend", :emotion=> "happy", :position=> :center, :active=> true },
        { :type=> :name, :name=> "Friend" },
        { :type=> :text, :text=> "Glad you made it! The teacher is about to start the lesson." },
        { :type=> :wait_input },
        { :type=> :portrait_exit, :position=> :center },
      { :type=> :else },

      # Branch: Park
      { :type=> :if_switch, :name=> "choice_1" },
        { :type=> :bg, :file=> "bg_park", :transition=> :fade },
        { :type=> :portrait, :name=> "heroine", :emotion=> "surprised", :position=> :right, :active=> true },
        { :type=> :name, :name=> "Heroine" },
        { :type=> :text, :text=> "We're skipping? You're braver than I thought!" },
        { :type=> :wait_input },
        { :type=> :portrait_exit, :position=> :right },
      { :type=> :else },

      # Branch: Cafe (default)
        { :type=> :bg, :file=> "bg_cafe", :transition=> :fade },
        { :type=> :portrait, :name=> "hero", :emotion=> "happy", :position=> :left, :active=> true },
        { :type=> :name, :name=> "Hero" },
        { :type=> :text, :text=> "A coffee break before school. Perfect idea." },
        { :type=> :wait_input },
        { :type=> :portrait_exit, :position=> :left },
      { :type=> :end_if },
      { :type=> :end_if },

      { :type=> :clear_text },
      { :type=> :name, :name=> "Narrator" },
      { :type=> :text, :text=> "And so, the day continued..." },
      { :type=> :wait_input },

      { :type=> :bgm },
      { :type=> :fade_out, :duration=> 60 },
      { :type=> :end }
    ]
  end

  # Helper to convert choice result to switches
#  def self.prepare_choices(interpreter, choice_index)
#    interpreter.set_switch("choice_#{choice_index}", true)
#  end
end
