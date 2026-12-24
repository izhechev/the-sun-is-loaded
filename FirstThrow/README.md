# The Sun Is Loaded · First Throw 0.17.0

Throw the sun through a jelly, then line up a second hit as it returns. Clear the Glasshouse to open three portals.

[Download for macOS](https://github.com/izhechev/the-sun-is-loaded/releases/download/first-throw-v0.17.0/First-Throw-macOS.zip)

![Moon Court](moon-court.jpg)

## Your first run

Move the mouse to turn and look up or down. Aim with the center crosshair and **left-click** to throw. The sun can hit on the way out and again on the way back. Move with **WASD** relative to your view. When the jelly shows a red warning, jump with **Space** or sidestep the stripe. **Esc** pauses the game. Press **Esc** again or click **Resume** to continue. Choose **Save & Exit** to resume at this room’s entrance on your next launch. Hearts, enemy health, drops, inventory, coins and XP carry over. Attacks restart. Each save loads once, so use **Save & Exit** again before leaving. Closing the window quits without saving.

You have three hearts. Each monster has five. A kill earns 10 XP. Walk over coins to collect them and hearts to heal. A spare heart stays on the floor when you're full.

Clear the Glasshouse and walk into a portal. Release **W** after crossing, then press it again to move. The map in the lower left shows where you are, and each portal shows the room behind it.

| Portal | What you'll find |
| --- | --- |
| Left · Sun Vault | Walk up to the free chest for three coins, a heart and one random bonus. |
| Center · Moon Court | Fight two jellies. Clear both to open the orange portal to Ember Forge. The green portal takes you back. |
| Right · Thorn Vault | Bring at least two hearts. Pay one to enter and collect five coins and 20 XP. Leaving is free. |

Your hearts carry over. Cleared rooms stay empty and each vault pays once per run. Lose your last heart and you respawn in the Glasshouse with fresh enemies and no loot or XP.

## The Green Room

Clear Moon Court and take the lime portal on the left. Use **↑ / ↓** to browse, **E** to buy and **Q** to use a consumable. Leave through the blue portal on the left.

| Stock | Coins |
| --- | ---: |
| Mystery pill | 1 |
| Heart | 2 |
| LSD, Shrooms, Ketamine, Cocaine, Pink cocaine or Weed | 2 each |
| Shield | 3 |
| Twinflare | 5 |

You can carry one item and one consumable together. An occupied slot or full health blocks the corresponding purchase. Wait for a timed effect to end before using the next one.

## Trip 3 · Ember Forge

Clear Moon Court and walk through the orange portal on the right. When the moth shows a red exclamation mark, move sideways with **A** or **D**. The fireball travels toward the spot where you stood when the warning appeared.

Aim at its body between the wings. You can retreat through the left portal during the fight or walk through the center portal after you win. Both return to Moon Court.

## Trip 4 · Sunken Temple

After the fire moth falls, walk through the cyan portal on the right. If your save starts in Moon Court, use the orange portal first. You can return through the left portal during the fight or the center portal after both monsters fall.

- **Coral crab** raises its pincers and sends a wave across the floor. Wait for **Jump!** and press **Space**.
- **Lantern squid** marks your position and fires a bubble. Move sideways with **A** or **D** once it takes aim.

The models are included, so you can play without running Blender. [How they are made](#models-and-type) is at the end of this page.

## Treasure powers

Opening the chest grants one random power alongside the usual loot. It appears on the left, under your coins. Returning keeps the same power. Death resets it.

- **Solar Eclipse** — Press **R** once per run to freeze enemies for three seconds. Keep throwing while they are frozen.
- **Supernova** — Press **R** once per run to hit every living enemy for two hearts.
- **Triple Sun** — Every throw sends three suns out and back automatically.

## Chest bonuses

**Twinflare** deals two damage on the return. **Shield** blocks one hit. If you find a **pill**, walk over it and press **Q** when ready. You have equal odds of moving 35% faster or 30% slower.

### How long a trip lasts

Each effect lasts at least **two minutes of play**. To end it, win a room after fighting there for at least **five seconds** under the effect. Win early and the clock keeps running. If the clock reaches zero first, the display reads **Overtime** until you win a qualifying fight.

Pausing and Save & Exit stop the clock. Leaving a fight through a portal resets its five-second count. The shop, vaults and already cleared rooms give no combat credit. If you still need a clear and land the final hit in the temple early, survive until five seconds and the hit finishes it automatically. Once all fights are over, you cannot buy or use another consumable. Death resets the run.

The six effects are fictional game visuals. LSD splits colors at the edges, Shrooms adds breathing patterns, Ketamine creates a drifting double image, Cocaine adds a red pulse and Pink cocaine varies the pink ripples each time. Weed adds green haze.

## Run from source

Open [Game/project.godot](Game/project.godot) in Godot 4.7.2 and press F5. To run the tests from this folder with Godot on your PATH, use

```sh
godot --headless --path Game --import
for suite in Tests/*.gd; do
  godot --headless --path Game --script "$PWD/$suite" || exit 1
done
```

## Models and type

The rooms, portals, pickups and mouths are modelled by Python scripts in [Sculpt](Sculpt). Each one writes its models straight into `Game/art`. With Python 3.13, install Blender as a package with `pip install bpy`, then run the script you changed, for example `python3 Sculpt/court.py`.

| Script | What it makes |
| --- | --- |
| `orangery.py` | The far end of the Glasshouse, the garden behind it and the butterflies |
| `court.py` | Moon Court and its paper lanterns |
| `vaults.py` | Sun Vault and Thorn Vault |
| `greenroom.py` | The Green Room and its shopkeeper |
| `smithy.py` | Ember Forge |
| `temple.py` | Sunken Temple, its fish and its rays |
| `reef.py` | The coral crab and the lantern squid |
| `jaws.py` | The mouths of all four monsters |
| `treasures.py` | The portal frame, its emblems and everything you can pick up |

The pictures inside the portals are photographs of the rooms. After changing a room, take them again with [views.gd](Sculpt/views.gd).

The lettering is [Fraunces](https://github.com/undercasetype/Fraunces) and [Figtree](https://github.com/erikdkennedy/figtree), both under the SIL Open Font License. The licenses are in `Game/art/type`.
