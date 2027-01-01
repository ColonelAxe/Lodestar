# Lodestar start-up sequence

Checked in a pretend engine and compiled with HEMTT. Not run in Arma yet.

## 1. What it does

The first time you open your tablet or wrist terminal in a mission, it starts up in about 5 seconds: logo and name, ten checks with a progress bar, your identity, then the page you asked for. After that it opens at once. Space, Enter or Skip ends it, Escape or Close closes the device. If you close it halfway, the start-up carries on by the clock.

A command post does the same. Its screens start when you first come within about 25 metres and can see them: one lists the checks, the others link up, then the maps and the 3D terrain appear. Its panel starts the first time you open it, and shows the command post instead of a soldier.

Every player sees this on their own machine and nothing goes over the network. Only a restart or an EMP on a command post is shared with everyone. Zeus windows, the quick map and the HUD editor have no start-up.

## 2. Files

New, in `addons/main/functions/boot`:

| Job | Files (`fn_...`) |
|---|---|
| Running it | `bootStart` (times of every step), `bootFrame`, `bootClock`, `bootTime`, `bootNeeded`, `reboot`, `bootAgain` |
| What appears | `bootCue`, `bootTitle`, `bootText`, `fadeIn` |
| Checks | `bootChecks`, `bootState`, `addBootCheck` |
| Player | `bootIdentity`, `bootClearance` |
| Command post | `postPower`, `startPost`, `postFrame`, `bootScreen`, `bootPostFacts`, `rebootPost`, `postRestarted`, `postKey` |
| Look | `bootThemes`, `bootTheme` |
| Ending | `bootSkip`, `bootEnd`, `bootDone`, `bootClear` |

Also new: `functions/ui/fn_firstPage.sqf` three sounds (`sounds/boot*.wav`) and eight pictures (`ui/boot_*.paa`), all made by `art/build_art.py`.
Changed: `ui/fn_openDevice.sqf`, `core/fn_preInit.sqf` (settings), `pages/fn_pageSettings.sqf` (restart button), `config.cpp`, `displays.hpp`, `core/fn_tick.sqf`, `post/fn_updateScreen.sqf`, `post/fn_request.sqf`, `pages/fn_pageConsole.sqf`.

## 3. How it fits in

`fn_openDevice` still opens the device. When a start-up is due it calls `fn_bootStart`, which draws on that same device and opens the page when it is done. One frame handler runs during the start-up and removes itself when it ends or the device closes. The screens of a command post have one handler of their own, ten times a second, also only while they start.

## 4. Restart it yourself

Settings, Map and flight, Restart Lodestar. For a command post: Restart, top right in its panel; that is for everyone. Or run this in the debug console:

    ["MANUAL"] call LODESTAR_fnc_reboot;

## 5. EMP and electronic warfare

On the player's own machine, 10 seconds without power and then a restart:

    ["EMP", 10] call LODESTAR_fnc_reboot;

From the server, for the players that were hit:

    ["EMP", 10] remoteExecCall ["LODESTAR_fnc_reboot", _playersHit];

A command post, for everyone, on the server. Use any object of the post:

    [_laptop, "EMP", 10] call LODESTAR_fnc_rebootPost;

Players can't do this to each other: only the server may send it. Without power the device and the quick map don't work, and a command post has no panel, screens or 3D terrain. The HUD and cockpit map keep working.

Add your own line, or replace one by using its id (system, hardware, visor, satcom, network, fleetcom, isr, telemetry, radio, security). Run it on every player's machine, for example in `initPlayerLocal.sqf`:

    ["orbital", "Contacting orbital support", {["UNAVAILABLE", "ONLINE"] select MyMod_ready}, true] call LODESTAR_fnc_addBootCheck;

`true` means it shows CONNECTING first. For a command post, add `"POST"` after it.

States: OK, ONLINE, FAILED, DEGRADED, UNAVAILABLE, RESTRICTED, OFFLINE, CONNECTING. `["DEGRADED", "jammed"]` adds a short note.

## 6. Texts, pictures, sounds and looks

All names, texts and colours are in `fn_bootThemes.sqf`. Change them there, or copy the hashmap for a second look (ODST, Spartan, ONI) with its own `id` and `label`. It then appears in the settings.

- Big words such as SYSTEM ONLINE are pictures in the title lettering. If you change such a text, remove its line from `pictures` and it shows as normal text.
- Logo: put a square `.paa` in the addon and set `logo` to its path. It is the Lodestar logo now (`start_logo`).
- Sounds: add a class to `CfgSounds` in `config.cpp` and name it in `sounds`: start, online, access granted. `""` is silence.
- Timing: the numbers in `_cues` in `fn_bootStart.sqf`.

Looks in the list: UNSC Marines, and four for Star Wars: Republic, Empire, Rebels, Separatists. Automatic, the normal choice, is Star Wars as soon as 3AS or Legion Studios is loaded, also beside OPTRE, and UNSC otherwise. Which Star Wars army goes by the player's uniform, vest, helmet and unit; Republic when they say nothing. "Name of your unit" in the same settings replaces the army's name; a server can fix it for everyone. `words` in a look changes lines of the checks.

Players choose under Options, Addon Options, Lodestar, Start-up sequence: on or off, length, identity screen, scanning line, sounds, skipping, again after a respawn, command posts too, and the look. A server can fix any of them.

## 7. Test list

Single player
- [ ] First opening plays the whole start-up, the second opens at once
- [ ] SATCOM says OFFLINE, with the offline warning
- [ ] Space, Enter, Skip, Escape and Close all work, and you can move normally afterwards
- [ ] Close halfway and open again
- [ ] Restart Lodestar in Settings
- [ ] The Lodestar logo: sharp, and large enough?
- [ ] No text is cut off, also on the wrist terminal
- [ ] `["EMP", 10] call LODESTAR_fnc_reboot;`
- [ ] Save during the start-up and load that game

Command post
- [ ] Screens on standby from afar, start-up when you come near, then the maps
- [ ] The text on the real screens is readable
- [ ] The 3D terrain appears after the start-up
- [ ] The frame rate stays fine while several screens start
- [ ] The panel starts up the first time only
- [ ] Restart in the panel; a second player sees it too
- [ ] `[_laptop, "EMP", 10] call LODESTAR_fnc_rebootPost;`

Multiplayer, also on a dedicated server
- [ ] SATCOM says ONLINE, and each player sees their own name, group and rank
- [ ] One player's start-up doesn't show for others
- [ ] A late joiner gets it once
- [ ] Again after a respawn, with that setting on
- [ ] An EMP from the server hits only the chosen players

## 8. Limits

- SATCOM says whether you are in multiplayer, FLEETCOM whether your side has a command post, ISR how many cameras there are. Nothing fails at random.
- Clearance shows your rights in Lodestar: 2 uses it, 3 may give orders, 4 is Zeus.
- The service number comes from your name and Steam number and stays the same while you keep your name. The Steam number isn't shown.
- Maps don't fade in, they appear at once. Arma has no fade for them that we could check.
- Needs only CBA, like the rest of Lodestar.
