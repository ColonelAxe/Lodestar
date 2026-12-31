#include "..\..\shared.hpp"
// The game can't send a real picture to other players. So a photo is the exact view (place, direction, zoom) with the names of
// what stood where. Everyone who opens it looks from there, with those names on it.
if (!alive player || {[player] call LODESTAR_fnc_deviceKind == ""} || {cameraOn != vehicle player}) exitWith {};
private _from = AGLToASL positionCameraToWorld [0, 0, 0];
private _direction = _from vectorFromTo AGLToASL positionCameraToWorld [0, 0, 1];
private _far = _from vectorAdd (_direction vectorMultiply 4000);
private _hits = lineIntersectsSurfaces [_from, _far, player, vehicle player, true, 1, "GEOM", "FIRE"];
private _place = if (_hits isEqualTo []) then {_from vectorAdd (_direction vectorMultiply 300)} else {_hits select 0 select 0};

// Who and what is in view, nearest first.
private _seen = [];
private _guess = "unknown";
private _own = vehicle player;
private _near = (ASLToAGL _from) nearEntities [["CAManBase", "LandVehicle", "Air", "Ship", "StaticWeapon"], 1500];
{
    if (count _seen >= MAX_SEEN) then {break};
    private _thing = _x;
    if (_thing == _own || {_thing == player} || {isObjectHidden _thing} || {_thing getVariable ["LODESTAR_hologram", false]}) then {continue};
    private _middle = _thing modelToWorldVisualWorld (_thing selectionPosition "spine3");
    private _screen = worldToScreen ASLToAGL _middle;
    if (_screen isEqualTo []) then {continue};
    // The picture is 16 by 9 and as tall as the screen.
    private _across = 0.5 + ((_screen select 0) - 0.5) / (safeZoneH * 4 / 3);
    private _down = ((_screen select 1) - safeZoneY) / safeZoneH;
    if (_across < 0.02 || {_across > 0.98} || {_down < 0.02} || {_down > 0.98}) then {continue};
    if ([_own, "VIEW", _thing] checkVisibility [_from, _middle] < 0.2) then {continue};
    private _name = if (_thing isKindOf "CAManBase") then {["Dead", ["Person", "Soldier"] select (primaryWeapon _thing != "")] select alive _thing} else {getText (configOf _thing >> "displayName")};
    if (!alive _thing && {!(_thing isKindOf "CAManBase")}) then {_name = format ["%1, wreck", _name]};
    if (_guess == "unknown" && {alive _thing} && {side _thing != side group player}) then {
        _guess = switch (true) do {
            case (_thing isKindOf "CAManBase"): {"infantry"};
            case (_thing isKindOf "Air"): {"air"};
            case (_thing isKindOf "Tank"): {"armour"};
            case (_thing isKindOf "StaticWeapon"): {"static"};
            default {"vehicle"};
        };
    };
    _seen pushBack [_name select [0, 30], _across, _down, round (_from distance _middle)];
} forEach ([_near, [], {_x distance ASLToAGL _from}, "ASCEND"] call BIS_fnc_sortBy);

LODESTAR_photoCount = LODESTAR_photoCount + 1;
private _photo = [_place select [0, 2], _from, _direction, 0.02 max getObjectFOV player min 1.2, (currentVisionMode player) max 0 min 2, _seen, ""];
LODESTAR_photos pushBack [format ["N%1", LODESTAR_photoCount], _photo, [dayTime, "HH:MM"] call BIS_fnc_timeToString, _guess];
if (count LODESTAR_photos > 12) then {LODESTAR_photos deleteAt 0};
playSound "LODESTAR_click";
["Photo taken", format ["Grid %1. Send it from Photos.", mapGridPosition _place], "photo"] call LODESTAR_fnc_toast;
