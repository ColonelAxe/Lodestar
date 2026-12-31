// Can this unit answer a call to this target? [unit, number of a command post or a player]
params ["_unit", "_target"];
if (_target isEqualType objNull) exitWith {alive _unit && {_unit == _target}};
private _post = (missionNamespace getVariable ["LODESTAR_posts", []]) param [_target, []];
_post isNotEqualTo [] && {[_unit, _post] call LODESTAR_fnc_callAt}
