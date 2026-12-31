// Every frame while the device starts up, and only then. All by the clock, so the frame rate doesn't matter.
params ["_display", "_handler"];
if (isNull _display) exitWith {[_handler] call CBA_fnc_removePerFrameHandler};
private _boot = _display getVariable ["LODESTAR_boot", createHashMap];
if (count _boot == 0) exitWith {[_handler] call CBA_fnc_removePerFrameHandler};
([_boot get "key"] call LODESTAR_fnc_bootTime) params ["_time", "_end"];
if (_time >= _end) exitWith {[_display] call LODESTAR_fnc_bootEnd};

if (_time < 0) exitWith {
    // Still without power.
    private _left = format ["RESTART IN %1 S", ceil -_time];
    if (_left == _boot get "shown") exitWith {};
    if (isNull (_boot get "clock")) then {
        (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
        private _warn = (_boot get "theme" get "warn") + [1];
        [_display, "bootTitle", [4, _h / 2 - 4, _w - 8, 4], "SYSTEM OFFLINE", 3, _warn, "CENTER"] call LODESTAR_fnc_bootText;
        _boot set ["clock", [_display, "bootTitle", [4, _h / 2 + 0.5, _w - 8, 3], "RESTART IN 100 S", 2, _warn, "CENTER"] call LODESTAR_fnc_bootText];
    };
    _boot set ["shown", _left];
    (_boot get "clock") ctrlSetText _left;
};

private _cues = _boot get "cues";
while {_boot get "next" < count _cues && {_time >= _cues select (_boot get "next") select 0}} do {
    private _cue = _cues select (_boot get "next");
    _boot set ["next", (_boot get "next") + 1];
    // Opened again halfway: what should have been there already comes without fading or sound.
    [_display, _boot, _cue select 1, _cue param [2, 0], _time - (_cue select 0) > 0.4] call LODESTAR_fnc_bootCue;
};

(_display getVariable "LODESTAR_grid") params ["_x0", "_y0", "_uw", "_uh", "_w", "_h"];
private _scan = _boot get "scan";
if (!isNull _scan) then {
    private _at = ((_time - 0.1) % 1.5) / 1.5;
    _scan ctrlSetPosition [_x0, _y0 + (_at max 0) * (_h - 1) * _uh];
    _scan ctrlCommit 0;
};
// Text that is being typed: [control, text, from, how long].
private _typing = _boot get "typing";
if (_typing isNotEqualTo []) then {
    _boot set ["typing", _typing select {
        _x params ["_control", "_text", "_from", "_length"];
        private _letters = ceil (count _text * (_time - _from) / _length);
        private _busy = _letters < count _text;
        if (!isNull _control) then {_control ctrlSetText (if (_busy) then {(_text select [0, _letters max 0]) + "_"} else {_text})};
        _busy
    }];
};
private _bar = _boot get "bar";
if (!isNull _bar) then {
    private _part = 0 max ((_time - 1.05) / 1.75) min 1;
    _bar ctrlSetPosition [_x0 + 4.4 * _uw, _y0 + (_h - 9.5) * _uh, _part * (_w - 8.8) * _uw, 1.2 * _uh];
    _bar ctrlCommit 0;
    private _shown = format ["%1%2  %3/%4 CHECKS", floor (_part * 100), "%", _boot get "done", count (_boot get "lines")];
    if (_shown != _boot get "shown") then {
        _boot set ["shown", _shown];
        (_boot get "percent") ctrlSetText _shown;
    };
};
// The line that scans the portrait.
private _sweep = _boot get "sweep";
if (!isNull _sweep) then {
    private _part = (_time - 3.2) / 0.45;
    _sweep ctrlShow (_part < 1);
    _sweep ctrlSetPosition [ctrlPosition _sweep select 0, _y0 + (_h / 2 - 12.5 + (0 max _part min 1) * 21.7) * _uh];
    _sweep ctrlCommit 0;
};
