// Where a start-up is: [time, end]. The time runs from 0 to the end whatever length was chosen in the settings.
// Below 0 there is still no power. It goes on while the device is closed. [0, -1] means there is nothing to wait for.
params [["_key", "DEVICE"]];
(LODESTAR_bootClocks getOrDefault [_key, [-1, 0, false]]) params ["_start", "_off", "_play"];
if (_start < 0) exitWith {[0, -1]};
private _wait = _start - diag_tickTime;
if (_wait > _off + 1) exitWith { // a saved game: the clock started again
    [_key] call LODESTAR_fnc_bootDone;
    [0, -1]
};
if (_wait > 0) exitWith {[-_wait, 1]};
// The screens of a command post have no identity part.
private _end = if (_play) then {[3.3, 4.4] select (LODESTAR_bootLogin && {_key select [0, 7] != "SCREENS"})} else {0};
[-_wait * 5 / (LODESTAR_bootLength max 1), _end]
