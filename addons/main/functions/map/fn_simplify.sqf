// Fewer points for the same line: [points, how far it may shift in metres, most points].
// Keeps the ends, then the point farthest from the straight line between two kept points, and so on.
params ["_points", "_shift", "_most"];
if (count _points < 3) exitWith {_points};
private _kept = [];
while {
    private _keep = [0, count _points - 1];
    private _todo = [[0, count _points - 1]];
    while {_todo isNotEqualTo []} do {
        (_todo deleteAt (count _todo - 1)) params ["_first", "_last"];
        (_points select _first) params ["_x1", "_y1"];
        (_points select _last) params ["_x2", "_y2"];
        private _dx = _x2 - _x1;
        private _dy = _y2 - _y1;
        private _square = (_dx * _dx + _dy * _dy) max 0.0001;
        private _far = 0;
        private _at = -1;
        for "_i" from (_first + 1) to (_last - 1) do {
            (_points select _i) params ["_px", "_py"];
            private _along = 0 max ((((_px - _x1) * _dx + (_py - _y1) * _dy) / _square) min 1);
            private _away = [_px, _py] distance2D [_x1 + _dx * _along, _y1 + _dy * _along];
            if (_away > _far) then {_far = _away; _at = _i};
        };
        if (_at > 0 && {_far > _shift}) then {
            _keep pushBack _at;
            _todo append [[_first, _at], [_at, _last]];
        };
    };
    _keep sort true;
    _kept = _keep apply {_points select _x};
    _shift = _shift * 1.6;
    count _kept > _most
} do {};
_kept
