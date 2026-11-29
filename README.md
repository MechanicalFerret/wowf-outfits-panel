# Outfits Panel

A panel of your transmog outfits on the character screen, for World of Warcraft Forever.

![The Outfits Panel on the character screen](example.png)

## Features

- **Button** to the left of the character stats arrow opens the outfit list.
- **Click an outfit** to equip it. The active outfit is marked.
- **Favorites:** a star on each row; favorites are listed first, per character.

Equipping uses one reserved action slot (default 180, the last button of Action Bar 8), because addons can't switch outfits directly. **That slot's previous contents are replaced.**

Settings: Game Menu > Options > AddOns > Outfits Panel, or `/outfitspanel` (action slot, close after equipping, panel size, tooltips). Outfits are still created and edited at the transmogrifier.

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
