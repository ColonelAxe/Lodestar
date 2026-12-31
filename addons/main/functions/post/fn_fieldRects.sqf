// Where the fields go: [how many, x, y, width, height, gap]. One, two side by side, or four.
params ["_count", "_x", "_y", "_w", "_h", "_gapX", "_gapY"];
if (_count == 1) exitWith {[[_x, _y, _w, _h]]};
private _fw = (_w - _gapX) / 2;
if (_count == 2) exitWith {[[_x, _y, _fw, _h], [_x + _fw + _gapX, _y, _fw, _h]]};
private _fh = (_h - _gapY) / 2;
[[_x, _y, _fw, _fh], [_x + _fw + _gapX, _y, _fw, _fh], [_x, _y + _fh + _gapY, _fw, _fh], [_x + _fw + _gapX, _y + _fh + _gapY, _fw, _fh]]
