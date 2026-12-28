# Terrafried: Blargh's Revenge, featuring John

This is a game where you have to collect all the seeds without getting caught by the various enemies trying to get you.

After you collect all the seeds, return to Ratticus and get some upgrades from Heidi, and begin all over again.

![](https://github.com/viyexists/Terra-Telephone/blob/main/assets/screenshots/in_game.png)

![](https://github.com/viyexists/Terra-Telephone/blob/main/assets/screenshots/shop.png)

## How to play

This game can be played at [itch.io](https://viywolf.itch.io/terrafried-blarghs-revenge-featuring-john). It is available as a web playable and windows executable.

## Credits

This game was made with Godot 4.7.

#### Art
The logo was made by Viy.

All other assets are from Terra by Hack Club.

Some assets from Terra may have been modified.

## Terra Telephone

This game is part of a collaborative project. Each week, participants work on the game alone before sending it to the next person. When the next person recieves it, they will have no idea what it's like or what features have or have not been implemented.

Once everyone has gone, we will see what strange additions people have made and how the game turns out!

DO NOT READ BELOW IF YOU ARE PARTICIPATING AND IT IS NOT YOUR TURN.

### Note for participants
Documentation for code can be found in the code comments.
For particularly complicated systems please refer to the `./docs`

### Week 1 Features (Viy)
- Added the base features such as walking and obstacles
- Added an enemy that will try to follow you and deal damage
- Collect all seeds and return to Ratticus to continue
- Shop where you can buy upgrades
	- Current upgrades:
	- Super speed
	- Slowness
	- Less tax
	- Inverted controls
- Made a basic tutorial level

### Week 2 Features (Niko)
- Stylised some UI (health bar is now a glass of cider)
- Added an 'attack'. Poncho can throw rotten tomatoes at enemies to knock them back
- (for devs) Level creation tools (auto wall generation)
- Level selection screen & Level system (stages)
- Added configurable entity spawners.
  - Entity/enemy to spawn
  - Once off spawning or continous
  - Single or burst spawns
  - Spawn rate, etc
  - Activation modes
- Enemy system
  - Attack system
- Inventory display (press Tab)
- New enemy Poobert : throws envelopes at the player
- **New documentation for Levels and Enemies**

### Week 3 Features (Lemion)
- Stylised some more UI (Stole the terra UI riiight out of terra)
- Various fixes:
  - Fullscreen menus to be fullscreen and centered
  - Pause menu `Esc` key press
  - Extra ratticus lines after level ends
  - Level unlock, Next level, and Seed count
  - Some shop UI anchoring fixes
  - Random UI flash on death
  - SpeechEngine interrupt
- Added audio to `SpeechEngine`
- Made the settings menu do something at all
- Unit tests with Godot Unit Tests
  - Levels finishable test
  - Pausing test
  - Seed count test
- Balloon boarding animation on level finished
- [Magic system](docs/Magic.md)
  - Grimoires
  - Mana
  - UI for mana and spell switching on slots 1 and 2
- [Subareas](docs/Subareas.md)
- Kiev Oblast level

### Week 4 Features (Reaous)
 - added dialogue manager , dialoge boxes
 - function for camera zoom
 - added alot of lore dumps
 - added jumpscare soundbits
 - added coin pickup sounds
 - adeed my level "dreams"
 - added documentation for dialogue manager addon
 - added lore book so that everyone is on track on what kinda lore we following 

### Week 5 Features (Jazhdo)
- Added advancements
- Improved inventory
- Added confirmation for shop purchases
- Added sprint
- Improved main menu buttons
- Added the game save

### Week 6 Features (Qweeeezi)

- Added a new version of Terra's Audio
- Added a fake seeds feature
- Added new enemies
  - Soulless fox
  - Soulless Blargh
- Made a collectables system
- Documented the collectables system (docs/collectables.md)
- Expanded the lore book (docs/lorebook.md)
- The Hand that Feeds You level (my level!)

### Week 7 Features (Mildly Intelligent (aka Maya))

- Change sprite when collecting seeds
- Fix bug in wall creator and fix borders in *Dreams*
- Add debug menu
- Fix notifications to be better
- New options in settings
- Reworked magic system
- Added new "Shove" spell
- Sorry I didn't make a level
  
### What's next?

Broken things
- ~~Camera shake, located in the `player_camera.gd` script. It does actually work, but for some reason the offset is really large and the camera ends up teleporting everywhere instead of a nice shake.~~ FIXED 👍

#### Here's some ideas that could be added next (these do not have to be added if you don't want to!)
- [ ] Diverse enemy types with abilities
- [ ] Player can attack (add more attacks?) <- Preferably add them to magic
- [ ] More shop items!
- [ ] More stages/levels
- [ ] More interactables (maybe some items that give you temporary abilities when you pick it up?)
- [ ] Player abilities? (invisibility, dash) <- Can also be added to magic
- [x] collectables
- [ ] Balloon cutscene with ratticus and lore in between levels
- [ ] Fix Z levels for mountains and enemies (see: [FORGETDONTREADME](FORGETDONTREADME.md))
- [x] Collected seed sprite so the player knows which seeds are collected
- [x] ADDING JOHN INTO THE GAME >:(
- [ ] More sound effects specifically enemy, attack, envirnonmental
- [ ] MORE MUSIC
- [ ] add some tidbits of lore here and there in every level via dialogue manager :D
- [x] Notifications system
- [ ] Downloadable game savefiles
- [x] Level "dreams" wall or something to keep players from just getting out
