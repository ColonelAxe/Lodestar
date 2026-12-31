#include "..\..\shared.hpp"
// Server only: finds the flat top of a holo table, so the terrain lies on it: [post id, screen number].
// Looks straight down on a raster. The height that is hit most often is the top.
#define RASTER 16
params ["_id", "_index"];
private _screen = (LODESTAR_posts param [_id, []]) param [POST_SCREENS, []] param [_index, []];
if (_screen isEqualTo [] || {isNull (_screen select SCR_OBJECT)}) exitWith {};
private _table = _screen select SCR_OBJECT;
(0 boundingBoxReal _table) params ["_low", "_high"];
private _heights = createHashMap;
for "_column" from 0 to RASTER do {
    for "_row" from 0 to RASTER do {
        private _x = (_low select 0) + ((_high select 0) - (_low select 0)) * _column / RASTER;
        private _y = (_low select 1) + ((_high select 1) - (_low select 1)) * _row / RASTER;
        private _hits = lineIntersectsSurfaces [_table modelToWorldWorld [_x, _y, (_high select 2) + 0.5], _table modelToWorldWorld [_x, _y, _low select 2], objNull, objNull, true, 3, "FIRE", "GEOM"];
        private _hit = _hits findIf {_x select 2 == _table};
        if (_hit >= 0) then {
            private _z = (_table worldToModel ASLToAGL (_hits select _hit select 0)) select 2;
            // The foot of the table is flat too, so only the upper part counts.
            if (_z > (_low select 2) + ((_high select 2) - (_low select 2)) * 0.4) then {
                (_heights getOrDefault [round (_z * 40), [], true]) pushBack [_x, _y, _z];
            };
        };
    };
};
private _top = [];
{if (count _y > count _top) then {_top = _y}} forEach _heights;
if (count _top < 12) exitWith {diag_log text format ["[Lodestar] No flat top found on %1.", typeOf _table]};
private _xs = _top apply {_x select 0};
private _ys = _top apply {_x select 1};
private _zs = _top apply {_x select 2};
private _wide = selectMax _xs - selectMin _xs;
private _deep = selectMax _ys - selectMin _ys;
private _middle = [(selectMax _xs + selectMin _xs) / 2, (selectMax _ys + selectMin _ys) / 2];
_screen set [SCR_OFFSET, _middle];
_screen set [SCR_SIZE, 0.4 max (0.94 * (_wide min _deep)) min 6];
_screen set [SCR_LIFT, ((_table modelToWorldWorld (_middle + [selectMax _zs])) select 2) - (getPosASL _table select 2)];
publicVariable "LODESTAR_posts";
diag_log text format ["[Lodestar] %1: top is %2 by %3 m, middle %4, height %5.", typeOf _table, _wide, _deep, _middle, selectMax _zs];
