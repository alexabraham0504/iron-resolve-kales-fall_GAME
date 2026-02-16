# Dialogue & Cutscene System

## Overview
A complete dialogue and cutscene system with JSON-based dialogue files, branching conversations, player choices, camera control, and animation triggers.

## Components

### 1. DialogueData.gd
Resource class that loads and parses JSON dialogue files.

**Features:**
- Nested dialogue nodes for branching conversations
- Multiple lines per node
- Player choice support
- Camera and animation triggers per line
- Event hooks (on_start_event, on_end_event)

### 2. DialogueManager.gd (Autoload)
Singleton that manages dialogue playback and state.

**Key Methods:**
- `play_dialogue(dialogue_path, start_node)` - Start a dialogue
- `advance()` - Move to next line
- `select_choice(choice_index)` - Select a player choice
- `end_dialogue()` - End current dialogue

**Signals:**
- `dialogue_started(dialogue_name)`
- `dialogue_ended`
- `line_displayed(speaker, text, portrait)`
- `choices_presented(choices)`
- `dialogue_event(event_name)`

### 3. DialogueUI.gd
UI component for displaying dialogue.

**Features:**
- Text reveal animation (typewriter effect)
- Speaker name and portrait display
- Interactive choice buttons
- Continue indicator
- Skip dialogue support

### 4. CutsceneController.gd
Manages camera transitions and animations during cutscenes.

**Features:**
- Register multiple cutscene cameras
- Smooth camera transitions
- Animation triggering
- Automatic return to gameplay camera

## JSON Dialogue Format

```json
{
  "name": "dialogue_name",
  "nodes": [
    {
      "id": "start",
      "on_start_event": "optional_event",
      "lines": [
        {
          "speaker": "Character Name",
          "text": "Dialogue text here",
          "portrait": "portrait_key",
          "camera_target": "camera_name",
          "animation": "target_path|animation_name",
          "wait_time": 0.5,
          "choices": [
            {
              "text": "Choice text",
              "next_node": "node_id",
              "condition": "optional_condition"
            }
          ]
        }
      ],
      "next_node": "next_node_id",
      "on_end_event": "optional_event"
    }
  ]
}
```

## Setup Instructions

### 1. Add Autoloads
In **Project Settings > Autoload**, add:
- `DialogueManager` → `res://Dialogue/DialogueManager.gd`
- `CutsceneController` → `res://Dialogue/CutsceneController.gd`

### 2. Create DialogueUI Scene
1. Create a new scene with `Control` as root
2. Add the following structure:
```
Control (DialogueUI.gd)
└─ DialoguePanel (Panel)
   ├─ Portrait (TextureRect)
   ├─ VBox (VBoxContainer)
   │  ├─ SpeakerLabel (Label)
   │  ├─ TextLabel (RichTextLabel)
   │  └─ ChoicesContainer (VBoxContainer)
   └─ ContinueIndicator (Label) - text: "▼"
```
3. Save as `res://UI/DialogueUI.tscn`
4. Add to your main scene or HUD

### 3. Register Cutscene Cameras
In your level script:
```gdscript
func _ready():
    CutsceneController.register_camera("npc_closeup", $Cameras/NPCCloseup)
    CutsceneController.register_camera("player_view", $Cameras/PlayerView)
```

### 4. Play Dialogue
```gdscript
# From any script
DialogueManager.play_dialogue("res://Dialogue/Examples/tutorial_intro.json")
```

## Event System

### Camera Events
Format: `"camera:camera_name"`
```json
{
  "camera_target": "npc_closeup"
}
```

### Animation Events
Format: `"animation:node_path|animation_name"`
```json
{
  "animation": "Player|wave"
}
```

### Custom Events
```json
{
  "on_start_event": "spawn_enemies",
  "on_end_event": "unlock_door"
}
```

Listen for events:
```gdscript
DialogueManager.dialogue_event.connect(_on_dialogue_event)

func _on_dialogue_event(event_name: String):
    match event_name:
        "spawn_enemies":
            # Spawn enemies
        "unlock_door":
            # Unlock door
```

## Example Usage

### Simple Linear Dialogue
```json
{
  "name": "simple_greeting",
  "nodes": [
    {
      "id": "start",
      "lines": [
        {
          "speaker": "Guard",
          "text": "Halt! State your business.",
          "portrait": "guard"
        },
        {
          "speaker": "Guard",
          "text": "Very well, you may pass.",
          "portrait": "guard"
        }
      ]
    }
  ]
}
```

### Branching Dialogue with Choices
See `res://Dialogue/Examples/tutorial_intro.json`

## Input Controls
- **Interact/Accept**: Advance dialogue or skip text reveal
- **Cancel**: Skip entire dialogue

## Styling the UI
Edit the DialogueUI scene to customize:
- Panel background and borders
- Font sizes and colors
- Portrait size and position
- Choice button styling
- Text reveal speed (in DialogueUI.gd: `reveal_speed`)
