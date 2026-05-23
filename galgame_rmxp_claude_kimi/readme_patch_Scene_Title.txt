  def command_new_game
...
    #$scene = Scene_Map.new
    $scene = Scene_VisualNovel.new(VN_SampleScript.demo_scene)
