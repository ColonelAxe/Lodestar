// Text in the start-up's own typewriter font: [display, layer, rect, text, size, colour, align]. Long text gets smaller, so it fits.
params ["_display", "_layer", "_rect", "_text", "_size", "_colour", ["_align", "LEFT"]];
_size = _size * 1.25 min ((_rect select 2) / (0.6 * (count _text max 1)));
private _control = [_display, _layer, _rect, _text, _size, _colour, _align] call LODESTAR_fnc_text;
if (isClass (configFile >> "CfgFontFamilies" >> "EtelkaMonospacePro")) then {_control ctrlSetFont "EtelkaMonospacePro"};
_control
