#include "..\..\shared.hpp"
// Server only, every two seconds: where are the recorders, and is one at a command post?
private _changed = false;
private _read = [];
{
    _x params ["_id", "_object", "", "", "_holder"];
    private _tape = LODESTAR_tapes getOrDefault [_id, []];
    if (_tape isEqualTo []) then {continue};
    if (!isNull _holder) then {
        if (alive _holder) then {
            _tape set [1, getPosATL _holder];
            private _unit = _holder;
            private _side = side group _holder;
            private _posts = LODESTAR_posts select {_x select POST_NAME != "" && {_x select POST_SIDE in [sideUnknown, _side]}};
            // Without a command post in the mission, a tablet or wrist terminal can read it.
            if (_posts findIf {([_unit, _x] call LODESTAR_fnc_canUse) == ""} >= 0 || {_posts isEqualTo [] && {[_unit] call LODESTAR_fnc_deviceKind != ""}}) then {_read pushBack [_x, _holder]};
        } else {
            // It stays with whoever carried it.
            _x set [BOX_OBJECT, _holder];
            _x set [BOX_HOLDER, objNull];
            _changed = true;
        };
        continue;
    };
    if (isNull _object) then {
        // The body was cleaned up, or put in a bag. The same when who carried it left the game.
        [_x, _tape select 1] call LODESTAR_fnc_tapeDrop;
        _changed = true;
        continue;
    };
    _tape set [1, getPosATL _object];
    // Nobody can reach a body inside a vehicle.
    if (!isNull objectParent _object && {CBA_missionTime - (_tape select 2) > 6}) then {
        private _place = (objectParent _object) getPos [5, 0];
        _place set [2, 0];
        [_x, _place] call LODESTAR_fnc_tapeDrop;
        _changed = true;
    };
} forEach LODESTAR_boxes;
{_x call LODESTAR_fnc_tapeRead} forEach _read;
if (_changed) then {publicVariable "LODESTAR_boxes"};

// Playing on a table stops by itself.
{
    if (CBA_missionTime - (_x select 2) > 180 || {!((_x select 1) in LODESTAR_store)}) then {[objNull, "STOP", _x select 0] call LODESTAR_fnc_tapeRequest};
} forEach +LODESTAR_replays;
