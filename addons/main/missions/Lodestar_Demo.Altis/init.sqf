// No saved games here: a save keeps the scripts of the version it was made with, also after an update.
enableSaving [false, false];
// Builds the demo by script, which also shows mission makers how to use Lodestar without modules.
if (hasInterface) then {
    [] spawn {
        waitUntil {!isNull player};
        private _give = {
            params ["_unit"];
            _unit addItem "LODESTAR_Handheld"; // on the left forearm
            if (leader group _unit == _unit) then {_unit addItem "LODESTAR_Tablet"};
        };
        [player] call _give;
        // Two motion sensors to place yourself, from the Sensors page.
        for "_i" from 1 to 2 do {player addItem "LODESTAR_Sensor"};
        player setVariable ["demo_give", _give];
        player addEventHandler ["Respawn", {
            params ["_unit", "_corpse"];
            [_unit] call (_corpse getVariable ["demo_give", {}]);
        }];
    };
};
if (!isServer) exitWith {};

// The west side of the Almyra salt flat on Altis: open and level, no buildings or trees within 250 m.
private _origin = [22830, 18400, 0];
// Physics stays off for the furniture. Otherwise things that touch each other are thrown across the field.
private _put = {
    params ["_class", "_offset", ["_direction", 0], ["_height", 0]];
    private _object = createVehicle [_class, _origin vectorAdd _offset, [], 0, "CAN_COLLIDE"];
    _object enableSimulationGlobal false;
    _object setDir _direction;
    _object setPosATL (_origin vectorAdd _offset vectorAdd [0, 0, _height]);
    _object
};

// isNil runs the whole block within one frame, so nothing has time to collide.
isNil {

// The spot is empty, but should the map have a stone or a bush here, it goes away.
{_x hideObjectGlobal true} forEach nearestTerrainObjects [_origin vectorAdd [1, 2, 0], [], 30, false];
{["Land_ClutterCutter_large_F", _x] call _put} forEach [[-2, 1, 0], [4, 1, 0]];

private _desk = ["Land_CampingTable_F", [-2.5, 0, 0], 180] call _put;
private _laptop = ["Land_Laptop_unfolded_F", [-2.5, 0, 0], 0, 0.82] call _put;
// A tablet anyone can walk up to.
["LODESTAR_PropTablet", [-3.1, -0.05, 0], 0, 0.82] call _put;
private _left = ["Land_TripodScreen_01_large_F", [-1, 4, 0], 180] call _put;
private _right = ["Land_TripodScreen_01_large_F", [1.5, 4, 0], 180] call _put;
if (isClass (configFile >> "CfgVehicles" >> "OPTRE_holotable_sm")) then {
    // OPTRE's holo table gets the 3D terrain by itself.
    private _table = ["OPTRE_holotable_sm", [4, 0, 0], 0] call _put;
    _table setVariable ["LODESTAR_tableMetres", 2500];
    private _board = ["OPTRE_Smartboard_F", [5, 4.5, 0], 180] call _put;
    ["Firebase Tern", west, [_laptop, _left, _right, _table, _board]] call LODESTAR_fnc_createPost;
} else {
    private _table = ["Land_CampingTable_F", [3.5, 0, 0], 0] call _put;
    // Two tables side by side, so the square of terrain fits on top.
    (0 boundingBoxReal _table) params ["_low", "_high"];
    private _wide = (_high select 0) - (_low select 0);
    private _deep = (_high select 1) - (_low select 1);
    ["Land_CampingTable_F", [3.5, _deep, 0], 0] call _put;
    private _mark = ["Land_HelipadEmpty_F", [3.5, _deep / 2, 0], 0, 0.85] call _put;
    _mark setVariable ["LODESTAR_tableSize", 0.9 * (_wide min (2 * _deep))];
    _mark setVariable ["LODESTAR_tableMetres", 2500];
    ["Firebase Tern", west, [_laptop, _left, _right, _table], [_mark]] call LODESTAR_fnc_createPost;
};

private _camera = ["Land_HelipadEmpty_F", [-8, -8, 0], 45, 5] call _put;
[_camera, "Main gate", west, -20] call LODESTAR_fnc_createCamera;
};

