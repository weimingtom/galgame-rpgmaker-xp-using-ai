#===============================================================================
#  Main Modification
#  Replace the default Scene_Title with a VN title screen,
#  or call $scene = Scene_VisualNovel.new(VN_SampleScript.demo_scene)
#  from an event to start a visual novel sequence.
#===============================================================================

# To use this VN system in your RPG Maker XP project:
#
# 1. Copy all VN_*.rb script files into your project's Script Editor
#    (in order: Config → Background → Portrait → Text → Name → Choices
#     → Interpreter → Scene → SampleScript)
#
# 2. Copy the Graphics assets into your project's Graphics folder
#
# 3. To start a VN scene from an event, use a Script call:
#      $scene = Scene_VisualNovel.new(VN_SampleScript.demo_scene)
#
# 4. To customize, write your own script arrays following the format in
#    VN_SampleScript and pass them to Scene_VisualNovel.new
#
# Optional: Custom Title Screen
# Uncomment below to replace the default title with a VN-style title:

=begin
class Scene_Title2
  def main
    if $BTEST
      battle_test
      return
    end
#    $data_actors        = load_data("Data/Actors.rxdata")
#    $data_classes       = load_data("Data/Classes.rxdata")
#    $data_skills        = load_data("Data/Skills.rxdata")
#    $data_items         = load_data("Data/Items.rxdata")
#    $data_weapons       = load_data("Data/Weapons.rxdata")
#    $data_armors        = load_data("Data/Armors.rxdata")
#    $data_enemies       = load_data("Data/Enemies.rxdata")
#   $data_troops        = load_data("Data/Troops.rxdata")
#    $data_states        = load_data("Data/States.rxdata")
#    $data_animations    = load_data("Data/Animations.rxdata")
#    $data_tilesets      = load_data("Data/Tilesets.rxdata")
#    $data_common_events = load_data("Data/CommonEvents.rxdata")
    $data_system        = load_data("Data/System.rxdata")
    $game_system        = Game_System.new

    # Show title background
    @sprite = Sprite.new
    @sprite.bitmap = RPG::Cache.title($data_system.title_name)

    # Simple press-start loop
    started = false
    until started
      Graphics.update
      Input.update
      if Input.trigger?(Input::C)
        started = true
      end
    end

    @sprite.bitmap.dispose
    @sprite.dispose

    # Start the demo VN scene instead of normal game
    $scene = Scene_VisualNovel.new(VN_SampleScript.demo_scene)
  end
end
=end
