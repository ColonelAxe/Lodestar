// Does something with what you point at on the 3D table: "" (whatever fits), "PICK", a task, "Stop" or "CANCEL".
// Returns false when there is nothing to do.
params [["_what", "", [""]]];
LODESTAR_aim params [["_kind", ""], ["_group", grpNull], ["_name", ""], ["_position", []]];
if (_what == "") then {
    _what = switch (_kind) do {
        case "SQUAD": {"PICK"};
        case "CONTACT": {"Attack"};
        case "PLACE": {"Move"};
        default {""};
    };
};
if (_what == "") exitWith {false};
if (_what == "PICK") exitWith {
    if (_kind != "SQUAD") exitWith {false};
    LODESTAR_squad = _group;
    playSound "LODESTAR_click";
    true
};
private _squad = LODESTAR_squad;
if (isNull _squad) exitWith {false};
if (_what == "CANCEL") exitWith {
    LODESTAR_squad = grpNull;
    true
};
// Stop: hold the place where they are now.
if (_what == "Stop") then {
    _what = "Defend";
    _kind = "PLACE";
    _position = getPosWorld leader _squad select [0, 2];
};
if !(_kind in ["PLACE", "CONTACT"]) exitWith {false};
["ORDER", [_squad, _what, _position, "", true]] call LODESTAR_fnc_send;
playSound "LODESTAR_accept";
LODESTAR_squad = grpNull;
true
