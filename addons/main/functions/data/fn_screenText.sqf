// The words for a command post screen that shows text: ["RADIO" or "VEHICLES"]
params ["_what"];
if (_what == "VEHICLES") exitWith {call LODESTAR_fnc_vehicleText};
call LODESTAR_fnc_radioText
