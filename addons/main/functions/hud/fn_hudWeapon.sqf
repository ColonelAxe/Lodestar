#include "..\..\theme.hpp"
// Weapon panel: twice a second, and at once when the rounds in the weapon change.
private _display = uiNamespace getVariable ["LODESTAR_hud", displayNull];
if (isNull _display) exitWith {};
private _parts = _display getVariable "LODESTAR_parts";
(_parts get "weapon") params ["_name", "_count", "_spare", "_mode", "_throw", "_marks"];
(weaponState player) params ["_weapon", "_muzzle", "_fire", "_magazine", "_rounds", ["_cycle", 0], ["_reload", 0]];

private _throwable = currentThrowable player;
private _kind = _throwable param [0, ""];
private _left = {_x == _kind} count magazines player;
private _kindName = getText (configFile >> "CfgMagazines" >> _kind >> "displayNameShort");
private _picture = _parts getOrDefault ["weaponPicture", controlNull]; // only in the thin line style
private _lines = !isNull _picture;
if (_lines) then {
    _throw ctrlSetText str _left;
    (_parts get "throwName") ctrlSetText (["No grenades", _kindName] select (_kind != ""));
} else {
    _throw ctrlSetText (if (_kind == "") then {"No grenades"} else {format ["%1 x%2", _kindName, _left]});
};
private _stance = switch (stance player) do {case "CROUCH": {"Crouched"}; case "PRONE": {"Prone"}; default {"Standing"}};

if (_weapon == "") exitWith {
    _name ctrlSetText "No weapon";
    _count ctrlSetText "";
    _spare ctrlSetText "";
    _mode ctrlSetText _stance;
    if (_lines) then {
        _picture ctrlSetText "";
        [_display, 0, 0, [PALE,1]] call LODESTAR_fnc_roundMarks;
    } else {
        {_x ctrlSetTextColor [SCREEN,0.55]} forEach _marks;
    };
};
private _config = configFile >> "CfgWeapons" >> _weapon;
private _second = _muzzle != _weapon && {isClass (_config >> _muzzle)};
private _full = (getNumber (configFile >> "CfgMagazines" >> _magazine >> "count")) max _rounds max 1;
private _usable = compatibleMagazines [_weapon, ["this", _muzzle] select _second] apply {toLowerANSI _x};
private _spares = {_x select 1 > 0 && {toLowerANSI (_x select 0) in _usable}} count magazinesAmmo player;
private _part = _rounds / _full;
private _colour = switch (true) do {
    case (_part > 0.3): {[[ICE,1], [PALE,1]] select _lines};
    case (_part > 0): {[GOLD,1]};
    default {[HOSTILE,1]};
};
_name ctrlSetText getText ([_config, _config >> _muzzle] select _second >> "displayName");
_count ctrlSetText (if (_magazine == "") then {"0"} else {str _rounds});
_count ctrlSetTextColor _colour;
_spare ctrlSetText (switch (true) do {
    case (_reload > 0): {"Reloading"};
    case (_spares == 0): {"Last magazine"};
    default {format [["%1 magazines", "%1 magazine"] select (_spares == 1), _spares]};
});
_spare ctrlSetTextColor ([[ICE,1], [GOLD,1]] select (_spares == 0));
private _fireName = getText ([_config >> _fire, _config >> _muzzle >> _fire] select _second >> "displayName");
private _zero = currentZeroing player;
_mode ctrlSetText (([_fireName, ["", format ["%1 m", _zero]] select (_zero > 0), _stance] select {_x != ""}) joinString ", ");
if (_lines) exitWith {
    // The weapon's own picture, so weapons of other mods show too.
    private _file = getText (_config >> "picture");
    if (ctrlText _picture != _file) then {_picture ctrlSetText _file};
    [_display, _rounds, [_full, 0] select (_magazine == ""), _colour] call LODESTAR_fnc_roundMarks;
};
private _lit = ceil (_part * count _marks - 0.01);
{_x ctrlSetTextColor ([[SCREEN,0.55], _colour] select (_forEachIndex < _lit))} forEach _marks;
