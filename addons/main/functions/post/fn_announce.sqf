#include "..\..\shared.hpp"
// Tells players about a new command post, once, and adds the action to its equipment.
params ["_post"];
_post params ["_id", "_name", "", "_objects", "_screens", "_notes", "_created"];

if (_name == "") exitWith {}; // removed
// The number can come back for another post, so the time it was made counts too.
if !([_id, _created] in LODESTAR_seenPosts) then {
    LODESTAR_seenPosts pushBack [_id, _created];
    private _near = _objects findIf {player distance _x < 150} >= 0;
    // The host and admins always hear about a new post; late joiners are not bothered with old ones.
    if (CBA_missionTime - _created < 120 && {_near || {isServer} || {call BIS_fnc_admin > 0}}) then {
        private _count = count _screens;
        private _text = if (_count > 0) then {
            format ["%1 is ready with %2 %3. Walk up to it and choose Open command post.", _name, _count, ["screens", "screen"] select (_count == 1)]
        } else {
            format ["%1 is not working yet.", _name]
        };
        systemChat format ["Lodestar: %1", _text];
        {systemChat format ["Lodestar: %1", _x]} forEach _notes;
        hint (([_text] + _notes) joinString "\n\n");
    };
};

private _label = format ["<t color='#dfe3e1'>Open command post</t> (%1)", _name];
{
    if (isNull _x) then {continue};
    (_x getVariable ["LODESTAR_action", [-1, ""]]) params ["_action", "_shown"];
    if (_action < 0) then {
        _action = _x addAction [
            _label,
            {
                params ["_target"];
                private _id = LODESTAR_posts findIf {_target in (_x select POST_OBJECTS)};
                if (_id < 0) exitWith {};
                private _post = LODESTAR_posts select _id;
                private _reason = [player, _post] call LODESTAR_fnc_canUse;
                if (_reason != "") exitWith {hint _reason};
                if (_post select POST_SCREENS isEqualTo []) exitWith {hint ((_post select POST_NOTES) joinString "\n\n")};
                // Start with the screen or table the player is standing at.
                private _here = (_post select POST_SCREENS) findIf {_x select SCR_OBJECT == _target || {_target in synchronizedObjects (_x select SCR_OBJECT)}};
                ["CONSOLE", createHashMapFromArray [["post", _id], ["selected", _here max 0]]] call LODESTAR_fnc_openDevice;
            },
            [], 6, true, true, "",
            "alive _target && {isNull objectParent _this} && {LODESTAR_posts findIf {_target in (_x select 3)} >= 0}",
            USE_DISTANCE
        ];
        _x setVariable ["LODESTAR_action", [_action, _label]];
        // Only there while a call rings or runs at this command post.
        _x addAction [
            "<t color='#d9a03e'>Answer hologram call</t>", {call LODESTAR_fnc_callAnswer}, [], 7, true, true, "",
            "['RING', _target] call LODESTAR_fnc_callHere >= 0", USE_DISTANCE
        ];
        _x addAction [
            "End hologram call", {
                params ["_target"];
                private _id = ["LIVE", _target] call LODESTAR_fnc_callHere;
                if (_id >= 0) then {["END", _id] call LODESTAR_fnc_callAsk};
            }, [], 1, false, true, "",
            "['LIVE', _target] call LODESTAR_fnc_callHere >= 0", USE_DISTANCE
        ];
    } else {
        // Zeus gave it another name.
        if (_shown != _label) then {
            _x setUserActionText [_action, _label];
            _x setVariable ["LODESTAR_action", [_action, _label]];
        };
    };
} forEach _objects;
