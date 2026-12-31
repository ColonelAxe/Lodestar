#include "..\..\theme.hpp"
// How a vehicle is doing: [name, fuel, hull, ammo or -1, people inside, state, colour, broken parts, weapons]
// Fuel, hull and ammo from 0 to 1. Weapons: [[name, rounds left, rounds when full], ...]
params ["_vehicle"];
private _crew = crew _vehicle select {alive _x};
private _config = configOf _vehicle;
private _name = getText (_config >> "displayName");
if (_crew isNotEqualTo []) then {_name = format ["%1, %2", groupId group (_crew select 0), _name]};
if (!alive _vehicle) exitWith {[_name, 0, 0, -1, 0, "Destroyed", [HOSTILE,1], [], []]};

private _fuel = fuel _vehicle;
private _hull = 1 - damage _vehicle;

private _broken = [];
private _wheels = 0;
(getAllHitPointsDamage _vehicle) params [["_points", []], "", ["_damage", []]];
{
    if (_damage param [_forEachIndex, 0] >= 0.6) then {
        private _point = toLowerANSI _x;
        switch (true) do {
            case ("wheel" in _point): {_wheels = _wheels + 1};
            case ("track" in _point): {_broken pushBackUnique "Track"};
            case ("rotor" in _point): {_broken pushBackUnique "Rotor"};
            case ("engine" in _point): {_broken pushBackUnique "Engine"};
            case ("fuel" in _point): {_broken pushBackUnique "Fuel tank"};
            case ("avionics" in _point): {_broken pushBackUnique "Avionics"};
            case ("turret" in _point || {"gun" in _point}): {_broken pushBackUnique "Gun"};
        };
    };
} forEach _points;
if (_wheels > 0) then {_broken pushBack (["1 wheel", format ["%1 wheels", _wheels]] select (_wheels > 1))};

// Rounds by kind of magazine. Smoke, flares and lasers don't count as ammo.
private _kinds = createHashMap;
{
    _x params ["_class", "", "_left"];
    private _magazine = configFile >> "CfgMagazines" >> _class;
    private _low = toLowerANSI _class;
    private _full = getNumber (_magazine >> "count");
    if (_full > 0 && {["laser", "smoke", "flare", "chaff", "horn", "fake"] findIf {_x in _low} < 0}) then {
        private _row = _kinds getOrDefault [_class, [[getText (_magazine >> "displayName"), _class] select (getText (_magazine >> "displayName") == ""), 0, 0], true];
        _row set [1, (_row select 1) + _left];
        _row set [2, (_row select 2) + _full];
    };
} forEach magazinesAllTurrets _vehicle;
private _weapons = values _kinds;
private _ammo = -1;
if (_weapons isNotEqualTo []) then {
    _ammo = 0;
    {_ammo = _ammo + (_x select 1) / (_x select 2) / count _weapons} forEach _weapons;
};

(switch (true) do {
    case (!canMove _vehicle && {_fuel > 0}): {["Can't move", [HOSTILE,1]]};
    case (_fuel <= 0.01): {["No fuel", [HOSTILE,1]]};
    case (_hull < 0.5): {["Badly damaged", [HOSTILE,1]]};
    case (_hull < 0.8 || {_broken isNotEqualTo []}): {["Damaged", [GOLD,1]]};
    case (_fuel < 0.25): {["Low fuel", [GOLD,1]]};
    case (_ammo >= 0 && {_ammo < 0.25}): {["Low ammo", [GOLD,1]]};
    case (_crew isEqualTo []): {["Empty", [ICE_DIM,1]]};
    default {["Ready", [ICE,1]]};
}) params ["_state", "_colour"];
[_name, _fuel, _hull, _ammo, count _crew, _state, _colour, _broken, _weapons]
