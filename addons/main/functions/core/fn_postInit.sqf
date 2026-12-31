// Runs on every machine at mission start. The server keeps the data, each player draws it.
if (isServer) then {
    if (isNil "LODESTAR_posts") then {LODESTAR_posts = []};
    if (isNil "LODESTAR_cameras") then {LODESTAR_cameras = []};
    LODESTAR_store = createHashMap;
    LODESTAR_nextRecord = 1;
    LODESTAR_squads = [];
    LODESTAR_timersEnded = [];
    [{call LODESTAR_fnc_kitTick}, 1] call CBA_fnc_addPerFrameHandler;
    // The campaigns of this server, from earlier missions.
    LODESTAR_wars = +(profileNamespace getVariable ["LODESTAR_wars", []]);
    LODESTAR_warNow = createHashMap;
    LODESTAR_warHeld = createHashMap;
    LODESTAR_warDirty = false;
    LODESTAR_warPending = false;
    LODESTAR_warSaveAt = 30;
    if (LODESTAR_wars isNotEqualTo []) then {publicVariable "LODESTAR_wars"};
    [{call LODESTAR_fnc_warTick}, 10] call CBA_fnc_addPerFrameHandler;
    addMissionEventHandler ["EntityKilled", {_this call LODESTAR_fnc_warLoss}];
    // The last minutes count too.
    {addMissionEventHandler [_x, {LODESTAR_warDirty = LODESTAR_warDirty || {LODESTAR_warPending} || {count LODESTAR_warNow > 0}; call LODESTAR_fnc_warSave}]} forEach ["Ended", "MPEnded"];
    LODESTAR_boxes = [];
    LODESTAR_replays = [];
    LODESTAR_tapes = createHashMap;
    LODESTAR_boxCount = 0;
    LODESTAR_tapeQueue = [];
    LODESTAR_tapeNext = 0;
    LODESTAR_tapeShare = 1;
    [{call LODESTAR_fnc_tapeTick}, 0.1] call CBA_fnc_addPerFrameHandler;
    addMissionEventHandler ["EntityKilled", {_this call LODESTAR_fnc_tapeKilled}];
    if (isNil "LODESTAR_sensors") then {LODESTAR_sensors = []};
    [{call LODESTAR_fnc_sensorTick; call LODESTAR_fnc_callServer; call LODESTAR_fnc_squadTick; call LODESTAR_fnc_tapeServer}, 2] call CBA_fnc_addPerFrameHandler;
};
[{call LODESTAR_fnc_callPose}, 0.1] call CBA_fnc_addPerFrameHandler;
if (!hasInterface) exitWith {};

LODESTAR_seenPosts = [];
LODESTAR_tracks = [];
LODESTAR_vehicles = [];
LODESTAR_lastChannel = "ALL";
LODESTAR_feeds = [];
LODESTAR_feedCount = 0;
LODESTAR_toasts = [];
LODESTAR_unread = createHashMap;
LODESTAR_records = createHashMap;
LODESTAR_side = sideUnknown;
LODESTAR_tables = [];
LODESTAR_holos = [];
LODESTAR_blips = [];
LODESTAR_goals = [];
LODESTAR_flightOn = false;
LODESTAR_nextCallsign = 0;
LODESTAR_liveScreens = [];
LODESTAR_infoHidden = false;
LODESTAR_route = -1;
LODESTAR_routeAt = 0;
LODESTAR_routeBack = false;
LODESTAR_nav = [];
LODESTAR_lastSeat = "";
LODESTAR_layoutPreview = "";
LODESTAR_layoutVersion = 0;
LODESTAR_visrOn = false;
LODESTAR_prop = objNull;
LODESTAR_propUsed = false;
LODESTAR_worn = [];
LODESTAR_wornProbe = objNull;
LODESTAR_wornSamples = [];
LODESTAR_wornFit = [];
LODESTAR_wornWish = [];
LODESTAR_wornFailed = 0;
LODESTAR_photos = [];
LODESTAR_photoCount = 0;
LODESTAR_dressed = [];
LODESTAR_ownHuds = createHashMap;
LODESTAR_aside = 0;
LODESTAR_asideRight = 0;
LODESTAR_nextLive = 0;
LODESTAR_identify = [-1, 0];
LODESTAR_threatShown = [sideUnknown, 0];
LODESTAR_lastCount = 99;
LODESTAR_zone = [];
LODESTAR_fleetSeen = [];
LODESTAR_callsKnown = createHashMap;
LODESTAR_nextSpot = 0;
LODESTAR_callMenu = [];
LODESTAR_holoMen = createHashMap;
LODESTAR_nextRing = 0;
LODESTAR_picks = [];
LODESTAR_drone = [];
LODESTAR_droneActions = [];
LODESTAR_warKnown = [];
LODESTAR_tapeShown = [-1, 0];
LODESTAR_aim = [];
LODESTAR_squad = grpNull;
LODESTAR_actionBody = objNull;
LODESTAR_actionPick = [-1, ""];

[{call LODESTAR_fnc_tick}, 0.5] call CBA_fnc_addPerFrameHandler;
[{call LODESTAR_fnc_feedFrame; call LODESTAR_fnc_hudFrame; call LODESTAR_fnc_followFrame}, 0] call CBA_fnc_addPerFrameHandler;
addMissionEventHandler ["Draw3D", {
    call LODESTAR_fnc_drawWorld;
    call LODESTAR_fnc_drawTable;
    call LODESTAR_fnc_tableAim;
    call LODESTAR_fnc_drawNumbers;
    call LODESTAR_fnc_drawLanding;
    call LODESTAR_fnc_callFrame;
}];

if (!isNil "ace_interact_menu_fnc_createAction") then {
    private _action = ["LODESTAR_open", "Lodestar", "\x\lodestar\addons\main\ui\emblem_ca.paa", {[] call LODESTAR_fnc_openDevice}, {[player] call LODESTAR_fnc_deviceKind != ""}] call ace_interact_menu_fnc_createAction;
    ["CAManBase", 1, ["ACE_SelfActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;
};

// ACE's arsenal gets a Lodestar button of its own, above Misc. Items.
if (!isNil "ace_arsenal_fnc_addRightPanelButton") then {
    private _slot = [["LODESTAR_Tablet", "LODESTAR_Handheld", "LODESTAR_Sensor"], "Lodestar", "\x\lodestar\addons\main\ui\emblem_ca.paa"] call ace_arsenal_fnc_addRightPanelButton;
    if (_slot < 0) then {diag_log text "[Lodestar] ACE arsenal: no free button, the items stay under Misc. Items"};
};
