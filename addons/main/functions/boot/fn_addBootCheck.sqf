// Adds a line to a start-up, or replaces the one with the same id: [id, text, code, needs a link, kind] call LODESTAR_fnc_addBootCheck
// Kind: "DEVICE" (tablet and wrist terminal) or "POST" (command post).
// Example: ["orbital", "Contacting orbital support", {["UNAVAILABLE", "ONLINE"] select MyMod_ready}, true] call LODESTAR_fnc_addBootCheck
params [["_id", "", [""]], ["_text", "", [""]], ["_code", {"OK"}, [{}]], ["_link", false, [false]], ["_kind", "DEVICE", [""]]];
private _lines = [_kind] call LODESTAR_fnc_bootChecks;
private _at = _lines findIf {_x select 0 == _id};
if (_at < 0) then {_at = count _lines};
_lines set [_at, [_id, _text, _code, _link]];
