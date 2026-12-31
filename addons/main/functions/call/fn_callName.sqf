#include "..\..\shared.hpp"
// Who or what is called: a command post's number or a player. Gives the name.
params ["_target"];
if (_target isEqualType objNull) exitWith {[_target] call LODESTAR_fnc_callsign};
(LODESTAR_posts param [_target, ["", "a command post"]]) select POST_NAME
