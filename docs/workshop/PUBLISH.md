# Putting Lodestar on the Steam Workshop

The item: https://steamcommunity.com/sharedfiles/filedetails/?id=3867244972. Always update this one, never the old SynapseOS item (3841083569).

## 1. Make the upload folder

Test the build in Arma first. Then, in PowerShell, in the repository folder:

```powershell
powershell -ExecutionPolicy Bypass -File tools\workshop.ps1
```

It takes the build in `$HOME\Lodestar\@Lodestar_Test`, signs it and puts it in `dist\workshop\Lodestar`. The previous one goes to `dist\backup\Lodestar`. The first time it makes a signing key, `.keys\Lodestar.biprivatekey`. Keep a copy of that file somewhere safe and never share it. Servers use the `.bikey` in the mod's `keys` folder.

## 2. The first upload

Arma 3 Tools, Publisher, new item:

| Field | Use |
|---|---|
| Content folder | `dist\workshop\Lodestar` |
| Preview picture | `docs\workshop\preview.jpg` |
| Title | `title.txt` |
| Description | `description.txt` |
| Change note | `changenote.txt` |
| Tags | Mod, Equipment, Editor Extension |
| Visibility | Not public |

Then on the item's Steam page:

1. Change visibility: Unlisted. Anyone with the link can subscribe, and it isn't in the search.
2. Add/Remove required items: CBA_A3.
3. Add pictures from `docs\workshop\pictures`.
4. Subscribe to it yourself, turn off the local mod, and check that the demo starts.

## 3. Link GitHub to it

```powershell
powershell -ExecutionPolicy Bypass -File tools\link-workshop.ps1 "ADDRESS OF THE WORKSHOP PAGE"
```

## Every update

Versions are called 1.0.N, where N goes up by one with every build. The number is in `.hemtt/project.toml` (patch), `mod.cpp`, `addons/main/config.cpp`, `addons/main/functions/check/fn_scriptVersion.sqf`, `TESTING.md` and `changenote.txt`.

Unpack and test the new build, put its source on `dev`, and run step 1 again. Then open the same item in Publisher, choose the same content folder, paste `changenote.txt`, and paste `description.txt` again if it changed.

## Before it goes public

- Tested with 4 to 6 players on a server, with someone joining late.
- `dev` merged into `main`, and the two links to `dev` in the description changed to `main`.
- "[BETA]" out of the title, and the beta version lines out of the description.
- Decide on "UNITED NATIONS SPACE COMMAND" in the start-up (`addons/main/functions/boot/fn_bootThemes.sqf`). It is a name from Halo, owned by Microsoft. The same goes for the Star Wars names in that file, owned by Lucasfilm.
- New picture of the 3D table: in the current one the title on the back screen is cut off, which version 1.0.33 should fix.
