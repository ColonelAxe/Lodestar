#include "..\..\shared.hpp"
// Server only: restarts a command post for everyone, its panel and all its screens.
// [any object of the post, or its number; reason; seconds without power] call LODESTAR_fnc_rebootPost
// Example: [_laptop, "EMP", 10] call LODESTAR_fnc_rebootPost;
params [["_which", objNull, [objNull, 0]], ["_reason", "EMP", [""]], ["_off", 0, [0]]];
if (!isServer) exitWith {};
private _posts = missionNamespace getVariable ["LODESTAR_posts", []];
private _id = if (_which isEqualType 0) then {_which} else {
    _posts findIf {_which in (_x select POST_OBJECTS) || {(_x select POST_SCREENS) findIf {_x select SCR_OBJECT == _which} >= 0}}
};
if (_id < 0 || {_id >= count _posts}) exitWith {};
[_id, _reason, _off] remoteExecCall ["LODESTAR_fnc_postRestarted", 0];
