#include "..\..\shared.hpp"
// Twice a second, for each player: what changed in the campaign is told once.
private _war = [] call LODESTAR_fnc_war;
private _zones = ([_war] call LODESTAR_fnc_warPlaces) apply {[_x select 0, _x select 3]};
private _now = [side group player, if (_war isEqualTo []) then {-1} else {_war select WAR_ID}, _zones, if (_war isEqualTo []) then {""} else {_war select WAR_NEXT select 0}];
if (_now isEqualTo LODESTAR_warKnown) exitWith {};
LODESTAR_warKnown params [["_side", sideUnknown], ["_id", -1], ["_before", []], ["_next", ""]];
LODESTAR_warKnown = +_now;
if (_war isEqualTo [] || {[player] call LODESTAR_fnc_deviceKind == ""}) exitWith {};
_now params ["_side1", "_id1", "", "_next1"];
if (_side != _side1 || {_id != _id1}) exitWith {
    // Joined, or a campaign just started.
    private _count = count (_war select WAR_OPS);
    [_war select WAR_NAME, if (_next1 == "") then {format ["%1 so far. Home, Campaign.", [_count, "mission"] call LODESTAR_fnc_warCount]} else {format ["Next: %1", _next1]}, "order"] call LODESTAR_fnc_toast;
};
{
    _x params ["_name", "_state"];
    private _old = _before findIf {_x select 0 == _name};
    if ((_old < 0 || {_before select _old select 1 != _state})) exitWith {
        [_name, switch (_state) do {
            case "OURS": {"Is ours now."};
            case "CONTESTED": {"Is contested."};
            default {"Is held by the enemy."};
        }, ["contact", "accept"] select (_state == "OURS")] call LODESTAR_fnc_toast;
    };
} forEach _zones;
if (_next1 != _next && {_next1 != ""}) then {["What's next", _next1, "order"] call LODESTAR_fnc_toast};
