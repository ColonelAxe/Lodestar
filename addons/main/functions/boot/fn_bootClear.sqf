// Takes everything of a start-up off the device: the frame handler and all controls.
params ["_display"];
private _boot = _display getVariable ["LODESTAR_boot", createHashMap];
if ("handler" in _boot) then {[_boot get "handler"] call CBA_fnc_removePerFrameHandler};
_display setVariable ["LODESTAR_boot", createHashMap];
{[_display, _x] call LODESTAR_fnc_clear} forEach ["boot", "bootTitle", "bootChecks", "bootState", "bootLogin"];

// Pages start below the bar again.
private _grid = _display getVariable ["LODESTAR_pageGrid", []];
if (_grid isNotEqualTo []) then {
    _display setVariable ["LODESTAR_grid", _grid];
    _display setVariable ["LODESTAR_pageGrid", []];
};
