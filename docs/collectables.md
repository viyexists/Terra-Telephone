here's a step by step on how to add collectables
1. Go to the `global.gd` script and find the `var collectables: Array[Dictionary]`
2. add to this array in the format `{"name": <NAME>, "icon": <ICON>, "unlocked": false}`
	- `<NAME>` is the name of your collectable
	- `<ICON>` is the image to use
	- "unlocked" should always be set to false to begin with
3. Add an instance of `res://features/interactables/collectable_template.tscn` to the level
4. Set the `ID` field of the node to the index in the `collectables` array in global
5. Add a child `CollisionPolygon2D`. (This is the trigger for collecting it)
6. If the scale is incorrect this is left as an excersice for the reader >:3
