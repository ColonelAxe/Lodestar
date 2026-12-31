// The answer of one check: [line, what, post] gives [state, note, colour name]. Asked once per start-up and kept.
params ["_line", "_key", ["_post", []]];
_line params ["_id", "", "_code"];
private _clock = LODESTAR_bootClocks getOrDefault [_key, [-1, 0, false, "", createHashMap]];
private _kept = _clock select 4;
if !(_id in _kept) then {
    private _answer = [_clock select 3, _post] call _code;
    if (isNil "_answer") then {_answer = "UNAVAILABLE"};
    if !(_answer isEqualType []) then {_answer = [_answer]};
    _answer params [["_state", "UNAVAILABLE", [""]], ["_note", "", [""]]];
    _state = toUpperANSI _state;
    _kept set [_id, [_state, _note, switch (true) do {
        case (_state in ["OK", "ONLINE"]): {"good"};
        case (_state == "FAILED"): {"bad"};
        default {"warn"};
    }]];
};
_kept get _id
