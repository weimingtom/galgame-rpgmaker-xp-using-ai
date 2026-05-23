# RMXP Visual Novel Template - Summary

## Project Overview
A simple visual novel template project for RPG Maker XP with placeholder images and a complete RGSS engine.

## Generated Assets

### Images (Graphics/)
- **Backgrounds** (6): bg_room, bg_school, bg_street, bg_park, bg_sky, bg_cafe
- **Character Portraits** (15): hero, heroine, friend (5 emotions each)
- **UI Elements**: title screen, textbox, choice_box, windowskin
- **Transitions** (3): fade, block, wipe

## Engine Scripts (Scripts/)
| Script | Purpose |
|--------|---------|
| 01_VN_Config.rb | Configuration constants |
| 02_VN_Sprite_Background.rb | Background display with fade transitions |
| 03_VN_Sprite_Portrait.rb | Character portraits with slide/fade animations |
| 04_VN_Window_Text.rb | Text box with typing effect |
| 05_VN_Window_Name.rb | Speaker name tag window |
| 06_VN_Window_Choices.rb | Branching choice selection menu |
| 07_VN_ScriptInterpreter.rb | Script command interpreter |
| 08_Scene_VisualNovel.rb | Main VN scene controller |
| 09_VN_SampleScript.rb | Example scene with branching choices |
| 99_Main_Mod.rb | Optional title screen modification |

## Supported Commands
- `:text`, `:name`, `:clear_text` — Text display
- `:bg` — Background switching
- `:portrait`, `:portrait_exit`, `:portrait_move` — Character sprites
- `:choices` — Branching decisions
- `:bgm`, `:se` — Audio playback
- `:wait`, `:wait_input` — Timing control
- `:screen_tone`, `:shake`, `:fade_out`, `:fade_in` — Screen effects
- `:if_switch`, `:set_switch`, `:set_variable` — Variables/conditionals
- `:label`, `:jump` — Flow control

## How to Use
1. Run `python3 generate_images.py` to create placeholder assets
2. Copy scripts from `Scripts/` into RMXP Script Editor in numbered order
3. Copy `Graphics/` assets into the project's Graphics folder
4. Start a VN scene via event script: `$scene = Scene_VisualNovel.new(VN_SampleScript.demo_scene)`

## Controls
- **Enter/C**: Advance text / Confirm choice
- **Esc/X**: Skip typing animation
- **Up/Down**: Navigate choices
