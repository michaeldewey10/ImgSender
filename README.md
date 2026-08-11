# ImgSender

ImgSender is a retail World of Warcraft addon for composing and sending up to three texture images through addon messages.

## Install

Copy the `ImgSender` folder into `World of Warcraft\_retail_\Interface\AddOns\`, then enable it from the addon list. Open the window with `/img`.

## Using it

The window reads top to bottom, in the order you actually work:

1. **Send to** — pick the channel, pick the receiving addon, and set a target if one is needed. A summary line underneath spells out exactly where the message is going.
2. **Image** — set the icon, its size, offset, zoom, flip, and tint. Every field has a tooltip, and number fields respond to the mouse wheel (hold Shift for larger steps).
3. **Preview** — shows the message as it will appear in chat, with the destination named above it. Click an icon to edit it, drag to move it, scroll to zoom.
4. **Message** — the image slots. Click a slot to edit that image; use Duplicate and Remove to manage them, and the Saved menu to store and load whole messages.
5. **Icons** — the icon grid, filtered by category. Save an icon to keep it at the front of the grid.

The footer shows what just happened, how large the message is against the 255-character addon-message limit, and the Send button. Send stays disabled until the message can actually go out, and its tooltip explains what is missing.

## Sending

The built-in delivery methods include MRT, RCLootCouncil, Gargul, HealBot, AllTheThings, and TellMeWhen integrations. The protocol-specific integrations keep their native encoding and addon APIs. The private local build also has an internal ImgSender Listener bridge that is intentionally excluded from this public release.

Custom senders can be created from the `Custom...` button beside the addon dropdown. Each sender has:

- A display name.
- An addon-message prefix, up to 16 characters.
- A message template containing `{{image}}`.

The `{{image}}` token is replaced with the generated WoW texture text. `{{player}}` is replaced with the sender's full player name. Templates are sent through the current delivery channel, including whisper and channel targets where required.

Example:

```text
Prefix: MYADDON
Message: image={{image}}; sender={{player}}
```

The generated message uses WoW texture tags such as:

```text
|TInterface\\Icons\\Spell_Holy_PowerInfusion:64:64:0:0|t
```

The addon also supports zoom-based crop coordinates, horizontal/vertical/180-degree transforms, vertex tinting, drag positioning, modifier-key resizing, saved full messages, icon libraries, and the Ashmaw Cub animal icon.

## Development and packaging

The repository includes `.pkgmeta`, `CHANGELOG.md`, and `LICENSE` for CurseForge packaging. The package name is `ImgSender`. CurseForge project and API identifiers should be added in the project settings or CI secrets when publishing the first release.

`ImgSender.lua` is a single file. The UI is built from a small set of factories — `MakeSection`, `MakeButton`, `MakeEditBox`, `MakeSelectButton`, `MakeToolbarCapsule`, `MakeInfoChip` — over the design tokens in the `UI` table near the top of the file. Changing a token restyles the whole window; there is no per-widget decoration to keep in sync.
