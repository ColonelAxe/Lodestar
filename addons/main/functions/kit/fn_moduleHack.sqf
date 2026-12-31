// Kit, server only: a thing that can be hacked.
params [["_logic", objNull, [objNull]], ["_units", [], [[]]]];
if (!isServer || {isNull _logic}) exitWith {};
private _all = _units + synchronizedObjects _logic;
{
    if (!(_x isKindOf "Logic") && {!(_x isKindOf "CAManBase")}) then {
        [
            _x, _logic getVariable ["LODESTAR_hackText", "Hack the terminal"], _logic getVariable ["LODESTAR_hackSeconds", 8],
            _logic getVariable ["LODESTAR_hackSide", 0], _logic getVariable ["LODESTAR_hackDevice", 0] == 1, _logic
        ] call LODESTAR_fnc_kitAddHack;
    };
} forEach (_all arrayIntersect _all);
