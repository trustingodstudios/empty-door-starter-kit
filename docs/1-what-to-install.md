# What to install

You only need the first two to start. Add the others when you want what they do.

| Tool | What it's for | Cost | License |
|---|---|---|---|
| [Godot 4](https://godotengine.org) | The engine. The game runs in it | Free | MIT |
| [Claude](https://claude.com) or [ChatGPT](https://openai.com) | You say what you want, and it writes the code | Free and paid plans | Paid service |
| [Effekseer](https://effekseer.github.io) and its [Godot plugin](https://github.com/effekseer/EffekseerForGodot4) | Spells, sparks, smoke, anything that glows | Free | MIT |
| [Blender](https://www.blender.org) | Clean up 3D models and give them bones | Free | GPL. What you make in it is yours |
| [TRELLIS.2](https://github.com/microsoft/TRELLIS.2) | Turns one picture into a 3D model | Free, but see below | MIT. Some parts it uses have their own terms |
| [Ollama](https://ollama.com) with [Qwen 3.5](https://ollama.com/library/qwen3.5) | Characters that answer in their own words | Free | Check both pages |
| [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) | Voices for those characters | Free | Apache 2.0 |

## Two honest notes

**TRELLIS.2 needs a big graphics card.** The page asks for an NVIDIA card with at least 24 GB of memory, and it's only tested on Linux. We don't own one. You can rent a card online by the hour, so set a spending limit first, and shut it off when you're done. Read the [license page](https://github.com/microsoft/TRELLIS.2) before you sell anything made with it, because a few of the pieces it depends on have separate terms.

**The talking characters are small models.** The one we use is about 3 GB. It's quick and it's private, and sometimes it says something odd. Give it a short description of who it is, and always write a line for it to fall back on.

## Turning on the keeper

The keeper in the hall works without this. With it, he answers in his own words.

1. Install [Ollama](https://ollama.com).
2. Open a terminal and run `ollama pull qwen3.5:2b`
3. Press Play, walk to the keeper, and press **E**.

What you type goes to `127.0.0.1`, which means your own computer. You can see that on the first few lines of `core/talker.gd`.
