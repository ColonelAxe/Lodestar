#include "..\..\shared.hpp"
// How far the screens of a command post are, on this player's machine: "WAIT" (nobody came near yet), "OFF", "BOOT" or "ON".
params ["_post"];
private _key = [_post, "SCREENS"] call LODESTAR_fnc_postKey;
if !(_key in LODESTAR_bootClocks) exitWith {["ON", "WAIT"] select (LODESTAR_bootOn && LODESTAR_bootPosts)};
([_key] call LODESTAR_fnc_bootTime) params ["_time", "_end"];
if (_time >= _end) exitWith {"ON"};
["BOOT", "OFF"] select (_time < 0)
