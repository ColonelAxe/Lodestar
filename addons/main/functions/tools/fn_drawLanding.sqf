#include "..\..\theme.hpp"
// Every frame, for a pilot: a ring on the ground, what stands in the way, and the wind.
if (LODESTAR_zone isEqualTo [] || {!LODESTAR_flightOn} || {!(missionNamespace getVariable ["LODESTAR_allowWorld", true])}) exitWith {};
LODESTAR_zone params ["_place", "_round", "_check", "", "_ring"];
_check params ["_verdict", "", "_things"];
private _far = player distance2D _place;
private _colour = [[GOOD,1], [GOLD,1], [HOSTILE,1]] select _verdict;
drawIcon3D [UI(mark_landing), _colour, [_place select 0, _place select 1, 1], 1.1, 1.1, 0, if (_far < 1000) then {format ["%1 m", round (_far / 10) * 10]} else {format ["%1 km", (_far / 1000) toFixed 1]}, 2, 0.034, FONT_TITLE, "right"];
if (_far > 1500) exitWith {};
{drawLine3D [_x, _ring select ((_forEachIndex + 1) % count _ring), _colour, 6]} forEach _ring;
{
    _x params ["", "_name", "_tall", "_spot"];
    drawIcon3D [UI(diamond), [HOSTILE,1], [_spot select 0, _spot select 1, _tall], 0.5, 0.5, 0, ["", _name] select (_far < 400 && {_forEachIndex < 4}), 2, 0.028, FONT_TEXT, "right"];
} forEach (_things select [0, 12]);
// An arrow over the zone, the way the wind blows.
private _speed = vectorMagnitude wind;
if (_speed >= 1) then {
    private _way = (wind select 0) atan2 (wind select 1);
    private _from = _place getPos [_round * 0.8, _way + 180];
    private _to = _place getPos [_round * 0.8, _way];
    {_x set [2, 1.5]} forEach [_from, _to];
    drawLine3D [_from, _to, [ICE,1], 5];
    {
        private _wing = _to getPos [_round * 0.35, _way + 180 + _x];
        _wing set [2, 1.5];
        drawLine3D [_to, _wing, [ICE,1], 5];
    } forEach [-30, 30];
};