// Zeus for the first player, to try the Lodestar modules (Y opens it).
[] spawn {
    waitUntil {sleep 1; allPlayers isNotEqualTo []};
    private _zeus = (createGroup sideLogic) createUnit ["ModuleCurator_F", [0, 0, 0], [], 0, "NONE"];
    _zeus setVariable ["Addons", 3, true];
    _zeus addCuratorAddons (("true" configClasses (configFile >> "CfgPatches")) apply {configName _x});
    (allPlayers select 0) assignCurator _zeus;
};

// A drone in a circle overhead.
private _drone = createVehicle ["B_UAV_02_F", _origin vectorAdd [0, 500, 400], [], 0, "FLY"];
createVehicleCrew _drone;
private _crew = group driver _drone;
_crew setGroupIdGlobal ["Wisp 3"];
_drone flyInHeight 400;
private _circle = _crew addWaypoint [_origin, 0];
_circle setWaypointType "LOITER";
_circle setWaypointLoiterRadius 700;

// An armed ground drone beside the command post with targets to shoot at, and a small quadcopter. For the Drones page.
{
    _x params ["_class", "_offset", "_name"];
    private _robot = createVehicle [_class, _origin vectorAdd _offset, [], 0, "NONE"];
    _robot setDir 90;
    createVehicleCrew _robot;
    (group driver _robot) setGroupIdGlobal [_name];
} forEach [["B_UGV_01_rcws_F", [20, 12, 0], "Wisp 4"], ["B_UAV_01_F", [14, 18, 0], "Wisp 5"]];
{
    private _target = createVehicle ["TargetP_Inf_F", _origin vectorAdd _x, [], 0, "CAN_COLLIDE"];
    _target setDir 270;
} forEach [[75, 5, 0], [77, 12, 0], [75, 20, 0]];

// A patrol and a vehicle, so the map has something to follow.
private _patrol = [_origin vectorAdd [150, 60, 0], west, ["B_Soldier_TL_F", "B_Soldier_F", "B_medic_F", "B_soldier_AR_F"]] call BIS_fnc_spawnGroup;
_patrol setGroupIdGlobal ["Raven 1-3"];
[_patrol, _origin vectorAdd [150, 60, 0], 200] call BIS_fnc_taskPatrol;
// Its leader calls the command post as a hologram, a minute after the start and every five minutes after that.
[_patrol] spawn {
    params ["_patrol"];
    sleep 60;
    while {units _patrol findIf {alive _x} >= 0} do {
        [leader _patrol, 0] call LODESTAR_fnc_startCall;
        sleep 300;
    };
};
private _truck = createVehicle ["B_MRAP_01_F", _origin vectorAdd [-60, 30, 0], [], 10, "NONE"];
createVehicleCrew _truck;
(group driver _truck) setGroupIdGlobal ["Anvil 2"];

// Two enemies who walk up and down past a motion sensor, and an enemy car to mark. They don't fight.
["LODESTAR_PropSensor", [-160, -120, 0]] call _put;
private _walkers = [_origin vectorAdd [-190, -120, 0], east, ["O_Soldier_F", "O_Soldier_F"]] call BIS_fnc_spawnGroup;
private _car = createVehicle ["O_MRAP_02_F", _origin vectorAdd [-230, -60, 0], [], 10, "NONE"];
createVehicleCrew _car;
{
    removeAllWeapons _x;
    _x allowDamage false;
    _x disableAI "AUTOCOMBAT";
    _x setCaptive true; // friends leave them alone. The side of their group still counts as enemy for Lodestar.
} forEach (units _walkers + crew _car);
_walkers setBehaviour "CARELESS";
_walkers setSpeedMode "LIMITED";
private _back = _walkers addWaypoint [_origin vectorAdd [-130, -120, 0], 0];
_back setWaypointTimeout [20, 25, 30];
private _again = _walkers addWaypoint [_origin vectorAdd [-190, -120, 0], 0];
_again setWaypointTimeout [20, 25, 30];
(_walkers addWaypoint [_origin vectorAdd [-190, -120, 0], 0]) setWaypointType "CYCLE";

