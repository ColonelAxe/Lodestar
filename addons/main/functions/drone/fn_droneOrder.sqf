// Server only. A drone goes somewhere, or to another height: [unit, drone, "SEND" or "HEIGHT", place, height]
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_drone", objNull, [objNull]], ["_what", "", [""]], ["_place", [], [[]]], ["_height", 100, [0]]];
if (isNull _unit || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}}) exitWith {};
if (([_unit, _drone] call LODESTAR_fnc_droneAllowed) != "" || {!isNull ([_drone, "DRIVER"] call LODESTAR_fnc_droneUser)}) exitWith {};
if (!finite _height || {isNull driver _drone}) exitWith {};
_height = 20 max _height min 3000;
private _group = group driver _drone;
private _air = _drone isKindOf "Air";
if (_air) then {[_drone, _height] remoteExecCall ["flyInHeight", _drone]};
if (_what == "HEIGHT") exitWith {
    if (_air) then {{if (waypointType _x == "LOITER") then {_x setWaypointLoiterAltitude _height}} forEach waypoints _group};
};
if (_what != "SEND" || {count _place < 2} || {!((_place select [0, 2]) isEqualTypeAll 0)} || {(_place select [0, 2]) findIf {!finite _x} >= 0}) exitWith {};
[_drone, true] remoteExecCall ["setAutonomous", _drone];
for "_i" from (count waypoints _group - 1) to 0 step -1 do {deleteWaypoint [_group, _i]};
private _waypoint = _group addWaypoint [(_place select [0, 2]) + [0], 0];
// A plane can't stand still: it circles around the place.
if (_drone isKindOf "Plane") then {
    _waypoint setWaypointType "LOITER";
    _waypoint setWaypointLoiterRadius 600;
    _waypoint setWaypointLoiterAltitude _height;
} else {
    _waypoint setWaypointType "MOVE";
};
_waypoint setWaypointSpeed "FULL";
if (local leader _group) then {_group setCurrentWaypoint _waypoint};
diag_log text format ["[Lodestar] %1 sends drone %2 to %3, %4 m.", name _unit, groupId _group, mapGridPosition _place, _height];
