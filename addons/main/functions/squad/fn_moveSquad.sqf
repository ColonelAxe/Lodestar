#include "..\..\shared.hpp"
// Server only. Sends a group without players to carry out an order: [side, order record]
params ["_side", "_record"];
(_record select REC_DATA) params ["_group", "", "_task", "_position"];
if (units _group findIf {isPlayer _x} >= 0) exitWith {};

// A new order replaces what they were doing.
{
    (LODESTAR_store get _x) params ["_theirs", "_old"];
    if (_theirs == _side && {_old select REC_KIND == "ORDER"} && {_old isNotEqualTo _record} && {_old select REC_DATA select 0 == _group} && {_old select REC_DATA select ORDER_STATE != "DONE"}) then {
        LODESTAR_store deleteAt _x;
        [_side, _old, "REMOVE"] call LODESTAR_fnc_tellSide;
    };
} forEach keys LODESTAR_store;

for "_i" from (count waypoints _group - 1) to 0 step -1 do {deleteWaypoint [_group, _i]};
private _waypoint = _group addWaypoint [_position, 0];
_waypoint setWaypointType (["MOVE", "SAD", "HOLD", "MOVE", "MOVE"] select ((["Move", "Attack", "Defend", "Recon", "Regroup"] find _task) max 0));
_waypoint setWaypointBehaviour (["AWARE", "STEALTH"] select (_task == "Recon"));
_waypoint setWaypointCombatMode (["YELLOW", "RED", "YELLOW", "GREEN", "YELLOW"] select ((["Move", "Attack", "Defend", "Recon", "Regroup"] find _task) max 0));
_waypoint setWaypointSpeed (["NORMAL", "FULL"] select (_task in ["Move", "Regroup"]));
if (local leader _group) then {
    _group setCurrentWaypoint _waypoint;
    {_x doFollow leader _group} forEach units _group;
};
_record select REC_DATA set [ORDER_STATE, "ACCEPTED"];
[_side, _record, "STATE"] call LODESTAR_fnc_tellSide;
LODESTAR_squads pushBack [_record select REC_ID, _side, _group, -1];
diag_log text format ["[Lodestar] %1 goes to %2: %3.", groupId _group, mapGridPosition _position, _task];
