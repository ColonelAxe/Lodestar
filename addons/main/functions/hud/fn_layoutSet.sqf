// Changes the chosen part and saves the layout: [display, change]. Without a change it saves the place it was dragged to.
params ["_display", ["_change", "PLACE"]];
private _data = _display getVariable "LODESTAR_data";
private _name = [LODESTAR_layoutPreview] call LODESTAR_fnc_layoutKey;
private _saved = +([_name] call LODESTAR_fnc_pref);
private _selected = _data get "selected";
private _part = (_data get "layout") getOrDefault [_selected, []];
if (_change == "RESET_ALL") then {
    _saved = createHashMap;
    _data set ["selected", ""];
} else {
    if (_part isEqualTo []) exitWith {};
    if (_change == "RESET") exitWith {_saved deleteAt _selected};
    _part params ["_left", "_top", "_size", "_hidden"];
    switch (_change) do {
        case "SMALLER": {_size = 0.5 max (_size - 0.1)};
        case "BIGGER": {_size = 2 min (_size + 0.1)};
        case "HIDE": {_hidden = !_hidden};
    };
    private _entry = [_left / ((_display getVariable "LODESTAR_grid") select 4), _top, _size];
    // Hidden or not is only kept once the player chose it. Until then it can depend on the vehicle.
    if (_change == "HIDE" || {count (_saved getOrDefault [_selected, []]) > 3}) then {_entry pushBack _hidden};
    _saved set [_selected, _entry];
};
LODESTAR_layoutVersion = LODESTAR_layoutVersion + 1;
[_name, _saved] call LODESTAR_fnc_setPref; // also draws the visor again
[_display] call LODESTAR_fnc_layoutDraw;
