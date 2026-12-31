#include "..\..\shared.hpp"
// Where a hologram can stand: beside the 3D table, else in front of you. [post] gives [place ASL, heading]. It faces you. Without a post: [].
params ["_post"];
private _tables = (_post param [POST_SCREENS, []]) select {_x select SCR_SURFACE == TABLE_SURFACE && {!isNull (_x select SCR_OBJECT)} && {player distance (_x select SCR_OBJECT) < 8}};
private _tries = [];
if (_tables isNotEqualTo []) then {
    private _screen = _tables select 0;
    private _middle = getPosASL (_screen select SCR_OBJECT);
    private _far = (_screen select SCR_SIZE) * 0.7 + 0.8;
    // Opposite you first, then around the table.
    private _away = player getDir (_screen select SCR_OBJECT);
    {_tries pushBack (_middle vectorAdd [_far * sin (_away + _x), _far * cos (_away + _x), 0])} forEach [0, 40, -40, 80, -80, 120, -120];
};
{_tries pushBack ((getPosASL player) vectorAdd [2 * sin (getDir player + _x), 2 * cos (getDir player + _x), 0])} forEach [0, 45, -45, 90, -90, 180];
private _found = [];
{
    private _try = _x;
    _try set [2, getPosASL player select 2];
    private _floor = lineIntersectsSurfaces [_try vectorAdd [0, 0, 1.2], _try vectorAdd [0, 0, -1.5], player, objNull, true, 1, "GEOM", "FIRE"];
    if (_floor isEqualTo []) then {continue};
    _try = _floor select 0 select 0;
    // Room for a person: nothing at the height of the chest, and nobody standing there.
    private _chest = _try vectorAdd [0, 0, 1.1];
    private _blocked = [[0.4, 0, 0], [0, 0.4, 0]] findIf {(lineIntersectsSurfaces [_chest vectorDiff _x, _chest vectorAdd _x, player, objNull, true, 1, "GEOM", "FIRE"]) isNotEqualTo []} >= 0;
    private _step = abs ((_try select 2) - (getPosASL player select 2));
    if (!_blocked && {_step < 0.6} && {((ASLToAGL _try) nearEntities [["CAManBase"], 0.7]) isEqualTo []}) exitWith {_found = _try};
} forEach _tries;
if (_found isEqualTo []) then {_found = (getPosASL player) vectorAdd [1.5 * sin getDir player, 1.5 * cos getDir player, 0]};
[_found, _found getDir player]
