// Server only. A motion sensor starts watching: [object, side, group that placed it]
if (!isServer) exitWith {};
params ["_object", "_side", ["_group", grpNull]];
if (isNil "LODESTAR_sensors") then {LODESTAR_sensors = []};
if (LODESTAR_sensors findIf {_x select 0 == _object} >= 0) exitWith {};
LODESTAR_sensorCount = (missionNamespace getVariable ["LODESTAR_sensorCount", 0]) + 1;
LODESTAR_sensors pushBack [_object, _side, format ["Sensor %1", LODESTAR_sensorCount], _group];
publicVariable "LODESTAR_sensors";
