#include "..\..\shared.hpp"
// The campaign that runs for a side, or []: [side]. Without a side: the player's.
params ["_side"];
if (isNil "_side") then {_side = side group player};
private _number = ([west, east, independent, civilian] find _side) + 1;
private _wars = missionNamespace getVariable ["LODESTAR_wars", []];
private _index = _wars findIf {_x select WAR_ON && {_x select WAR_SIDE == _number}};
if (_index < 0) then {[]} else {_wars select _index}
