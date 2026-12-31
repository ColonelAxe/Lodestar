// The next point in one line: "Point 2 of 5, 3.2 km, 087°, 1:20"
if (LODESTAR_nav isEqualTo []) exitWith {""};
LODESTAR_nav params ["", "_point", "_count", "_distance", "_bearing", "_seconds"];
private _far = if (_distance < 1000) then {format ["%1 m", round (_distance / 10) * 10]} else {format ["%1 km", (_distance / 1000) toFixed 1]};
private _parts = [format ["Point %1 of %2", _point, _count], _far, ([_bearing] call LODESTAR_fnc_degrees) + "°"];
if (_seconds >= 0 && {_seconds < 5999}) then {
    private _rest = floor _seconds % 60;
    _parts pushBack format ["%1:%2%3", floor (_seconds / 60), ["", "0"] select (_rest < 10), _rest];
};
_parts joinString ", "
