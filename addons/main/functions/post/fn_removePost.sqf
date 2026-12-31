#include "..\..\shared.hpp"
// Server only: [post id]. Its number stays, empty, so the other posts keep theirs. Equipment that Zeus set up goes too.
params ["_id"];
if (!isServer || {isRemoteExecuted}) exitWith {};
private _post = LODESTAR_posts param [_id, []];
if (_post isEqualTo []) exitWith {};
if (isNil "LODESTAR_kits") then {LODESTAR_kits = createHashMap};
{deleteVehicle _x} forEach (LODESTAR_kits getOrDefault [_id, []]);
LODESTAR_kits deleteAt _id;
LODESTAR_posts set [_id, [_id, "", sideUnknown, [], [], [], CBA_missionTime]];
publicVariable "LODESTAR_posts";
