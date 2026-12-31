// The mouse in the layout editor: [event, arguments of the display's event]
params ["_event", "_arguments"];
_arguments params ["_display", ["_button", 0]];
private _data = _display getVariable "LODESTAR_data";
(_display getVariable "LODESTAR_grid") params ["_x0", "_y0", "_uw", "_uh", "_w"];
getMousePosition params ["_mx", "_my"];
_mx = (_mx - _x0) / _uw;
_my = (_my - _y0) / _uh;
private _layout = _data get "layout";

switch (_event) do {
    case "DOWN": {
        if (_button != 0) exitWith {};
        (_data get "bar") params ["_bx", "_by"];
        // The bar lies over everything. Its empty space moves it out of the way.
        if (_mx >= _bx && {_mx <= _bx + 72} && {_my >= _by} && {_my <= _by + 22}) exitWith {
            if (_my < _by + 6 && {_mx < _bx + 24}) then {_data set ["drag", ["BAR", _mx - _bx, _my - _by]]};
        };
        // The smallest part under the mouse, so a part inside another can be reached. Hidden ones come last.
        private _hits = [];
        {
            _y params ["_left", "_top", "_size", "_hidden", "_rect"];
            private _pw = (_rect select 2) * _size;
            private _ph = (_rect select 3) * _size;
            if (_mx >= _left && {_mx <= _left + _pw} && {_my >= _top} && {_my <= _top + _ph}) then {_hits pushBack [_pw * _ph + ([0, 1e6] select _hidden), _x]};
        } forEach _layout;
        if (_hits isEqualTo []) exitWith {};
        _hits sort true;
        private _old = _data get "selected";
        private _name = _hits select 0 select 1;
        // The corner of the chosen part goes first.
        private _kind = "MOVE";
        if (_old in _layout) then {
            (_layout get _old) params ["_left", "_top", "_size", "", "_rect"];
            if (abs (_mx - _left - (_rect select 2) * _size) < 2.6 && {abs (_my - _top - (_rect select 3) * _size) < 2.6}) then {
                _kind = "SIZE";
                _name = _old;
            };
        };
        _data set ["selected", _name];
        (_layout get _name) params ["_left", "_top"];
        _data set ["drag", [_kind, _mx - _left, _my - _top, false]];
        if (_old != _name) then {[{if (!isNull _this) then {[_this] call LODESTAR_fnc_layoutDraw}}, _display] call CBA_fnc_execNextFrame};
    };
    case "MOVE": {
        private _drag = _data get "drag";
        if (_drag isEqualTo []) exitWith {};
        _drag params ["_kind", "_dx", "_dy"];
        if (_kind == "BAR") exitWith {
            _data set ["bar", [0 max (_mx - _dx) min (_w - 72), 0 max (_my - _dy) min 78]];
            [_display] call LODESTAR_fnc_layoutDraw;
        };
        private _name = _data get "selected";
        private _part = _layout get _name;
        _part params ["_left", "_top", "_size", "", "_rect"];
        _rect params ["", "", "_pw", "_ph"];
        if (_kind == "SIZE") then {
            _part set [2, 0.5 max ((((_mx - _left) / _pw) max ((_my - _top) / _ph))) min 2 min ((_w - _left) / _pw) min ((100 - _top) / _ph)];
        } else {
            _pw = _pw * _size;
            _ph = _ph * _size;
            private _newX = _mx - _dx;
            // Falls into place in the middle of the screen.
            if (abs (_newX + _pw / 2 - _w / 2) < 1.5) then {_newX = _w / 2 - _pw / 2};
            _part set [0, 0 max _newX min ((_w - _pw) max 0)];
            _part set [1, 0 max (_my - _dy) min ((100 - _ph) max 0)];
        };
        _drag set [3, true];
        [_display, _name] call LODESTAR_fnc_layoutDraw;
    };
    case "UP": {
        private _drag = _data get "drag";
        _data set ["drag", []];
        if (_drag param [3, false]) then {[{if (!isNull _this) then {[_this] call LODESTAR_fnc_layoutSet}}, _display] call CBA_fnc_execNextFrame};
    };
    case "WHEEL": {
        if (_data get "selected" != "") then {[_display, ["SMALLER", "BIGGER"] select (_button > 0)] call LODESTAR_fnc_layoutSet};
    };
};
