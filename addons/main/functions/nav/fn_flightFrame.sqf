#include "..\..\theme.hpp"
// Every frame, for whoever flies: speed and height. [display]
params ["_display"];
private _parts = _display getVariable "LODESTAR_parts";
(call LODESTAR_fnc_flightData) params ["_speed", "_height", "_sea", "_climb"];
(_parts get "flight") params ["_speedText", "_heightText", "_seaText", "_climbText"];
_speedText ctrlSetText str _speed;
_heightText ctrlSetText str _height;
_heightText ctrlSetTextColor ([[ICE,1], [HOSTILE,1]] select (_height < 40 && {_speed > 80} && {_climb < 0}));
_seaText ctrlSetText format ["%1 m above sea", _sea];
_climbText ctrlSetText (if (_climb == 0) then {"Level"} else {format [["%1 m/s down", "%1 m/s up"] select (_climb > 0), abs _climb]});
