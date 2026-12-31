# The mission maker kit

Three modules under Modules, Lodestar. You connect them with sync lines (right click, Connect, Sync to). No scripting needed.

**When** (a start) → **Then** (what happens). One start can have many Then modules, and one Then can have many starts.

## Example: hack a terminal

1. Place a laptop or terminal, and the module **When: hacked**. Sync them.
2. Place **Then: do this**, choose *Show a notice*, type the text. Sync it to the hack module.
3. Place another **Then: do this** where the enemy depot is, choose *Place a marker here*, type "Depot". Sync that too.

Hack the terminal in the mission and both happen.

## Starts

**When: hacked.** Sync it to a thing. Choose the text, the seconds, who can do it and whether a tablet is needed. Works once per thing.

**When: something happens.**

| What | Uses |
|---|---|
| Players come here | Number: metres around the module |
| Time has passed | Number: seconds |
| Synced things are destroyed | Sync vehicles, buildings you placed, or one soldier of a group (then the whole group counts) |
| A synced trigger fires | Any trigger of your own |
| The threat level gets this high | Number: 1 to 3 |
| A motion sensor feels movement | Name: that sensor, or empty for any |
| A hologram call is answered | Name: the command post |
| A black box is read | Name: the fallen soldier |
| A campaign place becomes ours | Name: the place. Needs a running campaign |
| A timer ends | Name: the timer |
| An order is done | Name: the group |

## What happens

**Then: do this.** "For" picks the side. "Wait first" adds a delay. *All synced starts happened* waits until every start synced to it has happened.

| What | Uses |
|---|---|
| Show a notice | Text |
| Send a chat message | Text, in the chat of the side |
| Give an order | Text with Move, Attack, Defend, Recon or Regroup in it. Goes to this module. Sync groups, or nothing for every group with players. AI groups really go |
| Place a marker here, Report a contact here | Text. Place the module on that spot |
| Start a timer | Text and seconds |
| Set the threat level | Number: 0 to 3 |
| Cut the power | Seconds. Devices and command posts go dark and start up again |
| A synced person calls the command post | Sync the soldier. Text: name of the post, or empty for the first one |
| Sound the alarm | |
| Synced things appear | Sync soldiers (their whole group), vehicles or objects. They are hidden until then |
| A campaign place changes hands | Text: "Agia Marina, enemy", "…, contested" or "…, ours". Number: metres |
| Win or lose the mission | |
| Run code | Text: your code, on the server. `_this` is [position, synced things] |

Players without a tablet or wrist terminal see a notice as a line of system chat.

## The same in a script

On the server:

```sqf
[_laptop, "Hack the terminal", 8, 0, false, {
    params ["_object", "_player"];
    [0, "Terminal hacked."] call LODESTAR_fnc_kitDo;
    [3, "Depot", 0, 0, [2300, 2100, 0]] call LODESTAR_fnc_kitDo;
}] call LODESTAR_fnc_kitAddHack;
```

`kitAddHack`: [object, text, seconds, side, needs a device, code]. `kitDo`: [what, text, number, side, position, synced things].
Side: 0 every player (for a hack) or the players' side, 1 BLUFOR, 2 OPFOR, 3 Independent.
What: 0 notice, 1 chat, 2 order, 3 marker, 4 contact, 5 timer, 6 threat level, 7 power cut, 8 hologram call, 9 alarm, 10 appear, 11 campaign place, 12 win, 13 lose, 14 code.

Listen to Lodestar on the server:

```sqf
["LODESTAR_event", {params ["_kind", "_name", "_side"]; systemChat _kind}] call CBA_fnc_addEventHandler;
```

Kinds: SENSOR, CALL, BOX, PLACE, TIMER, ORDER.
