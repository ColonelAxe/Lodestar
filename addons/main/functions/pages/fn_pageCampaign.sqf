#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// The campaign: ground, missions and the fallen, kept between missions. Data: tab, chosen, sure (End pressed once).
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
if !("tab" in _data) then {_data set ["tab", "PLACES"]};
_data set ["ask", {
    // [action, data] to the server
    [player, _this select 0, _this param [1, []]] remoteExecCall ["LODESTAR_fnc_warRequest", 2];
}];
// Towns of this map, once.
if (isNil "LODESTAR_towns") then {
    LODESTAR_towns = [];
    private _middle = [worldSize / 2, worldSize / 2];
    {
        _x params ["_types", "_radius"];
        {
            if (text _x != "") then {LODESTAR_towns pushBack [text _x, (locationPosition _x) select [0, 2], _radius]};
        } forEach nearestLocations [_middle, _types, worldSize];
    } forEach [[["NameCityCapital", "NameCity"], 350], [["NameVillage", "Airport"], 250], [["NameLocal"], 150]];
};

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _war = [] call LODESTAR_fnc_war;
    private _may = [player] call LODESTAR_fnc_operator;
    private _wars = missionNamespace getVariable ["LODESTAR_wars", []];
    private _post = (missionNamespace getVariable ["LODESTAR_posts", []]) findIf {_x select POST_NAME != "" && {([player, _x] call LODESTAR_fnc_canUse) == ""} && {(_x select POST_SCREENS) findIf {_x select SCR_SURFACE == TABLE_SURFACE} >= 0}};
    private _shown = [_war, _may, count _wars, _post, _data get "tab", _data getOrDefault ["chosen", ""], _data getOrDefault ["sure", false]];
    if (_shown isEqualTo (_data getOrDefault ["shown", 0])) exitWith {};
    // Words someone is typing stay.
    private _edit = _data getOrDefault ["edit", controlNull];
    private _before = (_data getOrDefault ["shown", [[]]]) select 0;
    if (!isNull _edit && {(_before isEqualTo []) isEqualTo (_war isEqualTo [])}) then {_data set ["draft", ctrlText _edit]} else {_data deleteAt "draft"};
    private _same = (_data getOrDefault ["shown", [0, 0, 0, 0, ""]]) select 4 == (_data get "tab") && {_war isNotEqualTo []} && {!isNull (_data getOrDefault ["list", controlNull])};
    _data set ["shown", +_shown];
    (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
    private _left = _w * 0.5;
    [_display, "side"] call LODESTAR_fnc_clear;
    if (!_same) then {
        [_display, "page"] call LODESTAR_fnc_clear;
        _data set ["list", controlNull];
    };

    if (_war isEqualTo []) exitWith {
        [_display, "side", [4, 9, _w - 8, 12], "No campaign is running. Start one, and Lodestar remembers which places you hold, who fell and what comes next, also in later missions on this server.", 2.9, [ICE,1], "MULTI"] call LODESTAR_fnc_text;
        [_display, "side", [4, 24, _w * 0.5, 5.4], [FIELD,1]] call LODESTAR_fnc_panel;
        private _name = [_display, "side", "LODESTAR_Edit", [4.6, 24.4, _w * 0.5 - 1.2, 4.6]] call LODESTAR_fnc_create;
        _name ctrlSetText (_data getOrDefault ["draft", "Our campaign"]);
        _data set ["edit", _name];
        [_display, "side", [5 + _w * 0.5, 24, 22, 5.4], "Start campaign", {
            private _data = (_this select 1) getVariable "LODESTAR_data";
            ["START", [ctrlText (_data get "edit")]] call (_data get "ask");
        }, [], ["OFF", "GOLD"] select _may] call LODESTAR_fnc_button;
        if (!_may) then {[_display, "side", [4, 31, _w - 8, 4], "Group leaders and people at a command post can start one.", 2.5, [ICE_DIM,1]] call LODESTAR_fnc_text};
        private _number = ([west, east, independent, civilian] find side group player) + 1;
        {
            if (_forEachIndex > 3) exitWith {};
            [_display, "side", [4, 37 + _forEachIndex * 6, _w * 0.6, 5], format ["Continue %1, %2", _x select WAR_NAME, [count (_x select WAR_OPS), "mission"] call LODESTAR_fnc_warCount], {
                ["CONTINUE", [_this select 0]] call (((_this select 1) getVariable "LODESTAR_data") get "ask");
            }, _x select WAR_ID, ["OFF", "NORMAL"] select _may] call LODESTAR_fnc_button;
        } forEach (_wars select {_x select WAR_SIDE == _number});
    };

    _war params ["", "_name", "", "_started", "", "_ops", "_fallen", "_next"];
    private _zones = [_war] call LODESTAR_fnc_warPlaces;
    if (!_same) then {
        private _tw = (_left - 2.8) / 3;
        {
            _x params ["_tab", "_label"];
            [_display, "page", [2 + _forEachIndex * (_tw + 0.6), 17, _tw, 4.6], _label, {
                params ["_tab", "_display"];
                private _data = _display getVariable "LODESTAR_data";
                _data set ["tab", _tab];
                _data set ["chosen", ""];
                call LODESTAR_fnc_refreshDevice;
            }, _tab, ["NORMAL", "ACTIVE"] select (_tab == _data get "tab")] call LODESTAR_fnc_button;
        } forEach [["PLACES", "Places"], ["OPS", "Missions"], ["FALLEN", "Fallen"]];
        _data set ["list", [_display, "page", [2, 22.6, _left, _h - 24.6], {
            params ["_chosen", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            _data set ["chosen", _chosen];
            // Our own suggestion goes with the place, typed words stay.
            private _edit = _data getOrDefault ["edit", controlNull];
            if (!isNull _edit && {(ctrlText _edit) select [0, 5] == "Take "}) then {_data set ["edit", controlNull]};
            call LODESTAR_fnc_refreshDevice;
        }] call LODESTAR_fnc_list];
    };
    private _held = {_x select 3 == "OURS"} count _zones;
    private _losses = 0;
    private _kills = 0;
    {_losses = _losses + (_x select OP_LOSSES); _kills = _kills + (_x select OP_KILLS)} forEach _ops;
    [_display, "side", [2, 7.6, _left, 4.6], _name, 3.8, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
    [_display, "side", [2, 12.2, _left, 4], format ["%1, %2 held, %3 lost, enemies down: %4", [count _ops, "mission"] call LODESTAR_fnc_warCount, [_held, "place"] call LODESTAR_fnc_warCount, _losses, _kills], 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;

    private _px = _left + 4;
    private _pw = _w - _px - 2;
    private _chosen = _data getOrDefault ["chosen", ""];
    [_display, "side", [_px, 7.6, _pw, _h - 9.6], [RAISED,1]] call LODESTAR_fnc_panel;
    private _ask = {["OFF", _this] select _may};
    switch (_data get "tab") do {
        case "PLACES": {
            // Places with a state first, then the other towns.
            private _rows = _zones apply {
                ([_x select 3] call LODESTAR_fnc_warLook) params ["_word", "_colour"];
                [_x select 0, _word, str (_x select 1), _colour]
            };
            {
                private _place = _x select 1;
                if (_zones findIf {_x select 1 distance2D _place < 20} < 0 && {count _rows < 90}) then {_rows pushBack [_x select 0, "", str (_place apply {round _x}), [ICE,1]]};
            } forEach LODESTAR_towns;
            if (_rows findIf {_x select 2 == _chosen} < 0) then {
                _chosen = if (_rows isEqualTo []) then {""} else {_rows select 0 select 2};
                _data set ["chosen", _chosen];
                (_data get "shown") set [5, _chosen];
            };
            [_data get "list", _rows, _chosen] call LODESTAR_fnc_fillList;
            private _zone = _zones select {str (_x select 1) == _chosen};
            private _town = LODESTAR_towns select {str ((_x select 1) apply {round _x}) == _chosen};
            private _thing = (_zone + _town) param [0, []];
            if (_thing isEqualTo []) exitWith {};
            private _state = if (_zone isEqualTo []) then {""} else {_thing select 3};
            [_display, "side", [_px + 1.5, 8.4, _pw - 3, 4.6], _thing select 0, 3.4, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
            [_display, "side", [_px + 1.5, 12.8, _pw - 3, 3.6], format ["Grid %1", mapGridPosition (_thing select 1)] + (if (_zone isEqualTo []) then {""} else {format [", since mission %1", _thing select 4]}), 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
            private _bw = (_pw - 4) / 2;
            {
                _x params ["_label", "_new"];
                [_display, "side", [_px + 2 + (_forEachIndex % 2) * _bw, 17.4 + floor (_forEachIndex / 2) * 5.4, _bw - 0.6, 4.8], _label, {
                    ["ZONE", _this select 0] call (((_this select 1) getVariable "LODESTAR_data") get "ask");
                }, [_thing select 0, _thing select 1, _thing select 2, _new], if (_new == _state) then {"ACTIVE"} else {"NORMAL" call _ask}] call LODESTAR_fnc_button;
            } forEach [["Ours", "OURS"], ["Enemy", "ENEMY"], ["Contested", "CONTESTED"], ["Not in play", ""]];
            [_display, "side", [_px + 1.5, 28.6, _pw - 3, 7], "A place that is not ours becomes ours when a player holds it for a minute without enemies.", 2.3, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
            [_display, "side", [_px + 2, _h - 25, _pw - 4, 5], [FIELD,1]] call LODESTAR_fnc_panel;
            private _edit = [_display, "side", "LODESTAR_Edit", [_px + 2.5, _h - 24.7, _pw - 5, 4.4]] call LODESTAR_fnc_create;
            _edit ctrlSetText (_data getOrDefault ["draft", ["Take " + (_thing select 0), _next select 0] select (_next select 0 != "")]);
            _edit ctrlSetTooltip "What comes next, for everyone";
            _data set ["edit", _edit];
            [_display, "side", [_px + 2, _h - 19.4, _pw - 4, 4.8], "Make this what's next", {
                private _data = (_this select 1) getVariable "LODESTAR_data";
                ["NEXT", [ctrlText (_data get "edit"), _this select 0]] call (_data get "ask");
            }, _thing select 1, "GOLD" call _ask] call LODESTAR_fnc_button;
            [_display, "side", [_px + 2, _h - 13.8, _pw - 4, 4.8], "Show on map", {
                params ["_place", "_display"];
                [_display, "HOLOCOM", createHashMapFromArray [["view", [_place, 1500]]]] call LODESTAR_fnc_showPage;
            }, _thing select 1] call LODESTAR_fnc_button;
            [_display, "side", [_px + 2, _h - 8.2, _pw - 4, 4.8], "Whole map on the holo table", {
                params ["_post"];
                private _index = (LODESTAR_posts select _post select POST_SCREENS) findIf {_x select SCR_SURFACE == TABLE_SURFACE};
                [player, _post, "VIEW", _index, [worldSize / 2, worldSize / 2, worldSize]] remoteExecCall ["LODESTAR_fnc_request", 2];
            }, _post, ["OFF", "NORMAL"] select (_post >= 0)] call LODESTAR_fnc_button;
        };
        case "OPS": {
            private _list = +_ops;
            reverse _list;
            if (_list findIf {str (_x select 0) == _chosen} < 0) then {
                _chosen = if (_list isEqualTo []) then {""} else {str (_list select 0 select 0)};
                _data set ["chosen", _chosen];
                (_data get "shown") set [5, _chosen];
            };
            [_data get "list", _list apply {[format ["%1. %2", _x select 0, (_x select 1) select [0, 22]], _x select 3, str (_x select 0)]}, _chosen] call LODESTAR_fnc_fillList;
            private _index = _list findIf {str (_x select 0) == _chosen};
            if (_index < 0) then {
                [_display, "side", [_px + 1.5, 9, _pw - 3, 9], "Nothing happened yet. This mission is written down as soon as something does.", 2.7, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
            } else {
                (_list select _index) params ["_number", "_title", "_world", "_date", "_minutes", "_lost", "_down", "_changes"];
                [_display, "side", [_px + 1.5, 8.4, _pw - 3, 4.6], format ["Mission %1", _number], 3.4, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
                private _lines = [_title, format ["%1, %2", _date, getText (configFile >> "CfgWorlds" >> _world >> "description")], [_minutes, "minute"] call LODESTAR_fnc_warCount, format ["%1 lost, enemies down: %2", _lost, _down], ""];
                {_lines pushBack format ["%1: %2", _x select 0, toLowerANSI (([_x select 1] call LODESTAR_fnc_warLook) select 0)]} forEach (_changes select [0, 8]);
                [_display, "side", [_px + 1.5, 13.4, _pw - 3, _h - 32], _lines joinString endl, 2.7, [ICE,1], "MULTI"] call LODESTAR_fnc_text;
            };
            private _sure = _data getOrDefault ["sure", false];
            [_display, "side", [_px + 2, _h - 13.8, _pw - 4, 4.8], "Leave this mission out", {
                ["LEAVE_OUT"] call (((_this select 1) getVariable "LODESTAR_data") get "ask");
            }, [], "NORMAL" call _ask] call LODESTAR_fnc_button;
            [_display, "side", [_px + 2, _h - 8.2, _pw - 4, 4.8], ["End this campaign", "Press again to end it"] select _sure, {
                private _data = (_this select 1) getVariable "LODESTAR_data";
                if (_data getOrDefault ["sure", false]) then {["END"] call (_data get "ask")};
                _data set ["sure", !(_data getOrDefault ["sure", false])];
                call LODESTAR_fnc_refreshDevice;
            }, [], (["NORMAL", "GOLD"] select _sure) call _ask] call LODESTAR_fnc_button;
        };
        default {
            private _list = +_fallen;
            reverse _list;
            [_data get "list", _list apply {[_x select 0, format ["Mission %1", _x select 1], str _x]}, ""] call LODESTAR_fnc_fillList;
            [_display, "side", [_px + 1.5, 8.4, _pw - 3, 4.6], "We remember", 3.4, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
            [_display, "side", [_px + 1.5, 13.4, _pw - 3, 20], if (_list isEqualTo []) then {"Nobody has fallen in this campaign."} else {format ["%1 fell since %2.", [count _list, "player"] call LODESTAR_fnc_warCount, _started]}, 2.7, [ICE,1], "MULTI"] call LODESTAR_fnc_text;
        };
    };
}];
