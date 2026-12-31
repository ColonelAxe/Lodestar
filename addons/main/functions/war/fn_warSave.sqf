#include "..\..\shared.hpp"
// Server only. Keeps the campaigns in the profile of the server, or of whoever hosts.
{
    private _ops = _x select WAR_OPS;
    if (_x select WAR_ON && {LODESTAR_warNow getOrDefault [_x select WAR_ID, []] isNotEqualTo []} && {_ops isNotEqualTo []}) then {
        (_ops select -1) set [OP_MINUTES, round (CBA_missionTime / 60)];
    };
} forEach LODESTAR_wars;
if (!LODESTAR_warDirty) exitWith {};
LODESTAR_warDirty = false;
profileNamespace setVariable ["LODESTAR_wars", +LODESTAR_wars];
saveProfileNamespace;
