// Server only. A start of the kit happened: its Then modules follow. [module]
params ["_when"];
_when setVariable ["LODESTAR_happened", true];
{
    private _then = _x;
    if (typeOf _then != "LODESTAR_ModuleThen") then {continue};
    private _starts = (synchronizedObjects _then) select {typeOf _x in ["LODESTAR_ModuleHack", "LODESTAR_ModuleWhen"]};
    if (_then getVariable ["LODESTAR_thenAll", 0] == 1 && {_starts findIf {!(_x getVariable ["LODESTAR_happened", false])} >= 0}) then {continue};
    // Twice only when the start itself comes back.
    if (_then getVariable ["LODESTAR_did", false] && {_when getVariable ["LODESTAR_whenRepeat", 0] == 0}) then {continue};
    _then setVariable ["LODESTAR_did", true];
    [{
        params ["_then"];
        if (isNull _then) exitWith {};
        [
            _then getVariable ["LODESTAR_then", 0], _then getVariable ["LODESTAR_thenText", ""], _then getVariable ["LODESTAR_thenNumber", 30],
            _then getVariable ["LODESTAR_thenSide", 0], getPosATL _then, (synchronizedObjects _then) select {!(_x isKindOf "Logic")}
        ] call LODESTAR_fnc_kitDo;
    }, [_then], 0 max (_then getVariable ["LODESTAR_thenDelay", 0])] call CBA_fnc_waitAndExecute;
} forEach synchronizedObjects _when;
