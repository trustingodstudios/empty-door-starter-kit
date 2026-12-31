# More tools worth a look

Unless it says so, we haven't used these in the game, so this isn't a review. They're here because they do something interesting. Read each license yourself before you ship with it.

**Let the AI see your game**

- [godot-mcp](https://github.com/Coding-Solo/godot-mcp) (MIT) lets an assistant run your project and read the errors for itself, instead of you pasting them in. In Claude Code: `claude mcp add godot -- npx @coding-solo/godot-mcp`
- [godot-ai](https://github.com/hi-godot/godot-ai) (MIT, needs Godot 4.7 or newer) connects an assistant to the open Godot editor. It sends anonymous usage counts by default. Set `GODOT_AI_DISABLE_TELEMETRY=true` to turn that off.

These can change your files, so keep a copy of your project first.

**Effects**

- [maneki-vfx](https://github.com/francosae/maneki-vfx) (MIT, needs Godot 4.7 or newer) writes effects as plain text files, so an assistant can make and change them.

**Big outdoor places**

- [Terrain3D](https://github.com/TokisanGames/Terrain3D) (MIT) is a fast terrain tool for Godot. This one is in our project, though we keep it off the planets and the tracks.

**Physics**

- [Jolt](https://github.com/jrouwe/JoltPhysics) (MIT) is built into Godot now. You turn it on in Project Settings, under Physics. We use it.
