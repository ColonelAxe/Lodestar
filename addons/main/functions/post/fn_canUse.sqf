#include "..\..\shared.hpp"
// Returns "" when the unit may control this post, otherwise the reason in plain words.
params ["_unit", "_post"];

private _side = _post select POST_SIDE;
if (!alive _unit) exitWith {"You can't use this now."};
if (_side != sideUnknown && {side group _unit != _side}) exitWith {"This command post belongs to another side."};
if ((_post select POST_OBJECTS) findIf {alive _x && {_unit distance _x <= USE_DISTANCE}} < 0) exitWith {"Walk up to it to use it."};
""
