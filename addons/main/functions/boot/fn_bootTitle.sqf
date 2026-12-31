// Big words of the look, as a picture when there is one: [display, layer, name, x, y, height, colour, align]
// x is the left edge, the middle or the right edge, by the way it is aligned.
params ["_display", "_layer", "_theme", "_name", "_x", "_y", "_h", "_colour", ["_align", "LEFT"]];
private _part = ["LEFT", "CENTER", "RIGHT"] find _align;
(_theme get "pictures" getOrDefault [_name, []]) params [["_file", ""], ["_ratio", 8]];
if (_file != "") exitWith {
    private _w = _h * _ratio / 0.75; // a grid unit is 3 wide and 4 high
    private _picture = [_display, _layer, "LODESTAR_Picture", [_x - _w * _part / 2, _y, _w, _h]] call LODESTAR_fnc_create;
    _picture ctrlSetText _file;
    _picture ctrlSetTextColor _colour;
    _picture
};
private _text = _theme get ([_name, "system"] select (_name == "systemLeft"));
[_display, _layer, [_x - 40 * _part, _y, 80, _h], _text, _h * 0.6, _colour, _align] call LODESTAR_fnc_bootText
