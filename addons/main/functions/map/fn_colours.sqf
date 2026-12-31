#include "..\..\shared.hpp"
// Names of all colours for markers and lines: ours, then those of the game.
if (isNil "LODESTAR_colourList") then {
    LODESTAR_colourList = COLOURS + (("getNumber (_x >> 'scope') > 0" configClasses (configFile >> "CfgMarkerColors")) apply {configName _x} select {_x != "Default"});
    LODESTAR_colourList = LODESTAR_colourList select [0, 24];
};
LODESTAR_colourList
