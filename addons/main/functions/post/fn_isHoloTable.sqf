// Is this a holo table from a sci-fi mod? Then it gets the 3D terrain by itself, without the table module.
params ["_object"];
private _text = toLowerANSI (typeOf _object + " " + getText (configOf _object >> "displayName"));
"holo" in _text && {"table" in _text || {"tank" in _text}}
