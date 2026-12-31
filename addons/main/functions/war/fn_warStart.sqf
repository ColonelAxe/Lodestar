#include "..\..\shared.hpp"
// Server only. This mission joins a campaign, at the first thing that happens in it: [campaign]. Gives its entry, or [] when left out.
params ["_war"];
private _id = _war select WAR_ID;
private _now = LODESTAR_warNow getOrDefault [_id, []];
if (_now isEqualTo ["OUT"]) exitWith {[]};
private _ops = _war select WAR_OPS;
if (_now isNotEqualTo []) exitWith {_ops select -1};
// How everything was before this mission, for Leave this mission out.
LODESTAR_warNow set [_id, [+(_war select WAR_GROUND), +(_war select WAR_FALLEN), +(_war select WAR_NEXT)]];
systemTime params ["_year", "_month", "_day"];
private _two = {if (_this < 10) then {format ["0%1", _this]} else {str _this}};
private _title = if (briefingName == "") then {missionName} else {briefingName};
private _number = if (_ops isEqualTo []) then {1} else {(_ops select -1 select 0) + 1};
private _entry = [_number, _title select [0, 40], worldName, format ["%1-%2-%3", _year, _month call _two, _day call _two], 0, 0, 0, []];
_ops pushBack _entry;
if (count _ops > MAX_OPS) then {_ops deleteAt 0};
_entry
