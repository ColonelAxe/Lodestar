#include "..\..\shared.hpp"
// Is this unit at the command post, close enough to answer a call? [unit, post]
params ["_unit", "_post"];
alive _unit
    && {_post select POST_NAME != ""}
    && {_post select POST_SIDE in [sideUnknown, side group _unit]}
    && {(_post select POST_OBJECTS) findIf {alive _x && {_unit distance _x < CALL_DISTANCE}} >= 0}
