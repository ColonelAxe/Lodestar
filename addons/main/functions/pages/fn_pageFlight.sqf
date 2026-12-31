#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// A large moving map with buttons down both sides. Data: follow, spot (the place being measured).
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
if !("follow" in _data) then {_data set ["follow", true]};
_data set ["name", [_display, "page", [40, 2, _w - 54, 4], "", 2.5, [GOLD,1], "RIGHT", true] call LODESTAR_fnc_text];

private _side = 14;
private _rect = [_side + 1, 8, _w - 2 * _side - 2, _h - 19];
private _map = [_display, "page", _rect] call LODESTAR_fnc_newMap;
_data set ["map", _map];
_map setVariable ["LODESTAR_showMe", true];
_map setVariable ["LODESTAR_hook", true];
_map setVariable ["LODESTAR_spot", _data getOrDefault ["spot", []]];
_map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
_map ctrlAddEventHandler ["MouseButtonDown", {
    params ["_map", "_button"];
    // Dragging the map lets go of your own position.
    if (_button == 1) then {
        private _data = (ctrlParent _map) getVariable "LODESTAR_data";
        _data set ["follow", false];
        [ctrlParent _map] call (_data get "buttons");
    };
}];
_map ctrlAddEventHandler ["MouseButtonClick", {
    params ["_map", "_button", "_xs", "_ys"];
    if (_button == 0 && {diag_tickTime - (_map getVariable ["LODESTAR_drew", -1]) > 0.3}) then {_map setVariable ["LODESTAR_spot", (_map ctrlMapScreenToWorld [_xs, _ys]) select [0, 2]]};
}];
[_map] call LODESTAR_fnc_mapEdit;
[_map, getPosVisual vehicle player, ["cockpitMetres"] call LODESTAR_fnc_pref, true] call LODESTAR_fnc_setMapView;
[_display, "corners", _rect] call LODESTAR_fnc_corners;
_data set ["next", [_display, "page", [2, _h - 10.6, _w - 4, 4], "", 3, [ICE,1], "CENTER", true] call LODESTAR_fnc_text];
_data set ["state", [_display, "page", [2, _h - 6.4, _w - 4, 4], "", 2.7, [ICE,1], "CENTER"] call LODESTAR_fnc_text];

_data set ["buttons", {
    params ["_display"];
    [_display, "buttons"] call LODESTAR_fnc_clear;
    private _data = _display getVariable "LODESTAR_data";
    (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
    private _any = LODESTAR_route >= 0;
    private _step = (_h - 19) / 6;
    {
        _x params ["_label", "_code", ["_style", "NORMAL"]];
        private _column = floor (_forEachIndex / 6);
        [_display, "buttons", [[2, _w - 14] select _column, 8 + (_forEachIndex % 6) * _step + (_step - 5.4) / 2, 12, 5.4], _label, {
            params ["_code", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            [_data get "map"] call _code;
            [_display] call (_data get "buttons");
            call LODESTAR_fnc_refreshDevice;
        }, _code, _style, "", 2.4] call LODESTAR_fnc_button;
    } forEach [
        ["Follow", {_data set ["follow", !(_data get "follow")]}, ["NORMAL", "ACTIVE"] select (_data get "follow")],
        ["Zoom in", {[-1] call LODESTAR_fnc_cockpitZoom}],
        ["Zoom out", {[1] call LODESTAR_fnc_cockpitZoom}],
        [["Arma map", "Holo map"] select (["armaMap"] call LODESTAR_fnc_pref), {
            params ["_map"];
            ["armaMap", !(["armaMap"] call LODESTAR_fnc_pref)] call LODESTAR_fnc_setPref;
            [_display, "FLIGHT", createHashMapFromArray [["follow", _data get "follow"], ["spot", _map getVariable ["LODESTAR_spot", []]]]] call LODESTAR_fnc_showPage;
            _data = _display getVariable "LODESTAR_data";
        }],
        ["Clear mark", {(_this select 0) setVariable ["LODESTAR_spot", []]}],
        [["Land here", "End landing"] select (LODESTAR_zone isNotEqualTo []), {
            params ["_map"];
            private _spot = _map getVariable ["LODESTAR_spot", []];
            if (LODESTAR_zone isEqualTo [] && {_spot isEqualTo []}) exitWith {hint "Click the map first, where you want to land."};
            [[_spot, []] select (LODESTAR_zone isNotEqualTo [])] call LODESTAR_fnc_setLanding;
            _map setVariable ["LODESTAR_spot", []];
        }, ["NORMAL", "ACTIVE"] select (LODESTAR_zone isNotEqualTo [])],
        ["Next zone", {call LODESTAR_fnc_nextLanding}],
        ["Next path", {
            // Through all paths, then none.
            private _all = (call LODESTAR_fnc_routes) + [-1];
            [_all select (((_all find LODESTAR_route) + 1) % count _all)] call LODESTAR_fnc_setRoute;
        }, ["OFF", "GOLD"] select (call LODESTAR_fnc_routes isNotEqualTo [])],
        ["Next point", {LODESTAR_routeAt = LODESTAR_routeAt + 1; call LODESTAR_fnc_navigate}, ["OFF", "NORMAL"] select _any],
        ["Previous", {LODESTAR_routeAt = LODESTAR_routeAt - 1; call LODESTAR_fnc_navigate}, ["OFF", "NORMAL"] select _any],
        ["Fly back", {[LODESTAR_route, !LODESTAR_routeBack] call LODESTAR_fnc_setRoute}, ["OFF", ["NORMAL", "ACTIVE"] select LODESTAR_routeBack] select _any],
        ["Draw path", {
            [_display, "HOLOCOM"] call LODESTAR_fnc_showPage;
            [_display, "DRAW"] call LODESTAR_fnc_holocomTool;
            _data = _display getVariable "LODESTAR_data";
            _data set ["shape", "route"];
            [_display] call LODESTAR_fnc_holocomSide;
            _data set ["buttons", {}];
        }]
    ];
}];
[_display] call (_data get "buttons");

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _paths = [call LODESTAR_fnc_routes, LODESTAR_route, LODESTAR_zone isEqualTo []];
    if (_paths isNotEqualTo (_data getOrDefault ["paths", 0])) then {
        _data set ["paths", _paths];
        [_display] call (_data get "buttons");
    };
    (_data get "name") ctrlSetText call LODESTAR_fnc_routeName;
    (_data get "next") ctrlSetText (if (LODESTAR_zone isNotEqualTo []) then {private _lines = call LODESTAR_fnc_landingLines;
        format ["%1     %2", _lines select 0 select 0, (_lines param [3, _lines select 1]) select 0]} else {if (LODESTAR_nav isEqualTo []) then {"Press Next path to follow one, or Draw path to make one"} else {call LODESTAR_fnc_navText}});
    (call LODESTAR_fnc_flightData) params ["_speed", "_height", "_sea", "_climb", "_heading"];
    private _parts = [format ["Grid %1", mapGridPosition player], format ["Heading %1°", [_heading] call LODESTAR_fnc_degrees], format ["%1 km/h", _speed]];
    if (vehicle player isKindOf "Air") then {_parts append [format ["%1 m high", _height], format ["%1 m above sea", _sea], format ["%1 m/s", _climb]]};
    (_data get "state") ctrlSetText (_parts joinString "     ");
}];
