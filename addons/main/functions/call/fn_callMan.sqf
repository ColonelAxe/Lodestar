// The body of a hologram, only on this machine: [caller, place ASL] gives [anchor, body, light]
params ["_who", "_place"];
private _anchor = "Land_HelipadEmpty_F" createVehicleLocal [0, 0, 0];
_anchor setPosASL _place;
// Helmets, vests, faces and weapons can't change colour in this game. The game's own virtual reality suit covers a whole
// person, head included, and can. So the figure wears that: all of it is light.
private _class = "B_Soldier_VR_F";
private _whole = isClass (configFile >> "CfgVehicles" >> _class);
if (!_whole) then {_class = typeOf _who};
private _man = _class createVehicleLocal (ASLToAGL _place);
if (!isNull _man) then {
    _man setVariable ["LODESTAR_hologram", true];
    _man allowDamage false;
    // Nothing that would stay in its own colours.
    removeAllWeapons _man;
    removeAllAssignedItems _man;
    removeHeadgear _man;
    removeGoggles _man;
    removeVest _man;
    removeBackpack _man;
    if (!_whole) then {_man forceAddUniform uniform _who};
    _man disableCollisionWith player;
    _man attachTo [_anchor, [0, 0, 0]];
    {_man setObjectTexture [_forEachIndex, "#(argb,8,8,3)color(0.25,0.7,1,0.8,ca)"]} forEach getObjectTextures _man;
    {_man setObjectMaterial [_forEachIndex, "\x\lodestar\addons\main\model\holo.rvmat"]} forEach getObjectTextures _man;
    _man hideObject true; // until it has built up
};
private _light = "#lightpoint" createVehicleLocal (ASLToAGL _place);
_light setLightColor [0.15, 0.6, 1];
_light setLightAmbient [0.1, 0.4, 0.8];
_light setLightIntensity 900;
_light setLightAttenuation [0, 0, 60, 60, 0.3, 4];
_light setLightDayLight true;
_light attachTo [_anchor, [0, 0.5, 1.6]];
diag_log text format ["[Lodestar] Hologram call: %1 %2, %3 parts coloured.", _class, ["made", "NOT made"] select (isNull _man), count getObjectTextures _man];
[_anchor, _man, _light]
