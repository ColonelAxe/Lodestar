// What this person does in their vehicle: "PILOT" (or driver, copilot), "CREW" (an own station) or "" (on foot, passenger).
params ["_unit"];
private _vehicle = objectParent _unit;
if (isNull _vehicle) exitWith {""};
if (driver _vehicle == _unit) exitWith {"PILOT"};
private _crew = fullCrew _vehicle;
private _index = _crew findIf {_x select 0 == _unit};
if (_index < 0) exitWith {""};
(_crew select _index) params ["", "_role", "", "_turret", ["_person", false]];
if (_person || {toLowerANSI _role == "cargo"}) exitWith {""};
if (_turret isNotEqualTo [] && {getNumber (([_vehicle, _turret] call BIS_fnc_turretConfig) >> "isCopilot") == 1}) exitWith {"PILOT"};
"CREW"
