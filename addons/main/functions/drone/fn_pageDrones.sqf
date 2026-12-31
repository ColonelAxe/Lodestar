#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Drones of your side: watch, fly, shoot, or send them on the map. Data: drone, height (hashmap per drone kind), spot.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
private _left = _w * 0.27;
_data set ["list", [_display, "page", [2, 8, _left, _h - 10], {
    params ["_key", "_display"];
    private _data = _display getVariable "LODESTAR_data";
    _data set ["drone", (_data get "drones") param [parseNumber _key, objNull]];
    _data deleteAt "height";
    _data set ["fresh", true];
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list];

private _x = _left + 4;
private _wide = _w - _x - 2;
private _column = 21;
private _seen = _wide - _column - 1.5;
private _high = _seen * 9 / 16;
[_display, "page", [_x, 8, _seen, _high], [SCREEN,1]] call LODESTAR_fnc_panel;
_data set ["picture", [_display, "page", "LODESTAR_Picture", [_x, 8, _seen, _high]] call LODESTAR_fnc_create];
[_display, "page", [_x, 8, _seen, _high]] call LODESTAR_fnc_corners;
_data set ["problem", [_display, "page", [_x, 6 + _high / 2, _seen, 4], "", 2.7, [ICE_DIM,1], "CENTER"] call LODESTAR_fnc_text];
_data set ["state", [_display, "page", [_x, _high + 8.6, _wide, 3.6], "", 2.5, [ICE,1]] call LODESTAR_fnc_text];
_data set ["column", [_x + _seen + 1.5, 8, _column, _high]];

private _rect = [_x, _high + 13, _wide, _h - _high - 19];
private _map = [_display, "page", _rect] call LODESTAR_fnc_newMap;
_data set ["map", _map];
_map setVariable ["LODESTAR_showMe", true];
_map setVariable ["LODESTAR_spot", _data getOrDefault ["spot", []]];
_map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
_map ctrlAddEventHandler ["Draw", {
    // From the drone to where it is going.
    params ["_map"];
    private _drone = ((ctrlParent _map) getVariable "LODESTAR_data") getOrDefault ["drone", objNull];
    if (isNull _drone) exitWith {};
    private _points = waypoints group _drone;
    if (_points isNotEqualTo [] && {currentWaypoint group _drone < count _points}) then {
        _map drawLine [getPosVisual _drone, waypointPosition (_points select currentWaypoint group _drone), [GOLD,1], 3];
    };
    _map drawIcon [UI(veh_drone), [GOLD,1], getPosVisual _drone, 26, 26, getDirVisual _drone];
}];
_map ctrlAddEventHandler ["MouseButtonClick", {
    params ["_map", "_button", "_xs", "_ys"];
    if (_button != 0) exitWith {};
    private _spot = (_map ctrlMapScreenToWorld [_xs, _ys]) select [0, 2];
    _map setVariable ["LODESTAR_spot", _spot];
    ((ctrlParent _map) getVariable "LODESTAR_data") set ["spot", _spot];
    call LODESTAR_fnc_refreshDevice;
}];
[_display, "corners", _rect] call LODESTAR_fnc_corners;
_data set ["help", [_display, "page", [_x, _h - 5.4, _wide, 3.6], "", 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text];
_data set ["fresh", true];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _drones = call LODESTAR_fnc_drones;
    _data set ["drones", _drones];
    private _drone = _data getOrDefault ["drone", objNull];
    if !(_drone in _drones) then {
        _drone = _drones param [0, objNull];
        _data set ["fresh", true];
        _data deleteAt "height";
    };
    _data set ["drone", _drone];
    [_data get "list", _drones apply {[groupId group _x, getText (configOf _x >> "displayName"), str (_drones find _x)]}, str (_drones find _drone)] call LODESTAR_fnc_fillList;
    if (_data get "fresh" && {!isNull _drone}) then {
        _data set ["fresh", false];
        [_data get "map", getPosVisual _drone, [2000, 6000] select (_drone isKindOf "Plane"), true] call LODESTAR_fnc_setMapView;
    };

    private _result = if (isNull _drone) then {["", "No drones on your side"]} else {["DRONE", _drone, "", 0] call LODESTAR_fnc_feed};
    _result params ["_texture", "_problem"];
    private _picture = _data get "picture";
    _picture ctrlShow (_texture != "");
    if (_texture != "" && {ctrlText _picture != _texture}) then {_picture ctrlSetText _texture};
    (_data get "problem") ctrlSetText _problem;

    if (isNull _drone) exitWith {
        (_data get "state") ctrlSetText "";
        (_data get "help") ctrlSetText "Drones that your side has in the mission appear here.";
        [_display, "buttons"] call LODESTAR_fnc_clear;
        _data deleteAt "shown";
    };
    private _air = _drone isKindOf "Air";
    private _heights = [[30, 60, 120, 250, 500], [200, 400, 800, 1500]] select (_drone isKindOf "Plane");
    if !("height" in _data) then {
        // The step closest to how high it is now.
        private _now = getPosATL _drone select 2;
        _data set ["height", ([_heights, [], {abs (_x - _now)}, "ASCEND"] call BIS_fnc_sortBy) select 0];
    };
    private _pilot = [_drone, "DRIVER"] call LODESTAR_fnc_droneUser;
    private _shooter = [_drone, "GUNNER"] call LODESTAR_fnc_droneUser;
    ([_drone] call LODESTAR_fnc_vehicleState) params ["", "_fuel", "", "_ammo", "", "_word"];
    private _parts = [_word];
    if (_air) then {_parts pushBack format ["%1 m high", round ((getPosATL _drone select 2) max 0)]};
    _parts append [format ["%1 km/h", round abs speed _drone], format ["fuel %1%2", round (100 * _fuel), "%"]];
    if (_ammo >= 0) then {_parts pushBack format ["ammo %1%2", round (100 * _ammo), "%"]};
    (_data get "state") ctrlSetText (_parts joinString "    ");
    private _problem = [player, _drone] call LODESTAR_fnc_droneAllowed;
    private _busy = [];
    if (!isNull _pilot) then {_busy pushBack format ["%1 flies it", [_pilot] call LODESTAR_fnc_callsign]};
    if (!isNull _shooter) then {_busy pushBack format ["%1 has the guns", [_shooter] call LODESTAR_fnc_callsign]};
    (_data get "help") ctrlSetText (switch (true) do {
        case (_problem != ""): {_problem};
        case (_busy isNotEqualTo []): {_busy joinString ", "};
        case (_data getOrDefault ["spot", []] isEqualTo []): {"Click the map, then press Send here"};
        default {format ["Send here: grid %1", mapGridPosition (_data get "spot")]};
    });

    // Only built again when something about them changed.
    private _armed = [_drone] call LODESTAR_fnc_droneArmed;
    private _shown = [_drone, _problem, _pilot, _shooter, _armed, _data get "height", _data getOrDefault ["spot", []] isEqualTo []];
    if (_shown isEqualTo (_data getOrDefault ["shown", []])) exitWith {};
    _data set ["shown", _shown];
    [_display, "buttons"] call LODESTAR_fnc_clear;
    (_data get "column") params ["_cx", "_y", "_wide", "_high"];
    private _step = (_high + 0.8) / 5;
    private _free = _problem == "" && {isNull _pilot};
    private _buttons = [
        ["Fly it", {[_this, "DRIVER"] call LODESTAR_fnc_droneTake}, ["OFF", "GOLD"] select _free],
        [["Use its camera", "Use its guns"] select _armed, {[_this, "GUNNER"] call LODESTAR_fnc_droneTake}, ["OFF", "GOLD"] select (_problem == "" && {isNull _shooter} && {!isNull ([_drone, "GUNNER"] call LODESTAR_fnc_droneSeat)})],
        ["Send here", {[_this, "SEND", _data get "spot", _data get "height"] call LODESTAR_fnc_droneAsk}, ["OFF", "NORMAL"] select (_free && {_data getOrDefault ["spot", []] isNotEqualTo []})],
        ["Come to me", {[_this, "SEND", (getPosATL player) select [0, 2], _data get "height"] call LODESTAR_fnc_droneAsk}, ["OFF", "NORMAL"] select _free]
    ];
    if (_air) then {_buttons pushBack [format ["Height %1 m", _data get "height"], {
        private _heights = [[30, 60, 120, 250, 500], [200, 400, 800, 1500]] select (_this isKindOf "Plane");
        _data set ["height", _heights select (((_heights find (_data get "height")) + 1) % count _heights)];
        [_this, "HEIGHT", [0, 0], _data get "height"] call LODESTAR_fnc_droneAsk;
    }, ["OFF", "NORMAL"] select _free]};
    {
        _x params ["_label", "_code", "_style"];
        [_display, "buttons", [_cx, _y + _forEachIndex * _step, _wide, _step - 0.8], _label, {
            params ["_arguments", "_display"];
            _arguments params ["_code", "_drone"];
            private _data = _display getVariable "LODESTAR_data";
            _drone call _code;
            call LODESTAR_fnc_refreshDevice;
        }, [_code, _drone], _style, "", 2.5] call LODESTAR_fnc_button;
    } forEach _buttons;
}];
