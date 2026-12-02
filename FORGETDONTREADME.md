#  Lemion's notes for Telephone

hi folks it's lemion

## What's about that Z level on the mountains?
Long ago, in a land far, far away there was a script, a script whose name was `obstacle.gd` who resided in `res://features/environment/` (still alive btw).

`obstacle.gd` handled Z levels on mountains and enemies and other stuff, but godot already has a built-in option for this `Y Sort Enabled` within the inspector of a `Node2D`.
I deprecated `obstacle.gd` and switched all old scenes to use Y sort, but it isn't perfect either, especially on static backgroudn components. 

For fixes on the mountain I suggest just turning off Y sort on the `Border` node and setting its Z level really high (like 200)
However, the enemies would still be broken. If you can, you should rewrite obstacle.gd to properly handle enemies and trees, since those depend on the player's Y location currently and can do some funny stuff (if an enemy is behind a tree and the player walks in front of that tree, the enemy now appears to be on the tree).

## Player UI, where is it?
Player UI is in its own scene `res://features/player/ui.tscn`, and is hidden on the player `res://features/player/player.tscn`. It took up quite a bit of screen when editing the level, so I hid it and added `$UI.visible = true` in `_ready()`

## Test overrides
I didn't have time to finish the levels finishable test, so I've had to override it for levels[2] "Kiev Oblast". If you would like to remove the override, please finish the test to search the levels for all subareas and subareas within subareas and load those subareas and teleport the player in that subarea to the seed, then load the level itself again and teleport the player to ratticus. If this is too bothersome for you, maybe just add a dict for how many seeds are within subareas (basically cheating the test as well). Or just remove that test.

This is also a `TODO` item within `res://tests/test_levels_finishable.gd`

## Magic?
I wanted to add a bunch of useless folk magic but it appears that I spent 7 something hours fixing bugs, so I didn't get the chance to add much. The menu for switching your "inventory" spells to your "held" spells also doesn't exist. Please finish it. [Magic.md](docs/Magic.md)

## Level 2 "Kiev Oblast

I apologize sincerely for what I've added, but I must.
As for why the player can't move, yes, that is intentional. If you think that is a horrible idea and no one will ever read that, comment out `player.set_physics_process(false)` on line 9

Technically there is one TODO for level 2, an explosion sound. I don't really know what sound to use for it (generic explosion sounds are fine but this is telephone!!!!), so if you have a good idea for it, chuck it in.
