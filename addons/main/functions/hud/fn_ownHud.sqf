// Whether you fly something with a display of its own, such as OPTRE's Pelican. Then ours doesn't need to say the same.
if (LODESTAR_layoutPreview == "FOOT" || {LODESTAR_layoutPreview == "DRIVE"}) exitWith {false};
private _vehicle = objectParent player;
if !(_vehicle isKindOf "Air") exitWith {false};
private _class = typeOf _vehicle;
if !(_class in LODESTAR_ownHuds) then {
    LODESTAR_ownHuds set [_class, configProperties [configOf _vehicle >> "MFD", "isClass _x", true] isNotEqualTo []];
};
LODESTAR_ownHuds get _class
