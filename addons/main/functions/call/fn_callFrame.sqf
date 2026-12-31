#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Every frame: moves the holograms like the callers move, with rings of light around them.
if ((missionNamespace getVariable ["LODESTAR_calls", []]) isEqualTo []) exitWith {};
{
    _x params ["_id", "_who", "_place", "_heading", "_side"];
    private _ground = ASLToAGL _place;
    if (player distance _ground > 70) then {continue};
    if (_side != sideUnknown && {_side != side group player} && {player distance _ground > 30}) then {continue};
    private _entry = LODESTAR_holoMen getOrDefault [_id, []];
    if (_entry isEqualTo []) then {
        _entry = ([_who, _place] call LODESTAR_fnc_callMan) + [diag_tickTime, _place, "", [0, 0, 0], diag_tickTime + 5];
        LODESTAR_holoMen set [_id, _entry];
        playSound3D ["x\lodestar\addons\main\sounds\call_on.wav", objNull, false, _place, 2, 1, 40, 0, true];
    };
    // They walked on and it stands somewhere else now: build it up again there.
    if (_entry select 4 isNotEqualTo _place) then {
        _entry set [3, diag_tickTime];
        _entry set [4, _place];
        _entry set [6, [0, 0, 0]];
    };
    _entry params ["_anchor", "_man", "_light", "_since", "", "_animation", "_now", "_flicker"];
    private _age = diag_tickTime - _since;
    (_who getVariable ["LODESTAR_pose", []]) params [["_wanted", ""], ["_turn", 0], ["_right", 0], ["_ahead", 0]];

    // Glide to where the caller is, so ten updates a second look smooth.
    private _share = 1 min (diag_deltaTime * 9);
    _now params ["_turnNow", "_rightNow", "_aheadNow"];
    _turnNow = _turnNow + (((_turn - _turnNow + 540) % 360 + 360) % 360 - 180) * _share;
    _rightNow = _rightNow + (_right - _rightNow) * _share;
    _aheadNow = _aheadNow + (_ahead - _aheadNow) * _share;
    _entry set [6, [_turnNow, _rightNow, _aheadNow]];
    private _spot = _place vectorAdd [_rightNow * cos _heading + _aheadNow * sin _heading, _aheadNow * cos _heading - _rightNow * sin _heading, 0];
    _anchor setPosASL _spot;
    _anchor setDir (_heading + _turnNow);
    if (!isNull _man) then {
        if (_wanted != "" && {_wanted != _animation}) then {
            _entry set [5, _wanted];
            _man switchMove ([_wanted] call LODESTAR_fnc_callMove);
        };
        // Builds up for a second, and flickers now and then.
        private _hidden = _age < 0.9 || {diag_tickTime > _flicker && {diag_tickTime < _flicker + 0.07}};
        if (diag_tickTime > _flicker + 0.07) then {_entry set [7, diag_tickTime + 3 + random 6]};
        if (isObjectHidden _man isNotEqualTo _hidden) then {_man hideObject _hidden};
    };

    // The light: a ring on the floor, three that rise, and thin beams while it builds up.
    private _foot = ASLToAGL _spot;
    private _ring = {
        params ["_height", "_round", "_strong"];
        private _points = [];
        for "_i" from 0 to 16 do {_points pushBack (_foot vectorAdd [_round * sin (_i * 22.5), _round * cos (_i * 22.5), _height])};
        for "_i" from 0 to 15 do {drawLine3D [_points select _i, _points select (_i + 1), [PROJECTED,_strong], 3]};
    };
    [0.03, 0.62, 0.9] call _ring;
    [0.03, 0.5, 0.5] call _ring;
    private _speed = [0.35, 1.6] select (_age < 1.2);
    for "_i" from 0 to 2 do {
        private _part = (_age * _speed + _i / 3) % 1;
        [0.05 + 1.85 * _part, 0.45, 0.55 * (1 - _part)] call _ring;
    };
    if (_age < 1.2) then {
        for "_i" from 0 to 7 do {
            private _edge = _foot vectorAdd [0.5 * sin (_i * 45), 0.5 * cos (_i * 45), 0];
            drawLine3D [_edge, _edge vectorAdd [0, 0, 2 * (_age / 1.2)], [PROJECTED,0.7], 3];
        };
    };
    drawIcon3D ["", [PROJECTED,0.95], _foot vectorAdd [0, 0, 2.15], 0, 0, 0, [_who] call LODESTAR_fnc_callsign, 2, 0.032, FONT_TITLE, "center"];
} forEach call LODESTAR_fnc_callHolos;
