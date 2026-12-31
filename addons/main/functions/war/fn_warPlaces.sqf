#include "..\..\shared.hpp"
// The zones of a campaign on this map: [campaign]. The list itself, so the server can change it.
params ["_war"];
if (_war isEqualTo []) exitWith {[]};
private _index = (_war select WAR_GROUND) findIf {_x select 0 == worldName};
if (_index < 0) exitWith {
    if (!isServer) exitWith {[]};
    private _zones = [];
    (_war select WAR_GROUND) pushBack [worldName, _zones];
    _zones
};
_war select WAR_GROUND select _index select 1
