// Server only. Makes a thing hackable: [object, text, seconds, side (0 every player, 1 to 3), needs a device, what happens]
// What happens is code, with [object, player] in _this, or a module of the kit.
// Example: [_laptop, "Hack the terminal", 8, 0, false, {[3, "Enemy depot", 0, 0, getPos (_this select 0)] call LODESTAR_fnc_kitDo}] call LODESTAR_fnc_kitAddHack;
if (!isServer) exitWith {};
params [["_object", objNull, [objNull]], ["_text", "Hack the terminal", [""]], ["_seconds", 8, [0]], ["_side", 0, [0]], ["_device", false, [false]], ["_then", {}, [{}, objNull]]];
if (isNull _object) exitWith {};
if (isNil "LODESTAR_hacks") then {LODESTAR_hacks = []; LODESTAR_hackThens = []};
LODESTAR_hacks pushBack [count LODESTAR_hacks, _object, _text, 0.5 max _seconds min 120, _side, _device, false];
LODESTAR_hackThens pushBack _then;
publicVariable "LODESTAR_hacks";
