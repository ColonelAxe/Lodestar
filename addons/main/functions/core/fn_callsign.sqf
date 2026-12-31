// What Lodestar calls this person: the callsign they chose, or else their name.
params ["_unit"];
private _own = _unit getVariable ["LODESTAR_callsign", ""];
if (_own == "") then {name _unit} else {_own}
