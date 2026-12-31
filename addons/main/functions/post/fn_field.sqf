#include "..\..\shared.hpp"
// One field of a screen: [screen, number]. Field 0 is the screen itself. [] when it does not exist.
params ["_screen", ["_number", 0]];
if (_number == 0) exitWith {_screen};
(_screen param [SCR_FIELDS, []]) param [_number - 1, []]
