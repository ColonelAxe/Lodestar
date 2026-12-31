// [item] to put that one down.
// Puts your tablet, or else your wrist terminal, down where you look: on a table, a crate or the ground.
params [["_item", ""]];
private _kind = ([["LODESTAR_Tablet", "LODESTAR_Handheld"], [_item]] select (_item != "")) select {_x in items player};
if (_kind isEqualTo []) exitWith {hint (["You carry no tablet or wrist terminal.", "You carry no motion sensor."] select (_item == "LODESTAR_Sensor"))};
if (!isNull objectParent player) exitWith {hint "Get out first."};
private _eye = eyePos player;
private _look = getCameraViewDirection player;
private _down = {
    // First thing under this point.
    lineIntersectsSurfaces [_this, _this vectorAdd [0, 0, -3], player, objNull, true, 1, "GEOM", "FIRE"]
};
private _hits = lineIntersectsSurfaces [_eye, _eye vectorAdd (_look vectorMultiply 2.5), player, objNull, true, 1, "GEOM", "FIRE"];
// A wall, or nothing in reach: then just in front of it.
if (_hits isEqualTo [] || {(_hits select 0 select 1) select 2 < 0.8}) then {
    private _flat = vectorNormalized [_look select 0, _look select 1, 0];
    private _reach = if (_hits isEqualTo []) then {1} else {0.3 max ((_eye distance2D (_hits select 0 select 0)) - 0.25) min 1};
    _hits = (_eye vectorAdd (_flat vectorMultiply _reach)) call _down;
};
if (_hits isEqualTo [] || {(_hits select 0 select 1) select 2 < 0.8}) exitWith {hint "There is no flat place for it here."};
(_hits select 0) params ["_place", "_up", "_on", "_parent"];
if (_on isKindOf "AllVehicles" || {_parent isKindOf "AllVehicles"}) exitWith {hint "Not on a vehicle or a person."};
[player, "PUT", _kind select 0, objNull, _place, _look, _up] remoteExecCall ["LODESTAR_fnc_moveItem", 2];
