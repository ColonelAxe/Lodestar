// A direction the way pilots read it: 7 becomes "007".
params ["_angle"];
private _text = str (round (_angle + 360) % 360);
(["", "0", "00"] select (3 - count _text)) + _text
