#include "..\..\shared.hpp"
// Steps through the shared Landing markers and the end of your flight path, then none.
private _places = (["MARKER"] call LODESTAR_fnc_records) select {_x select REC_DATA select 0 == "landing"} apply {_x select REC_DATA select 1};
private _path = LODESTAR_records getOrDefault [LODESTAR_route, []];
if (_path isNotEqualTo []) then {
    private _points = _path select REC_DATA select 0;
    _places pushBack (_points select ([count _points - 1, 0] select LODESTAR_routeBack));
};
if (_places isEqualTo []) exitWith {hint "No landing zone is shared yet. Put a Landing marker on the map, or click the map and press Land here."};
private _now = if (LODESTAR_zone isEqualTo []) then {-1} else {_places findIf {_x distance2D (LODESTAR_zone select 0) < 1}};
[_places param [_now + 1, []]] call LODESTAR_fnc_setLanding;
