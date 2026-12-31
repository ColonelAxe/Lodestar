// Which part of a picture this surface really shows: [object, surface] gives [x, y, width, height], from 0 to 1.
// The game can't tell, so these are measured on screenshots.
params ["_object", "_surface"];
if (_object isKindOf "Land_Laptop_unfolded_F") exitWith {[0, 0, 0.875, 1]}; // cuts off the right eighth
// OPTRE's smartboard, on its own or inside a bunker: only a strip in the upper half.
private _name = toLowerANSI (getArray (configOf _object >> "hiddenSelections") param [_surface, ""]);
if ("smartboardscreen" in _name || {_object isKindOf "OPTRE_Smartboard_F" && {_name == "camoscreen"}}) exitWith {[0, 0.05, 1, 0.394]};
[0, 0, 1, 1]
