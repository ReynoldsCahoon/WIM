# WIM (WoW Instant Messenger) for Hour of Twilight

WIM 3.3.5 shows whispers and chat in instant messenger windows. This version is adapted to the Hour of Twilight client.

![A WIM whisper window in Hour of Twilight, showing the sender's archetype icon and colour](docs/screenshot.png)

Original addon by Pazza (Bronzebeard): https://www.wowace.com/projects/wim-3

## Install

Copy the `WIM` folder into `Interface/AddOns` in your Hour of Twilight folder. Type `/wim` in game for options.

## Changes from WIM 3.3.5

- History records whispers from everyone by default, not only friends and guild members.
- Archetypes, with their colours and icons, replace the WotLK classes in message windows, names and the level filter.
- Names in whisper windows use the same archetype colour as the title bar.
- The talent spec shared with other WIM users is the archetype.
- Who lookups read archetypes and high levels correctly.
- A plain `/who` opens the Who list.
- If you turn on channel windows in WIM (off by default), world chat relayed from Discord shows the Discord icon.
- WIM starts up once, even if `VARIABLES_LOADED` fires again.
- WIM loads on the native client, which has no `realmListbn` CVar.
- Items, quests, achievements and talent builds can be linked into the WIM message box you are typing in.
- The minimap button waits for the minimap layout at login and sits above minimap art.

Edits in the code are marked `-- HoT:`.

## Licence

WIM is listed as All Rights Reserved on WowAce; rights to the original belong to its author. Embedded libraries keep their own licences.
