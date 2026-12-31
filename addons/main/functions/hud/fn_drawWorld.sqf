#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Every frame: names above the squad and markers for your orders. LODESTAR_world is filled by hudTick.
if (!(missionNamespace getVariable ["LODESTAR_hudOn", false]) || {!(["names"] call LODESTAR_fnc_pref)} || {!(missionNamespace getVariable ["LODESTAR_allowWorld", true])}) exitWith {};
private _eye = positionCameraToWorld [0, 0, 0];
if (LODESTAR_nav isNotEqualTo []) then {
    // The next point floats a little above the ground, the last one stands on it.
    LODESTAR_nav params ["_next", "_point", "_count"];
    private _place = [_next select 0, _next select 1, [2, 40] select (_point < _count && {vehicle player isKindOf "Air"})];
    drawIcon3D [UI(target), [GOLD,1], _place, 1.2, 1.2, 0, format ["%1, %2 km", _point, ((player distance2D _next) / 1000) toFixed 1], 2, 0.036, FONT_TITLE, "right"];
};
{
    if (alive _x && {_x != player} && {isNull objectParent _x}) then {
        private _distance = _eye distance _x;
        if (_distance < 60) then {
            private _head = (_x modelToWorldVisual (_x selectionPosition "head")) vectorAdd [0, 0, 0.45];
            private _alpha = 1 min ((60 - _distance) / 20);
            drawIcon3D [UI(chevron), [FRIENDLY,_alpha], _head, 0.35, 0.35, 0, format ["%1, %2 m", [_x] call LODESTAR_fnc_callsign, round _distance], 2, 0.03, FONT_TEXT, "center"];
        };
    };
} forEach units group player;
{
    _x params ["_position", "_text", "_colour"];
    drawIcon3D [UI(order), _colour, _position, 0.9, 0.9, 0, format ["%1, %2 m", _text, round ((_eye distance2D _position) / 10) * 10], 2, 0.034, FONT_TITLE, "right"];
} forEach LODESTAR_goals;
