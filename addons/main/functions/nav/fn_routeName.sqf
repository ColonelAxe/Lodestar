#include "..\..\shared.hpp"
// The path you follow, in words.
private _record = LODESTAR_records getOrDefault [LODESTAR_route, []];
if (_record isEqualTo []) exitWith {"No flight path"};
format [["Path %1, %2", "Path %1, %2, back"] select LODESTAR_routeBack, (call LODESTAR_fnc_routes find LODESTAR_route) + 1, _record select REC_AUTHOR]
