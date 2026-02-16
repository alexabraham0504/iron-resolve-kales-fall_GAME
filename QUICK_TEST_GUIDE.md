# Quick Test Setup Guide

## ✅ What's Already Done

1. ✓ Autoloads added to project.godot
2. ✓ Input actions configured (K for skill tree)
3. ✓ DialogueUI scene created
4. ✓ SkillTreeUI scene created
5. ✓ 5 example skills created
6. ✓ Example dialogue JSON created
7. ✓ Test script created

## 🚀 Steps to Test

### 1. Add UI to Your Scene (2 minutes)

Open `Level/Main.tscn` and add:

1. **Add DialogueUI:**
   - Right-click on root node
   - Add Child Node
   - Choose "Instance Child Scene"
   - Select `UI/DialogueUI.tscn`

2. **Add SkillTreeUI:**
   - Right-click on root node
   - Add Child Node
   - Choose "Instance Child Scene"
   - Select `UI/SkillTreeUI.tscn`

3. **Add Test Script:**
   - Right-click on root node
   - Attach Script
   - Select `TestDialogue.gd`
   - Or add a new Node and attach `TestDialogue.gd` to it

### 2. Run the Game

Press F5 to run the game.

### 3. Test Skill Tree

1. Press **G** to give yourself 100 XP (repeat as needed)
2. Press **K** to open the skill tree
3. Click on skills to see details
4. Click "UNLOCK" to unlock skills
5. Skills should turn green when unlocked

**Skill Tree:**
- Gray = Locked (can't unlock yet)
- Yellow = Can unlock (have XP and prerequisites)
- Green = Unlocked

### 4. Test Dialogue System

1. Press **T** to start the test dialogue
2. Press **Space** or **E** to advance dialogue
3. When choices appear, click on them
4. Press **ESC** to skip dialogue

## 🎮 Controls

- **WASD** - Move
- **Space** - Jump
- **Shift** - Sprint
- **Ctrl** - Crouch
- **X** - Light Attack
- **Z** - Heavy Attack
- **C** - Dodge
- **V** - Counter
- **E** - Interact / Advance Dialogue
- **F** - Use Item
- **K** - Open Skill Tree
- **T** - Test Dialogue (test script)
- **G** - Give 100 XP (test script)

## 🔍 Troubleshooting

### Dialogue doesn't start:
- Check console for errors
- Make sure DialogueUI is in the scene
- Make sure dialogue JSON file exists at `Dialogue/Examples/tutorial_intro.json`

### Skill tree doesn't open:
- Check console for errors
- Make sure SkillTreeUI is in the scene
- Make sure skill files exist in `Skills/Definitions/`

### Skills don't load:
- Check that .tres files are in `Skills/Definitions/`
- Check console for "Loaded X skills" message
- Make sure SkillData.gd has no errors

### No XP when killing enemies:
- Enemies should call `player.gain_xp(xp_reward)` when they die
- This is already set up in Enemy.gd line 264

## 📝 Next Steps After Testing

1. **Create More Skills:**
   - Duplicate existing .tres files
   - Change id, name, description, costs
   - Create skill chains

2. **Create More Dialogues:**
   - Copy `tutorial_intro.json`
   - Modify speaker, text, choices
   - Add camera and animation triggers

3. **Style the UI:**
   - Open DialogueUI.tscn and SkillTreeUI.tscn
   - Customize colors, fonts, sizes
   - Add background images

4. **Add Portraits:**
   - Create folder `Assets/UI/Portraits/`
   - Add portrait images
   - Update DialogueUI.gd portraits dictionary

5. **Set Up Cutscene Cameras:**
   - Add Camera3D nodes to your level
   - Register them with CutsceneController
   - Reference them in dialogue JSON

## 🎯 Quick Test Checklist

- [ ] Add DialogueUI to scene
- [ ] Add SkillTreeUI to scene
- [ ] Add TestDialogue script
- [ ] Run game (F5)
- [ ] Press G to get XP
- [ ] Press K to open skill tree
- [ ] Unlock a skill
- [ ] Press T to test dialogue
- [ ] Advance through dialogue
- [ ] Make a choice

## 💡 Tips

- The skill tree shows all skills immediately - you can see the whole tree
- Skills turn yellow when you can afford them
- Dialogue has typewriter effect - press Space to skip
- XP is shared between player.xp and SkillTreeManager
- Unlocked skills automatically apply to player stats

---

**Ready to test!** Just add the UI scenes to your Main scene and press F5! 🚀
