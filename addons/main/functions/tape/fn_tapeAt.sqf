// Where someone was at a moment of their tape: [samples, second] gives [x, y, direction, health]
params ["_samples", "_second"];
private _next = _samples findIf {_x select 0 >= _second};
if (_next < 0) then {_next = count _samples - 1};
if (_next == 0) exitWith {(_samples select 0) select [1, 4]};
(_samples select (_next - 1)) params ["_t0", "_x0", "_y0", "", "_health"];
(_samples select _next) params ["_t1", "_x1", "_y1", "_direction"];
private _part = 0 max ((_second - _t0) / ((_t1 - _t0) max 0.01)) min 1;
[_x0 + (_x1 - _x0) * _part, _y0 + (_y1 - _y0) * _part, _direction, _health]
