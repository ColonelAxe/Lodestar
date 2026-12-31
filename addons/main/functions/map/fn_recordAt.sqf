#include "..\..\shared.hpp"
// What was put on the map at this place, or []: [map, position, kinds]. Markers go before lines under them.
params ["_map", "_position", ["_kinds", ["MARKER", "CONTACT", "LINE"]]];
private _reach = (([_map] call LODESTAR_fnc_getMapView) select 1) * 0.04;
private _near = [];
{
    if (_x select REC_KIND in _kinds) then {
        private _distance = [_x, _position] call LODESTAR_fnc_recordDistance;
        if (_distance < _reach) then {_near pushBack [_distance + ([0, _reach * 0.5] select (_x select REC_KIND == "LINE")), _x select REC_ID]};
    };
} forEach values LODESTAR_records;
if (_near isEqualTo []) exitWith {[]};
_near sort true;
LODESTAR_records get (_near select 0 select 1)
