#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// The tapes that play now, on a map, and recorders of your own side that still wait: [map, symbol size, shadow]
params ["_map", "_size", "_shadow"];
if (missionNamespace getVariable ["LODESTAR_boxMarks", true]) then {
    {
        _x params ["", "_object", "_name", "_side"];
        if (_side == side group player && {!isNull _object}) then {
            _map drawIcon [UI(diamond), [1,0.5,0.15,1], getPosVisual _object, _size * 0.55, _size * 0.55, 0, format ["Recorder, %1", _name], _shadow, 0.045, FONT_TEXT, "right"];
        };
    } forEach (missionNamespace getVariable ["LODESTAR_boxes", []]);
};
private _playing = (missionNamespace getVariable ["LODESTAR_replays", []]) apply {[_x select 1, _x select 2]};
// The one you play for yourself goes away after two minutes.
if (LODESTAR_tapeShown select 0 >= 0 && {CBA_missionTime - (LODESTAR_tapeShown select 1) < 120} && {_playing findIf {_x select 0 == LODESTAR_tapeShown select 0} < 0}) then {_playing pushBack LODESTAR_tapeShown};
{
    _x params ["_id", "_start"];
    private _record = LODESTAR_records getOrDefault [_id, []];
    if (_record isEqualTo []) then {continue};
    (_record select REC_DATA) params ["_name", "", "_samples", "_seen"];
    private _now = [_samples, _start] call LODESTAR_fnc_tapeNow;
    ([_samples, _now] call LODESTAR_fnc_tapeAt) params ["_x0", "_y0", "_direction"];
    private _from = [];
    private _before = 10;
    {
        _x params ["_second", "_east", "_north", "", "_left"];
        private _to = [_east, _north, 0];
        if (_from isNotEqualTo []) then {_map drawLine [_from, _to, if (_second > _now) then {[GOLD,0.35]} else {[[GOLD,1], [HOSTILE,1]] select (_left < _before)}, 4]};
        _from = _to;
        _before = _left;
    } forEach _samples;
    {
        _x params ["_second", "_type", "_east", "_north"];
        if (_second <= _now) then {
            _map drawIcon [format ["\x\lodestar\addons\main\ui\hostile_%1_ca.paa", _type], [1,1,1,1], [_east, _north, 0], _size * 0.8, _size * 0.8, 0];
        };
    } forEach _seen;
    if (_now >= 0) then {
        _map drawIcon [UI(diamond), [HOSTILE,1], [_x0, _y0, 0], _size * 0.8, _size * 0.8, 0, format ["%1 fell here", _name], _shadow, 0.052, FONT_TEXT, "right"];
    } else {
        _map drawIcon [UI(arrow), [GOLD,1], [_x0, _y0, 0], 28, 28, _direction, format ["%1, %2 before", _name, [-_now] call LODESTAR_fnc_clock], _shadow, 0.052, FONT_TEXT, "right"];
    };
} forEach _playing;
