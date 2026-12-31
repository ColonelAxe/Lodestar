#include "..\..\shared.hpp"
// Picture of a marker type.
if (_this in MARKERS) exitWith {format ["\x\lodestar\addons\main\ui\mark_%1_ca.paa", _this]};
if (isNil "LODESTAR_markerIcons") then {LODESTAR_markerIcons = createHashMap};
private _icon = LODESTAR_markerIcons getOrDefault [_this, ""];
if (_icon == "") then {
    _icon = getText (configFile >> "CfgMarkers" >> _this >> "icon");
    LODESTAR_markerIcons set [_this, _icon];
};
_icon
