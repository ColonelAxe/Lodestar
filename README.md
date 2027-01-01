# Lodestar

A command post, tablet and visor for Arma 3, with the map app **Holocom**. Formerly SynapseOS and ATLAS; written again from scratch. The old version is on the branch `old-version`.

**Status:** test version, not yet tested on a full server.

**Steam Workshop:** [Lodestar](https://steamcommunity.com/sharedfiles/filedetails/?id=3867244972)

![The Lodestar command post in Arma 3](docs/workshop/pictures/7-command-post.jpg)

## What it does

- Command posts with live maps, camera pictures and a 3D terrain table on props of your choice. Uses the consoles and holo tables of OPTRE, 3AS or Legion Studios when they are loaded.
- Tablet and wrist terminal: map, markers, drawings, orders, chat, reports, photos, timers, motion sensors.
- A quiet display while walking, driving and flying, with a layout you can change yourself.
- Drones: fly them by hand and use their guns from the tablet, or send them on the map.
- Hologram calls, AI squads commanded from the 3D table, black box recorders, a campaign that remembers.
- Three editor modules for mission makers: see [MISSIONS.md](MISSIONS.md).

Needs CBA_A3. Works with ACE, TFAR, ACRE, OPTRE, 3AS and Legion Studios; none of them is required.

## Try it and build it

[TESTING.md](TESTING.md) has the install steps, the keys and what to look at. [BOOT.md](BOOT.md) explains the start-up sequence.

Found a bug? [Report it here](https://github.com/ColonelAxe/Lodestar/issues), with the version from the home page, your mod list and the newest .rpt file.

Build with [HEMTT](https://hemtt.dev): `hemtt build` for a test version, `hemtt check` to check the code.
The logic checks need no game: `python3 tests/test_all.py`. They don't replace testing in Arma.
The Workshop page's text and pictures are in [docs/workshop](docs/workshop/PUBLISH.md).

## Licence and credits

GPL version 2, see [LICENSE](LICENSE). The fonts B612 and Michroma are under the SIL Open Font License, see `art/src/B612-OFL.txt` and `art/src/Michroma-OFL.txt`.
Fan-made. Not affiliated with Bohemia Interactive, Microsoft, Halo Studios, OPTRE, Lucasfilm, Disney, 3rd Army Studios or Legion Studios, and contains none of their files.
