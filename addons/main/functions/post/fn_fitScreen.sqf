// Moves everything on a screen into the part of the picture you can see: [display, part], see LODESTAR_fnc_screenPart.
params ["_display", "_part"];
_display setVariable ["LODESTAR_part", _part];
if (_part isEqualTo [0, 0, 1, 1]) exitWith {};
_part params ["_px", "_py", "_pw", "_ph"];
{
    (ctrlPosition _x) params ["_x0", "_y0", "_w", "_h"];
    _x ctrlSetPosition [_px + _x0 * _pw, _py + _y0 * _ph, _w * _pw, _h * _ph];
    _x ctrlCommit 0;
    if (_ph < 1 && {ctrlType _x == 0}) then {_x ctrlSetFontHeight (ctrlFontHeight _x * _ph)};
} forEach (allControls _display select {ctrlClassName _x != "Back"}); // the background stays whole
