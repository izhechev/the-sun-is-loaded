# The Sun Is Loaded · Guide

Every room, monster and power, then how to test and change the game. To start playing, see [the front page](../README.md#play).

## Throw and dodge

Aim with the center crosshair and **left-click** to throw. The sun can hit on the way out and again on the way back, so line up a second monster for the return. Move with **WASD** relative to your view.

When a jelly shows a red warning, jump with **Space** or sidestep the stripe on the floor.

You have three hearts. Each monster has five. A kill earns 10 XP and drops a coin and a heart. Walk over them to pick them up. A spare heart stays on the floor when you're full.

Your hearts carry over from room to room. Cleared rooms stay empty, and each vault pays once per run. Lose your last heart and you wake up in the Glasshouse with fresh monsters and no loot or XP.

## Save and exit

**Esc** pauses the game. Press it again or click **Resume** to continue.

**Save & Exit** brings you back to the entrance of the same room on your next launch. Hearts, monster health, drops, items, coins and XP carry over. Attacks restart. Each save loads once, so use **Save & Exit** again before leaving. Closing the window quits without saving.

## Glasshouse

![Three open portals in the Glasshouse: treasure, Moon Court and cursed](pictures/portals.jpg)

Beat the jelly to open three portals. Each one shows the room behind it, and the map in the lower left shows where you are. Release **W** after crossing, then press it again to move.

| Portal | Leads to | What's inside |
| --- | --- | --- |
| Left | [Sun Vault](#sun-vault) | A free chest |
| Center | [Moon Court](#moon-court) | Two jellies |
| Right | [Thorn Vault](#thorn-vault) | Five coins and 20 XP, for one heart |

## Moon Court

![Two jellies hover over a lake under a full moon](pictures/moon-court.jpg)

Fight two jellies at once. Beat both and two more portals open: the lime one on the left leads to the [Green Room](#the-green-room), the orange one on the right to [Ember Forge](#ember-forge). The green portal takes you back to the Glasshouse, even during the fight.

## Sun Vault

![A treasure chest in front of golden mosaics](pictures/sun-vault.jpg)

Walk up to the chest. It holds three coins, a heart, one random power and one random bonus.

Your power appears on the left, under your coins. It stays the same when you return and resets when you die.

| Power | What it does |
| --- | --- |
| **Solar Eclipse** | Press **R** once per run to freeze enemies for three seconds. Keep throwing while they are frozen. |
| **Supernova** | Press **R** once per run to hit every living enemy for two hearts. |
| **Triple Sun** | Every throw sends out three suns and brings them back. |

| Bonus | What it does |
| --- | --- |
| **Twinflare** | Deals two damage on the return. |
| **Shield** | Blocks one hit. |
| **Pill** | Walk over it to pocket it, then press **Q** when you're ready. See [Pills](#pills). |

## Thorn Vault

![A crystal heart held by thorns](pictures/thorn-vault.jpg)

Bring at least two hearts, because entering costs one. Walk up to the crystal for five coins and 20 XP. Leaving is free. Once you've taken the reward, coming back is free too.

## The Green Room

![A shopkeeper in a green beanie behind his counter](pictures/green-room.jpg)

Browse with **↑ / ↓**, buy with **E** and take a pill with **Q**. The blue portal on the left leads back to Moon Court.

| Stock | Coins |
| --- | ---: |
| Mystery pill | 1 |
| Heart | 2 |
| LSD, Shrooms, Ketamine, Cocaine, Pink cocaine or Weed | 2 each |
| Shield | 3 |
| Twinflare | 5 |

You can carry one item and one pill together. A full slot or full health blocks the matching purchase.

## Ember Forge

![A giant moth with fangs in front of a furnace](pictures/ember-forge.jpg)

Aim at the fire moth's body, between the wings. When it shows a red exclamation mark, move sideways with **A** or **D**. The fireball flies to the spot where you stood when the warning appeared.

The left portal takes you back to Moon Court during the fight. Beat the moth and two portals open: the cyan one on the right leads to the [Sunken Temple](#sunken-temple), the blue one in the center back to Moon Court.

## Sunken Temple

![A red crab and a purple squid in a sunken temple](pictures/sunken-temple.jpg)

Two monsters attack in turn.

| Monster | Attack | How to dodge |
| --- | --- | --- |
| **Coral crab** | Raises its pincers and sends a wave across the floor | Wait for **Jump!** and press **Space** |
| **Lantern squid** | Marks your position and fires a bubble | Move sideways with **A** or **D** once it takes aim |

You can go back to Ember Forge through the left portal during the fight, or through the center portal after both monsters fall.

## Pills

A pill makes you 35% faster or 30% slower, with equal odds. It also changes what you see.

| Pill | What you see |
| --- | --- |
| LSD | Colors split at the edges |
| Shrooms | Breathing patterns |
| Ketamine | A drifting double image |
| Cocaine | A red pulse |
| Pink cocaine | Pink ripples that differ each time |
| Weed | Green haze |

These effects are fictional game visuals.

An effect lasts at least **two minutes of play**. To end it, win a room after fighting there for at least **five seconds**. Win sooner and the clock keeps running. If the clock runs out first, the display reads **Overtime** until you win such a fight. You can take the next pill once the effect ends.

Pausing and Save & Exit stop the clock. Leaving a fight through a portal resets the five seconds. The shop, the vaults and cleared rooms don't count as fights. If you land the final hit in the Sunken Temple too early, survive until five seconds and the hit finishes it for you. Once every fight is won, you can't buy or take another pill.

## Run the tests

With Godot on your PATH, run this from the `FirstThrow` folder:

```sh
godot --headless --path Game --import
for suite in Tests/*.gd; do
  godot --headless --path Game --script "$PWD/$suite" || exit 1
done
```

## Models and lettering

The models are in the repository, so you only need this section to change them.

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
