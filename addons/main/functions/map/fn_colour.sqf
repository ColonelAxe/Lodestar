#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Colour of a marker or line by its name.
private _index = COLOURS find _this;
if (_index >= 0) exitWith {[[GOLD,1], [FRIENDLY,1], [HOSTILE,1], [GOOD,1], [ICE,1]] select _index};
if (isNil "LODESTAR_colourValues") then {LODESTAR_colourValues = createHashMap};
private _value = LODESTAR_colourValues getOrDefault [_this, []];
if (_value isEqualTo []) then {
    _value = (configFile >> "CfgMarkerColors" >> _this >> "color") call BIS_fnc_colorConfigToRGBA;
    LODESTAR_colourValues set [_this, _value];
};
_value
