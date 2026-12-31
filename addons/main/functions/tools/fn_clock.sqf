// Seconds as a clock: 95 becomes "1:35"
params ["_seconds"];
_seconds = 0 max ceil _seconds;
private _rest = _seconds % 60;
format ["%1:%2%3", floor (_seconds / 60), ["", "0"] select (_rest < 10), _rest]
