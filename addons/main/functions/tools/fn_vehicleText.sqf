// Every vehicle in one line, for a command post screen.
private _lines = ((call LODESTAR_fnc_fleet) select [0, 14]) apply {
    ([_x] call LODESTAR_fnc_vehicleState) params ["_name", "_fuel", "_hull", "_ammo", "", "_state"];
    if (!alive _x) then {format ["%1:  destroyed", _name]} else {
        format ["%1:  fuel %2%5, hull %3%5%4%6", _name, round (_fuel * 100), round (_hull * 100), if (_ammo < 0) then {""} else {format [", ammo %1%2", round (_ammo * 100), "%"]}, "%", ["  " + _state, ""] select (_state in ["Ready", "Empty"])]
    }
};
if (_lines isEqualTo []) then {_lines = ["No vehicles."]};
_lines joinString toString [10]
