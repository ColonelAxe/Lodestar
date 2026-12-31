#include "..\..\shared.hpp"
// Name of a marker type, for players.
private _index = MARKERS find _this;
if (_index >= 0) exitWith {MARKER_NAMES select _index};
getText (configFile >> "CfgMarkers" >> _this >> "name")
