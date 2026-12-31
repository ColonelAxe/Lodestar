// Kit, server only: what happens. Things that will appear are hidden until then.
params [["_logic", objNull, [objNull]], ["_units", [], [[]]]];
if (!isServer || {isNull _logic} || {_logic getVariable ["LODESTAR_then", 0] != 10}) exitWith {};
private _all = _units + synchronizedObjects _logic;
{
    if !(_x isKindOf "Logic") then {
        {
            _x hideObjectGlobal true;
            _x enableSimulationGlobal false;
        } forEach ([[_x] + crew _x, units group _x select {!isPlayer _x}] select (_x isKindOf "CAManBase"));
    };
} forEach (_all arrayIntersect _all);
