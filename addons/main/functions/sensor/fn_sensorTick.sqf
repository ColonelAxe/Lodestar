// Server only, every two seconds: what moves near a sensor? Whoever crawls or stands still is not felt.
if (LODESTAR_sensors isEqualTo []) exitWith {};
private _there = LODESTAR_sensors select {!isNull (_x select 0)};
if (count _there != count LODESTAR_sensors) then {
    LODESTAR_sensors = _there;
    publicVariable "LODESTAR_sensors";
};
private _range = missionNamespace getVariable ["LODESTAR_sensorRange", 50];
{
    _x params ["_object", "_side"];
    if (diag_tickTime < _object getVariable ["LODESTAR_quietUntil", -1]) then {continue};
    private _people = 0;
    private _vehicles = 0;
    {
        private _theirs = side group ((crew _x) param [0, _x]);
        if (alive _x && {_theirs in [west, east, independent, civilian]} && {_theirs != _side} && {_side getFriend _theirs < 0.6} && {vectorMagnitude velocity _x > 0.9}) then {
            if (_x isKindOf "CAManBase") then {_people = _people + 1} else {_vehicles = _vehicles + 1};
        };
    } forEach ((getPosATL _object) nearEntities [["CAManBase", "LandVehicle", "Air", "Ship"], _range]);
    if (_people + _vehicles > 0) then {
        _object setVariable ["LODESTAR_quietUntil", diag_tickTime + 20];
        [_x, _people, _vehicles] call LODESTAR_fnc_sensorAlert;
    };
} forEach LODESTAR_sensors;
