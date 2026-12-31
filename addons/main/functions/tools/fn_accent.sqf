#include "..\..\theme.hpp"
// The colour of outlines and pictures now. Blue, or the colour of the threat level: [colour without a threat]
params [["_calm", [OUTLINE,1]]];
private _level = [] call LODESTAR_fnc_threat;
if (_level == 0) exitWith {_calm};
([_level] call LODESTAR_fnc_threatLook) select 1
