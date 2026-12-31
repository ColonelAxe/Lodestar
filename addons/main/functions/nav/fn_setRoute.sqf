// Follow a flight path: [its number, or -1 for none, backwards]
params ["_id", ["_back", false]];
LODESTAR_route = _id;
LODESTAR_routeAt = 0;
LODESTAR_routeBack = _back;
call LODESTAR_fnc_navigate;