// The mission maker kit in a script: hack this terminal and three things happen. In the editor you do the same with modules.
private _terminal = ["Land_DataTerminal_01_F", [9, -9, 0], 200] call _put;
[_terminal, "Hack the enemy terminal", 6, 0, false, {
    [0, "Terminal hacked. Enemy depot found, reinforcements in one minute."] call LODESTAR_fnc_kitDo;
    [3, "Enemy depot", 0, 0, [22830 - 230, 18400 - 60, 0]] call LODESTAR_fnc_kitDo;
    [5, "Reinforcements", 60] call LODESTAR_fnc_kitDo;
}] call LODESTAR_fnc_kitAddHack;

// A soldier who watches those enemies, walks back and falls near the command post. Their recorder shows it all.
private _scout = [_origin vectorAdd [-105, -95, 0], west, ["B_Soldier_F"]] call BIS_fnc_spawnGroup;
_scout setGroupIdGlobal ["Raven 1-4"];
_scout setBehaviour "SAFE";
(leader _scout) setDir 250;
[_scout, _origin] spawn {
    params ["_scout", "_origin"];
    private _unit = leader _scout;
    _unit setCombatMode "BLUE";
    sleep 25;
    _scout addWaypoint [_origin vectorAdd [-28, -26, 0], 0];
    _unit setSpeedMode "NORMAL";
    waitUntil {sleep 1; !alive _unit || {_unit distance2D (_origin vectorAdd [-28, -26, 0]) < 6} || {time > 180}};
    if (alive _unit) then {_unit setDamage 0.5};
    sleep 3;
    _unit setDamage 1;
};

// An empty helicopter to try the flight display, and a flight path to follow.
createVehicle ["B_Heli_Light_01_F", _origin vectorAdd [0, -40, 0], [], 15, "NONE"];
if (hasInterface) then {
    [] spawn {
        waitUntil {sleep 1; !isNull player && {alive player} && {time > 3}};
        ["LINE", [[[22860, 18590], [22600, 19250], [22000, 19700], [21500, 18900], [22100, 18100], [22830, 18340]], "gold", "route"]] call LODESTAR_fnc_send;
    };
};

// With OPTRE loaded: one of each of its best-known vehicles, to see their symbols on the map.
if (isClass (configFile >> "CfgPatches" >> "OPTRE_Core")) then {
    private _classes = "getNumber (_x >> 'scope') == 2 && {getNumber (_x >> 'side') == 1} && {(toLowerANSI configName _x) select [0, 6] == 'optre_'}" configClasses (configFile >> "CfgVehicles");
    {
        _x params ["_words", "_name"];
        private _index = _classes findIf {
            private _text = toLowerANSI (configName _x + " " + getText (_x >> "displayName"));
            configName _x isKindOf "AllVehicles" && {!(configName _x isKindOf "Man")} && {!(configName _x isKindOf "StaticWeapon")} && {_words findIf {_x in _text} >= 0}
        };
        if (_index >= 0) then {
            private _vehicle = createVehicle [configName (_classes select _index), _origin vectorAdd [60 + _forEachIndex * 60, -40, 0], [], 20, "NONE"];
            createVehicleCrew _vehicle;
            private _group = createGroup [west, true];
            crew _vehicle joinSilent _group;
            _group setGroupIdGlobal [_name];
        };
    } forEach [[["pelican"], "Kestrel 1"], [["falcon"], "Kestrel 2"], [["hornet"], "Kestrel 3"], [["warthog", "m12 "], "Anvil 3"], [["scorpion", "m808"], "Anvil 4"], [["mongoose", "m274"], "Anvil 5"], [["longsword"], "Kestrel 4"]];
};
