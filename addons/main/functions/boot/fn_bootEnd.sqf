// The start-up is over: opens the page that was asked for and lets it rise into place.
params ["_display"];
private _boot = _display getVariable ["LODESTAR_boot", createHashMap];
if (count _boot == 0) exitWith {};
private _theme = _boot get "theme";
private _offline = _boot get "offline";
[_display] call LODESTAR_fnc_bootClear;
[_boot get "key"] call LODESTAR_fnc_bootDone;
([_display] + (_boot get "then")) call LODESTAR_fnc_firstPage;

(_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w", "_h"];
private _seconds = 0.6 * LODESTAR_bootLength / 5;
[flatten values (_display getVariable "LODESTAR_layers"), _seconds, 1.2 * _uh] call LODESTAR_fnc_fadeIn;
// A short notice in the bar at the top, next to the clock. Not while the bar shows a threat level.
if ([] call LODESTAR_fnc_threat > 0) exitWith {};
private _notice = [_display, "bootNotice", [9.5, -3, 36, 2.6], ["TACTICAL NETWORK ONLINE", "OPERATING IN OFFLINE MODE"] select _offline, 1.3, (_theme get (["good", "warn"] select _offline)) + [1]] call LODESTAR_fnc_bootText;
[[_notice], _seconds] call LODESTAR_fnc_fadeIn;
[{
    params ["_notice"];
    if (!isNull _notice) then {
        _notice ctrlSetFade 1;
        _notice ctrlCommit 0.5;
    };
}, [_notice], 3] call CBA_fnc_waitAndExecute;
