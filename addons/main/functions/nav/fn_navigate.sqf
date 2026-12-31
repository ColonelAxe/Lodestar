#include "..\..\shared.hpp"
// Twice a second: the way to the next point. LODESTAR_nav is [] without a path, or
// [position, point, how many points, metres, bearing, seconds or -1].
LODESTAR_nav = [];
private _record = LODESTAR_records getOrDefault [LODESTAR_route, []];
if (_record isEqualTo []) exitWith {LODESTAR_route = -1};
private _points = +(_record select REC_DATA select 0);
if (LODESTAR_routeBack) then {reverse _points};
private _vehicle = vehicle player;
private _speed = vectorMagnitude velocity _vehicle;
// Close enough counts as reached. Fast aircraft turn wide, so for them that is farther out.
private _near = if (_vehicle isKindOf "Air") then {150 max (_speed * 4)} else {[15, 40] select (_vehicle != player)};
private _last = count _points - 1;
LODESTAR_routeAt = 0 max LODESTAR_routeAt min _last;
if (LODESTAR_routeAt < _last && {_vehicle distance2D (_points select LODESTAR_routeAt) < _near}) then {LODESTAR_routeAt = LODESTAR_routeAt + 1};
private _next = _points select LODESTAR_routeAt;
private _distance = _vehicle distance2D _next;
LODESTAR_nav = [_next, LODESTAR_routeAt + 1, _last + 1, _distance, _vehicle getDir _next, if (_speed > 3) then {_distance / _speed} else {-1}];
