# RMXP Visual Novel Template

A simple visual novel template project for RPG Maker XP.

## Project Structure

```
rmxp1/
├── Game.rxproj              # RMXP project file
├── generate_images.py       # Generates all placeholder images
├── Data/                    # Game data folder (binary .rxdata files)
├── Graphics/                # Image assets
│   ├── Pictures/            # Backgrounds, portraits, UI
│   ├── Titles/              # Title screen
│   ├── Windowskins/         # Text window skin
│   └── Transitions/         # Transition effects
├── Audio/                   # Audio folders (BGM, BGS, ME, SE)
├── Scripts/                 # RGSS engine scripts (text format)
└── Doc/                     # Documentation
```

## Setup Instructions

### 1. Generate Placeholder Images

Run the Python script to generate all placeholder images:

```bash
python3 generate_images.py
```

This creates:
- **Backgrounds**: bg_room, bg_school, bg_street, bg_park, bg_sky, bg_cafe
- **Portraits**: hero, heroine, friend (each with neutral, happy, sad, angry, surprised)
- **UI**: textbox, choice_box, windowskin
- **Transitions**: fade, block, wipe
- **Title**: title screen

### 2. Install Scripts into RMXP

Copy the scripts from `Scripts/` into your RPG Maker XP project's **Script Editor**, **in this order**:

1. `01_VN_Config.rb` — Configuration constants
2. `02_VN_Sprite_Background.rb` — Background display
3. `03_VN_Sprite_Portrait.rb` — Character portraits
4. `04_VN_Window_Text.rb` — Text box with typing effect
5. `05_VN_Window_Name.rb` — Name tag window
6. `06_VN_Window_Choices.rb` — Choice selection
7. `07_VN_ScriptInterpreter.rb` — Script parser
8. `08_Scene_VisualNovel.rb` — Main VN scene
9. `09_VN_SampleScript.rb` — Example scene
10. `99_Main_Mod.rb` — Optional title screen mod

### 3. Copy Graphics

Copy the generated images from `Graphics/` into your RMXP project's `Graphics/` folder, maintaining the subfolder structure.

### 4. Start a VN Scene

From an RPG Maker XP event, add a **Script** command:

```ruby
$scene = Scene_VisualNovel.new(VN_SampleScript.demo_scene)
```

Or write your own scene script (see below).

## Script Command Reference

Write VN scenes as arrays of command hashes:

| Command | Keys | Description |
|---------|------|-------------|
| `:text` | `:text` | Display text with typing effect |
| `:name` | `:name` | Show speaker name |
| `:clear_text` | — | Clear text and name windows |
| `:bg` | `:file`, `:transition`, `:duration` | Change background |
| `:portrait` | `:name`, `:emotion`, `:position`, `:active` | Show character |
| `:portrait_exit` | `:position` | Remove portrait |
| `:portrait_move` | `:position`, `:to` | Move portrait |
| `:portrait_active` | `:position` | Highlight speaker |
| `:choices` | `:options` (array) | Show choice menu |
| `:wait_input` | — | Wait for button press |
| `:wait` | `:frames` | Wait N frames |
| `:bgm` | `:file`, `:volume`, `:pitch` | Play/stop BGM |
| `:se` | `:file`, `:volume`, `:pitch` | Play sound effect |
| `:screen_tone` | `:r`, `:g`, `:b`, `:gray`, `:duration` | Change screen tone |
| `:shake` | `:duration` | Screen shake |
| `:fade_out` / `:fade_in` | `:duration`, `:transition` | Fade effects |
| `:if_switch` / `:else` / `:end_if` | `:name` | Conditional branching |
| `:set_switch` | `:name`, `:value` | Set a switch |
| `:set_variable` | `:name`, `:value` | Set a variable |
| `:label` / `:jump` | `:name` | Jump to label |
| `:end` | — | End scene |

## Example Custom Scene

```ruby
my_scene = [
  { type: :bg, file: "bg_room" },
  { type: :portrait, name: "hero", emotion: "happy", position: :left },
  { type: :name, name: "Hero" },
  { type: :text, text: "This is my custom visual novel scene!" },
  { type: :wait_input },
  { type: :choices, options: ["Yes", "No"] },
  { type: :if_switch, name: "choice_0" },
    { type: :text, text: "You chose Yes!" },
  { type: :else },
    { type: :text, text: "You chose No!" },
  { type: :end_if },
  { type: :wait_input },
  { type: :end }
]

$scene = Scene_VisualNovel.new(my_scene)
```

## Controls

- **Enter/C**: Advance text / Confirm choice
- **Esc/X**: Skip typing animation
- **Up/Down**: Navigate choices

## Customization

Edit `VN_Config.rb` to change:
- Screen dimensions
- Text box size/position
- Colors
- Typing speed
- Windowskin file

Add your own portraits to `Graphics/Pictures/` with naming:
```
portrait_[character]_[emotion].png
```

Add backgrounds to `Graphics/Pictures/` with naming:
```
bg_[scene_name].png
```

## License

This template is provided as-is for RPG Maker XP projects. Placeholder art is generated programmatically and is free to use.
