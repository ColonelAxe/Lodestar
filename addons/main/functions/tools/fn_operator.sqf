#include "..\..\shared.hpp"
// Leaders, and whoever stands at a command post of their side, may do things for the whole side: [unit]
params ["_unit"];
[_unit] call LODESTAR_fnc_isLeader
    || {missionNamespace getVariable ["LODESTAR_ordersByAll", false]}
    || {(missionNamespace getVariable ["LODESTAR_posts", []]) findIf {_x select POST_NAME != "" && {([_unit, _x] call LODESTAR_fnc_canUse) == ""}} >= 0}
