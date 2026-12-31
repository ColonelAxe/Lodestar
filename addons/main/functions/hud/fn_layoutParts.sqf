// Every part of the visor that can be moved, where it belongs without changes: [name, label, [x, y, w, h], hidden, another place to start]
// [layout, width of the screen in grid units]. fn_hudCreate and fn_cockpitCreate draw them at these places.
params ["_mode", "_w"];
private _middle = _w / 2;
private _vehicle = _mode != "FOOT";
private _cockpit = _vehicle && {["cockpit"] call LODESTAR_fnc_pref};
private _double = _mode == "FLY" && {call LODESTAR_fnc_ownHud}; // the aircraft already shows speed, height and heading
// Quiet unless the player asks for more: the small map, radio, messages and the direction to go. Flying also has speed, height and compass.
// OPTRE's visor display has a tracker of its own, so beside that one our map is left out too.
private _parts = [
    ["compass", "Compass", [_middle - 32, 2.2, 64, 11.4], _double || {_mode != "FLY"}],
    ["health", "Health", [_middle - 20, 14, 40, 4.6], true],
    ["path", "Direction", [_middle - 25, 18.6, 50, 3.2], false],
    ["toast", "Messages", [7 + LODESTAR_aside, 44, 44, 17], false],
    ["status", "Timers and threat", if (_vehicle) then {[[36 + LODESTAR_aside, 10 + LODESTAR_aside] select _cockpit, 61.8, 34, 9.6]} else {[7 + LODESTAR_aside, 62, 34, 9.6]}, false, if (_vehicle) then {[]} else {[14, 34.8]}],
    // The squad list makes room for the game's right panel, such as the radar.
    // The cockpit screen shows a map too, and stands where the squad list is.
    ["tracker", "Map", [8.2 + LODESTAR_aside, 65.2, 52, 25.6], _cockpit || {LODESTAR_visrOn}],
    ["radio", "Radio", [34 + LODESTAR_aside, 72.4, 44, 9.6], false, if (_cockpit) then {[10 + LODESTAR_aside, 72.4]} else {[]}],
    ["squad", "Squad", [_w - 55, 62.7, 42, 27], true, if (LODESTAR_asideRight > 0) then {[_w - 67, 62.7]} else {[]}]
];
if (!_vehicle) then {_parts pushBack ["weapon", "Weapon", [_w - 49, [6, 11] select (["gameInfo"] call LODESTAR_fnc_pref), 37, 14.5], true]};
if (_mode == "FLY") then {
    _parts append [["speed", "Speed", [8, 25, 32, 8.4], _double], ["height", "Height", [8, 34.5, 32, 8.4], _double], ["landing", "Landing", [_w - 46 - LODESTAR_asideRight, 31, 38, 17], false]];
};
if (_cockpit) then {_parts pushBack ["cockpit", "Cockpit map", [_w - 46 - LODESTAR_asideRight, 51, 38, 39], false]};
// Beside OPTRE's visor display: clear of its shield bar, its tracker and its weapon corner.
if (LODESTAR_visrOn) then {
    private _places = createHashMapFromArray [["tracker", [13, 38, 0.88]], ["squad", [_w - 55, 50]], ["cockpit", [_w - 46 - LODESTAR_asideRight, 40]]];
    if (!_cockpit) then {_places set ["radio", [26 + LODESTAR_aside, 84]]};
    {
        private _place = _places getOrDefault [_x select 0, []];
        if (_place isNotEqualTo []) then {_x set [4, _place]};
    } forEach _parts;
};
if !(["lines"] call LODESTAR_fnc_pref) exitWith {_parts};

// The thin line style: other sizes and places for some of them.
private _low = [0, 5] select (["gameInfo"] call LODESTAR_fnc_pref);
private _change = createHashMapFromArray [
    ["health", [[_middle - 30, 4, 60, 9.8], [_middle - 30, [4, 15.5] select _vehicle]]],
    ["compass", [[_middle - 32, 2.2, 64, 11.4], [_middle - 24, [14.4, 3] select _vehicle, 0.75]]],
    ["path", [[_middle - 25, 18.6, 50, 3.2], [_middle - 25, [0.8, 11.8] select _vehicle]]],
    ["weapon", [[_w - 46, 7 + _low, 35, 20.4], []]]
];
if (!_vehicle) then {
    _change set ["toast", [[7 + LODESTAR_aside, 44, 44, 17], [14, 20, 0.88]]];
    if (!LODESTAR_visrOn) then {
        _change set ["tracker", [[8.2 + LODESTAR_aside, 65.2, 52, 25.6], [13 + LODESTAR_aside, 71, 0.88]]];
        _change set ["radio", [[34 + LODESTAR_aside, 72.4, 44, 9.6], [36 + LODESTAR_aside, 76]]];
    };
    _parts pushBack ["grenades", "Grenades", [17, 10, 26, 7], true];
};
{
    private _new = _change getOrDefault [_x select 0, []];
    if (_new isNotEqualTo []) then {
        _x set [2, _new select 0];
        _x set [4, _new select 1];
    };
} forEach _parts;
_parts
