# Empty Door Starter Kit

A small hall full of doors, made in Godot. Every folder in `games/` is a door. The last door is empty, and it's yours.

![The hall, with three doors and an empty one](docs/hall.png)

This goes with the Song of Farborn video about building one world that any kind of game can live in. It isn't code from Farborn. It's a tiny, fresh version of the same idea, small enough to read in one sitting, and free to use for anything.

## Try it in five minutes

1. Get [Godot 4](https://godotengine.org/download). It's free, and there's nothing to sign up for. This was tested on 4.8.
2. Download this page as a zip (the green **Code** button) and unzip it.
3. Open Godot, press **Import**, pick the `project.godot` file, then press **Play**.

Walk with the arrow keys or WASD. Press **E** at a door. Press **Esc** to come back out.

## Make your own door

1. Copy the folder `games/star_catch` and give it a new name.
2. Open its `door.json` and change the name, the color and the skill.
3. Change the script to be whatever you want.

Press Play again and there's a new door. You never have to touch the hall.

The only two rules: the script on the top node says `extends MiniGame`, and it calls `finish(score)` when it's over. The score comes home as experience in whatever skill you picked. In here, a cart race levels up Baking.

## Change the rules

Go into Checkers and press **1**, **2**, **3** or **4** while you're playing. Kings can fly. Pieces can fight back. The ones you take can switch sides. Every rule is one line in `games/checkers/checkers.gd`, so adding your own is a good first thing to try.

## What's inside

| File | What it does |
|---|---|
| `core/doors.gd` | Looks in `games/` and turns each folder into a door |
| `core/hall.gd` | The room, the player, and walking in and out |
| `core/mini_game.gd` | The two things every game has in common |
| `core/skills.gd` | Level anything, 1 to 99 |
| `core/market.gd` | Prices that go up when you buy a lot and drift back down |
| `core/talker.gd` | A character that answers in its own words, on your own computer |
| `core/check.gd` | A quick test that it all still works |

## The rest of the kit

- [What to install](docs/1-what-to-install.md)
- [How it fits together](docs/2-how-it-fits-together.md)
- [What to ask for first](docs/3-what-to-ask-for-first.md)
- [More tools worth a look](docs/4-more-tools.md)

## License

MIT. Use it, change it, sell what you make with it. The tools it links to have their own licenses, and those are listed with each one.
