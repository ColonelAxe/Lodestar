#include "..\..\shared.hpp"
// Twice a second on each player's machine.
if (isNull player) exitWith {};

// First run, or the player changed side: ask the server for what this side knows.
if (side group player != LODESTAR_side && {alive player}) then {
    LODESTAR_side = side group player;
    LODESTAR_records = createHashMap;
    LODESTAR_unread = createHashMap;
    [player] remoteExecCall ["LODESTAR_fnc_sync", 2];
};

// The callsign from Settings. Sent again when it did not arrive, and after joining a new mission.
private _wanted = ["callsign"] call LODESTAR_fnc_pref;
if (alive player && {player getVariable ["LODESTAR_callsign", ""] != _wanted} && {diag_tickTime > LODESTAR_nextCallsign}) then {
    LODESTAR_nextCallsign = diag_tickTime + 5;
    ["CALLSIGN", [_wanted]] call LODESTAR_fnc_send;
};

// Pings fade after 20 seconds.
{
    private _record = LODESTAR_records get _x;
    if (_record select REC_KIND in ["PING", "ALERT"] && {CBA_missionTime - (_record param [6, 0]) > ([20, 60] select (_record select REC_KIND == "ALERT"))}) then {LODESTAR_records deleteAt _x};
} forEach keys LODESTAR_records;

// Shared markers and lines also show on the normal map (M). The handler is lost when a saved game loads.
LODESTAR_showOnMap = missionNamespace getVariable ["LODESTAR_normalMap", true] && {[player] call LODESTAR_fnc_deviceKind != ""};
private _mainMap = (findDisplay 12) displayCtrl 51;
if (!isNull _mainMap && {!(_mainMap getVariable ["LODESTAR_normalMap", false])}) then {
    _mainMap setVariable ["LODESTAR_normalMap", true];
    _mainMap setVariable ["LODESTAR_symbolSize", 26];
    _mainMap ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
};

private _screens = [];
LODESTAR_liveScreens = [];
LODESTAR_tables = [];
{
    private _post = _x;
    [_post] call LODESTAR_fnc_announce;
    private _power = if (_post select POST_NAME == "") then {"ON"} else {[_post] call LODESTAR_fnc_postPower};
    {
        private _object = _x select SCR_OBJECT;
        if (!isNull _object) then {
            private _distance = player distance _object;
            if (_x select SCR_SURFACE == TABLE_SURFACE) then {
                if (_distance < TABLE_DISTANCE && {_x select SCR_CONTENT == "MAP"}) then {
                    // The 3D table shows its terrain once the command post has started.
                    if (_power == "WAIT" && {_post select POST_SIDE in [sideUnknown, side group player]}) then {
                        [_post] call LODESTAR_fnc_startPost;
                        _power = "BOOT";
                    };
                    if (_power in ["ON", "WAIT"]) then {LODESTAR_tables pushBack [_distance, _forEachIndex, _post]};
                };
            } else {
                if (alive _object && {_distance < VIEW_DISTANCE}) then {_screens pushBack [_distance, _forEachIndex, _post]};
            };
        };
    } forEach (_post select POST_SCREENS);
} forEach (missionNamespace getVariable ["LODESTAR_posts", []]);

private _device = uiNamespace getVariable ["LODESTAR_device", displayNull];
private _showHud = ["hud"] call LODESTAR_fnc_pref;
if (_showHud || {!isNull _device} || {_screens isNotEqualTo []} || {LODESTAR_tables isNotEqualTo []}) then {
    call LODESTAR_fnc_updateTracks;
};

// Nearest first, so the limits on live pictures drop the farthest screens.
_screens = [_screens, [], {_x select 0}, "ASCEND"] call BIS_fnc_sortBy;
{[_x select 2, _x select 1, _x select 0] call LODESTAR_fnc_updateScreen} forEach (_screens select [0, MAX_LIVE]);

call LODESTAR_fnc_navigate;
call LODESTAR_fnc_threatTick;
call LODESTAR_fnc_timerTick;
call LODESTAR_fnc_callTick;
call LODESTAR_fnc_tableActions;
call LODESTAR_fnc_tapeActions;
call LODESTAR_fnc_warNews;
call LODESTAR_fnc_kitActions;
call LODESTAR_fnc_droneTick;
call LODESTAR_fnc_landingTick;
call LODESTAR_fnc_propTick;
call LODESTAR_fnc_wornTick;
call LODESTAR_fnc_restoreScreens;
call LODESTAR_fnc_refreshDevice;
call LODESTAR_fnc_hudTick;

// Holograms that were not placed for a second belong to a table or vehicle that is gone.
LODESTAR_holos = LODESTAR_holos select {
    private _keep = diag_tickTime - (_x select 5) < 1 && {!isNull (_x select 0)} && {!isNull (_x select 1)};
    if (!_keep) then {deleteVehicle (_x select 2)};
    _keep
};
