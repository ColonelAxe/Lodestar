// Short notice on the walking display: [title, text, kind]. Kind picks the sound and colour.
params ["_title", "_text", ["_kind", "message"]];
LODESTAR_toasts pushBack [_title, _text, _kind, CBA_missionTime + 8];
if (count LODESTAR_toasts > 3) then {LODESTAR_toasts deleteAt 0};
if (_kind != "photo" && {["sound"] call LODESTAR_fnc_pref}) then {playSound ("LODESTAR_" + _kind)};
call LODESTAR_fnc_hudTick;
