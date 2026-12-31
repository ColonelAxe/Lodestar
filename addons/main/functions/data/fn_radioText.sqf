#include "..\..\shared.hpp"
// Your radios as lines of text, for a command post screen.
private _lines = [];
{
    _lines pushBack (_x call LODESTAR_fnc_radioLine);
    private _others = (_x select 2) select {_x select 2 != "ACTIVE"} apply {format ["%1: %2", _x select 0, _x select 1]};
    for "_i" from 0 to (count _others - 1) step 4 do {_lines pushBack ("     " + ((_others select [_i, 4]) joinString "    "))};
} forEach (call LODESTAR_fnc_radios);
if (_lines isEqualTo []) then {_lines = [["You carry no radio.", "TFAR only runs in multiplayer."] select (!isNil "TFAR_fnc_radiosList" && {!isMultiplayer})]};
_lines joinString toString [10]
