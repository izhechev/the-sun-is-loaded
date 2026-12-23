# The Sun Is Loaded · First Throw 0.14.0

Throw the sun through a jelly, then line up a second hit as it returns. Clear the Glasshouse to open three portals.

[Download for macOS](https://github.com/izhechev/the-sun-is-loaded/releases/download/first-throw-v0.14.0/First-Throw-macOS.zip)

![Moon Court](moon-court.jpg)

## Your first run

Move the mouse to turn and look up or down. Aim with the center crosshair and **left-click** to throw. The sun can hit on the way out and again on the way back. Move with **WASD** relative to your view. When the jelly shows a red warning, jump with **Space** or sidestep the stripe. **Esc** pauses the game. Press **Esc** again or click **Resume** to continue. Close the window to quit.

You have three hearts. Each jelly and the fire moth have five. A kill earns 10 XP. Walk over coins to collect them and hearts to heal. A spare heart stays on the floor when you're full.

Clear the Glasshouse and walk into a portal. Release **W** after crossing, then press it again to move. The map shows where you are.

| Portal | What you'll find |
| --- | --- |
| Left · Sun Vault | Walk up to the free chest for three coins, a heart and one random bonus. |
| Center · Moon Court | Fight two jellies. Clear both to open the orange portal to Ember Forge. The green portal takes you back. |
| Right · Thorn Vault | Bring at least two hearts. Pay one to enter and collect five coins and 20 XP. Leaving is free. |

Your hearts carry over. Cleared rooms stay empty and each vault pays once per run. Lose your last heart and you respawn in the Glasshouse with fresh enemies and no loot or XP.

## Trip 3 · Ember Forge

Clear Moon Court and walk through the orange portal on the right. When the moth shows a red exclamation mark, move sideways with **A** or **D**. The fireball travels toward the spot where you stood when the warning appeared.

Aim at its body between the wings. You can retreat through the left portal during the fight or walk through the center portal after you win. Both return to Moon Court.

## Treasure powers

Opening the chest grants one random power alongside the usual loot. Look under the map to see which you got. Returning keeps the same power. Death resets it.

- **Solar Eclipse** — Press **R** once per run to freeze enemies for three seconds. Keep throwing while they are frozen.
- **Supernova** — Press **R** once per run to hit every living enemy for two hearts.
- **Triple Sun** — Every throw sends three suns out and back automatically.

## Chest bonuses

**Twinflare** deals two damage on the return. **Shield** blocks one hit. If you find a **pill**, walk over it and press **Q** when ready. For ten seconds you have equal odds of moving 35% faster or 30% slower.

The five effects are fictional game visuals. LSD splits colors at the edges, Shrooms adds breathing patterns, Ketamine creates a drifting double image, Cocaine adds a red pulse and Pink cocaine varies the pink ripples each time.

## Run from source

Open [Game/project.godot](Game/project.godot) in Godot 4.7.2 and press F5. To run the tests from this folder with Godot on your PATH, use

```sh
godot --headless --path Game --import
for suite in Tests/*.gd; do
  godot --headless --path Game --script "$PWD/$suite" || exit 1
done
```
