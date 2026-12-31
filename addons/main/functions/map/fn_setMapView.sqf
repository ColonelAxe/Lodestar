// Centres a map and makes its height cover this many metres, whatever its size on screen.
// [map, centre, metres, again]. "again" is for a map just made or resized: it can't be measured in that frame,
// so the wanted view is kept on the map and set properly a moment later. The newest wish counts.
params ["_map", "_centre", "_metres", ["_again", false]];
if (isNull _map) exitWith {};
private _waiting = _map getVariable ["LODESTAR_wanted", []] isNotEqualTo [];
if (_again || _waiting) then {_map setVariable ["LODESTAR_wanted", [_centre, _metres]]};
// A map made or resized by script still works with its old middle until this. Without it the view lands beside the target.
if (_again) then {_map ctrlMapSetPosition []};

private _set = {
    params ["_map", "_centre", "_scale"];
    ctrlMapAnimClear _map;
    _map ctrlMapAnimAdd [0, 0.001 max _scale min 1, _centre];
    ctrlMapAnimCommit _map;
};
if (!_again && !_waiting) exitWith {
    private _now = ([_map] call LODESTAR_fnc_getMapView) select 1;
    [_map, _centre, if (finite _now && {_now > 1}) then {ctrlMapScale _map * _metres / _now} else {0.1}] call _set;
};
[_map, _centre, 0.1] call _set;
if (_waiting) exitWith {}; // the wait is already running
[{
    params ["_map"];
    if (isNull _map) exitWith {};
    (_map getVariable ["LODESTAR_wanted", []]) params [["_centre", []], ["_metres", 0]];
    _map setVariable ["LODESTAR_wanted", []];
    if (_centre isEqualTo []) exitWith {};
    _map ctrlMapSetPosition [];
    [_map, _centre, _metres] call LODESTAR_fnc_setMapView;
}, [_map], 0.1] call CBA_fnc_waitAndExecute;
