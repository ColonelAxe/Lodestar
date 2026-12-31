#include "..\..\theme.hpp"
// A round moving map in the look of the game's own map: [display, layer, [left, top, width], metres from edge to edge, symbol size, is the tracker]
// The game only draws maps as rectangles. So this is five of them, one above the other, each as wide as the circle is there,
// and a ring that covers their stepped ends. They all draw the same things, so together they look like one.
params ["_display", "_layer", "_place", "_metres", "_symbol", ["_tracker", false]];
_place params ["_left", "_top", "_w"];
private _r = _w / 2;
private _maps = [
    // Top, bottom and half width, for a circle of size 1 around 0. Inside the ring is up to 0.84.
    // The game draws the first map of a display over everything else, also over the ring. So the first is a small one
    // in the middle, where that can't be seen: it shows the same as the map under it.
    [-0.1, 0.1, 0.1],
    [-0.5385, 0.5385, 0.84], [-0.7616, -0.53, 0.6447], [0.53, 0.7616, 0.6447], [-0.845, -0.753, 0.3544], [0.753, 0.845, 0.3544]
] apply {
    _x params ["_from", "_to", "_half"];
    private _map = [_display, _layer, [_left + _r * (1 - _half), _top + _r * (1 + _from), 2 * _half * _r, (_to - _from) * _r], true, true] call LODESTAR_fnc_newMap;
    _map setVariable ["LODESTAR_showMe", true];
    _map setVariable ["LODESTAR_tracker", _tracker];
    _map setVariable ["LODESTAR_symbolSize", _symbol];
    // How much of the height it shows, and how far its middle lies from yours.
    _map setVariable ["LODESTAR_share", [(_to - _from) / 2, -(_from + _to) / 4]];
    _map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
    _map
};
[_maps, _metres, true] call LODESTAR_fnc_roundView;
private _ring = [_display, _layer, "LODESTAR_Picture", [_left, _top, _w, _w]] call LODESTAR_fnc_create;
_ring ctrlSetText UI(dial);
[_display, _layer, [_left + _r - 3, _top - 0.1, 6, 2.2], "N", 1.9, [GOLD,1], "CENTER", true] call LODESTAR_fnc_text;
_maps
