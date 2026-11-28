# Outfits Panel

Outfits Panel adds a button to the character screen, to the left of the arrow that shows or hides the character stats. It opens a panel beside the character frame that lists your transmog outfits, marks the active one, and equips an outfit when you click it. Clicking anywhere outside the panel closes it. A star on each row marks a favorite; favorites are listed first (per character). It is made for World of Warcraft Forever.

![The Outfits Panel on the character screen](example.png)

Creating and editing outfits is still done at the transmogrifier.

## How equipping works

The game doesn't let addons switch outfits directly, so Outfits Panel does what an outfit button on your action bar does. When you click an outfit, it is placed in one reserved action slot (default: slot 180, the last button of Action Bar 8) and used from there. **That slot's previous contents are replaced.** The panel closes in combat, and clicks can't re-place the outfit while in combat.

## Options

`/outfitspanel` opens the options (also under AddOns in the game's settings).

- **Action slot:** the slot used for equipping (1-180).
- **Close panel after equipping.**
- **Panel width** and **Maximum height** (longer lists scroll).
- **Show tooltips.**

## Installation

### WoWUp
1. Open WoWUp and select the World of Warcraft Forever client.
2. Go to **Get Addons** and click **Install from URL**.
3. Paste `https://github.com/MechanicalFerret/wowf-outfits-panel` and click **Install**.

WoWUp will then update the addon for you when a new release is published.

### Manual
1. Download the latest zip from the [Releases](https://github.com/MechanicalFerret/wowf-outfits-panel/releases) page.
2. Extract it so the folder is named `OutfitsPanel` and sits inside `World of Warcraft/_forever_/Interface/AddOns`.
3. Restart the game, or run `/reload` if it is already open.
