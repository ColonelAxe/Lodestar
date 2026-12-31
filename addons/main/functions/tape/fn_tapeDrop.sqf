#include "..\..\shared.hpp"
// Server only. The recorder lies on the ground by itself: [box, place ATL]
params ["_box", "_place"];
private _prop = createVehicle ["LODESTAR_PropRecorder", _place, [], 0, "CAN_COLLIDE"];
_box set [BOX_OBJECT, _prop];
_box set [BOX_HOLDER, objNull];
{_x addCuratorEditableObjects [[_prop], false]} forEach allCurators;
