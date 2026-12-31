// Twice a second: a new threat level is announced once and everything takes its colour.
private _side = side group player;
private _level = [] call LODESTAR_fnc_threat;
if ([_side, _level] isEqualTo LODESTAR_threatShown) exitWith {};
LODESTAR_threatShown params ["_oldSide", "_old"];
LODESTAR_threatShown = [_side, _level];
if (_side == _oldSide && {[player] call LODESTAR_fnc_deviceKind != ""}) then {
    private _who = (LODESTAR_threats get str _side) select 1;
    [
        format ["Threat level: %1", ([_level] call LODESTAR_fnc_threatLook) select 0],
        if (_who == "") then {"Set by the command post."} else {format ["Set by %1.", _who]},
        ["message", "threat"] select (_level > _old)
    ] call LODESTAR_fnc_toast;
};
call LODESTAR_fnc_redraw;
