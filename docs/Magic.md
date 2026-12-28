# Magic

Do funny magic things that really shouldn't be possible

## TODOs
- Menu for switching magic between inventory and usable slots (slots [1, 2])
- Some indications that the player has recieved a spell from a grimoire
- MAYBE adding spells into heidi's shop

These `TODO`s are listed within `res://features/magic.gd` as well. If you've completed any of them, please update the comments accordingly.

## Setting up magic
Setting up magic is a little bit convoluted since the possibilities are endless, so this will be very high level and will explain nearly nothing.
1. Add in your spell into the spell registry (`var spells` near the top of the file) in `res://features/magic.gd`
```gd
"Some Spell": new_spell(
	"res://assets/YourSpellIcon.png", # This is the spell's icon in the UI
	SomeSpell, # This is the function the spell should call (see step 3). NOTE: dont add () at the end of the function
	5, # This is the mana cost
	2.5, # This is the spell's cooldown (set it to 0.0 for no cooldown),
	SomeSpellCheck, # OPTIONAL: the function to call to check if the spell is castable (see step 2). DEFAULT: always castable
	false, # OPTIONAL: whether the spell is unlocked. DEFAULT: false,
	0, # OPTIONAL: The slot to put the spell in, should always be 0 to not mess with the grimoire mechanic. DEFAULT: 0
)
```
0. **OPTIONAL**: Add a function to check if the spell is able to be called. (this should also be in `res://features/magic.gd`)
The function should return `true` if the spell is able to be cast and `false` if not.
For example, if your function turns orange trees into apple trees, the checker function could return `false` if there are no orange trees near the player.
0. Add in the function to call when casting (this should also be in `res://features/magic.gd`).
Cooldowns and mana usage will be handled for you
0. Add a `Grimoire` into your scene (or any other scene) from the file explorer `res://features/interactables/grimoire.tscn` so the player can collect the spell
0. Assign the `Spell` field the name of the spell (if your spell is keyed as "Some Spell", you enter in "Some Spell")

## What can you do with magic?
Anything that fits into your function. Make sure to balance it with the mana cost tho otherwise it ruins it for everyone else.

## How do I reference the player?
`Global.player`

## How do I reference the level?
`Global.current_stage_node`

## Can I have other mechanics consume mana?
yes
```
Magic.mana -= CONSUMED_AMOUNT
mana_update.emit()
```
