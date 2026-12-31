# How it fits together

## A creature

```
a painting  ->  TRELLIS.2  ->  a 3D shape (.glb)
            ->  Blender    ->  cleaned up, with bones and movement
            ->  Godot      ->  walking around in the game
```

Pick a painting with the whole creature in it, on a plain background, with nothing in front of it. The shape can only be as good as the picture. In Blender, look at the eyes and the feet first, because that's where it goes wrong the most.

## A spell

```
Effekseer editor  ->  an effect file  ->  the Godot plugin  ->  your spell
```

Keep the look and the rules apart. The spell's timing, aim and damage belong to your game. Effekseer only draws it. Then you can change how a spell looks without breaking how it works.

## A character that talks

```
you type  ->  talker.gd  ->  Ollama, on your computer  ->  the character's line
```

Three things that made ours better:

- Tell it who it is in two or three sentences. A long description makes a small model worse.
- Ask for one or two sentences back.
- Always have a written line ready, for when nothing answers.

## A game behind a door

```
games/your_game/door.json  ->  the hall builds a door
you walk in                ->  your scene starts
finish(score)              ->  experience goes home with you
```

This is the part that lets it stay open. The hall doesn't know anything about your game. Your game doesn't know anything about the hall. They only agree on one word, `finish`.
