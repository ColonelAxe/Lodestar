#include "..\..\shared.hpp"
// Starts the screens of a command post on this player's machine: [post, seconds without power, play, reason]
params ["_post", ["_off", 0], ["_play", true], ["_reason", "START"]];
[[_post, "SCREENS"] call LODESTAR_fnc_postKey, _off, _play, _reason] call LODESTAR_fnc_bootClock;
private _object = (_post select POST_SCREENS) param [0, [objNull]] select SCR_OBJECT;
if (_off <= 0 && _play && {LODESTAR_bootSound} && {["sound"] call LODESTAR_fnc_pref} && {!isNull _object}) then {
    private _sound = (call LODESTAR_fnc_bootTheme) get "sounds" select 0;
    if (_sound != "") then {_object say3D [_sound, 25]};
};
// The nearest screens are drawn ten times a second while they start, by one handler that then removes itself.
if (LODESTAR_postHandler < 0) then {
    LODESTAR_postHandler = [{call LODESTAR_fnc_postFrame}, 0.1] call CBA_fnc_addPerFrameHandler;
};
