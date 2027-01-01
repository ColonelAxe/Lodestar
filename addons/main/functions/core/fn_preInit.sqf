// Settings every machine needs before the mission starts.
private _category = "Lodestar";

// The server decides these for everyone.
["LODESTAR_everyone", "CHECKBOX", ["Everyone can open Lodestar", "Off: players need a tablet or wrist terminal, or a crew seat in a vehicle."], _category, false, 1] call CBA_fnc_addSetting;
["LODESTAR_trackAll", "CHECKBOX", ["Show all friendly groups", "Off: only crewed vehicles and groups that carry a device."], _category, true, 1] call CBA_fnc_addSetting;
["LODESTAR_ordersByAll", "CHECKBOX", ["Everyone can give orders", "Off: only group leaders."], _category, false, 1] call CBA_fnc_addSetting;
["LODESTAR_aiOrders", "CHECKBOX", ["Orders move AI groups", "An order to a group without players also gives that group a waypoint."], _category, false, 1] call CBA_fnc_addSetting;
["LODESTAR_tableOrders", "LIST", ["Command squads from the 3D table", "Point at a squad on the table, then at a place. Squads without players go there."], _category, [[0, 1, 2], ["Nobody", "Group leaders", "Everyone at the command post"], 2], 1] call CBA_fnc_addSetting;
["LODESTAR_blackBox", "LIST", ["Black box recorders", "Helmets remember the last minutes. After someone falls, bring their recorder to a command post to see what happened."], _category, [[0, 1, 2], ["Off", "Players", "Players and their side's AI"], 2], 1] call CBA_fnc_addSetting;
["LODESTAR_blackBoxMinutes", "SLIDER", ["Black box length", "How many minutes a recorder remembers."], _category, [1, 5, 3, 0], 1] call CBA_fnc_addSetting;
["LODESTAR_boxMarks", "CHECKBOX", ["Fallen recorders on the map", "Shows where recorders of your own side still wait."], _category, true, 1] call CBA_fnc_addSetting;
["LODESTAR_droneControl", "LIST", ["Take control of drones", "Fly drones of your own side and use their guns from a tablet or wrist terminal, or send them somewhere on the map."], _category, [[0, 1, 2], ["Nobody", "Group leaders", "Everyone with a device"], 2], 1] call CBA_fnc_addSetting;
["LODESTAR_allowWorld", "CHECKBOX", ["Allow names and markers in the world", "Off: no floating names or objective markers for anyone."], _category, true, 1] call CBA_fnc_addSetting;

["LODESTAR_normalMap", "CHECKBOX", ["Drawings on the normal map", "Shared markers, lines, orders and contacts also show on the normal map (M), for players with a device."], _category, true, 1] call CBA_fnc_addSetting;

["LODESTAR_sensorRange", "SLIDER", ["Motion sensor range", "How far a sensor feels movement, in metres."], _category, [10, 200, 50, 0], 1] call CBA_fnc_addSetting;

// The start-up sequence. Everyone chooses for themselves, unless the server fixes a choice.
LODESTAR_bootClocks = createHashMap;
LODESTAR_postHandler = -1;
private _looks = call LODESTAR_fnc_bootThemes;
private _starting = ["Lodestar", "Start-up sequence"];
["LODESTAR_bootOn", "CHECKBOX", ["Play the start-up sequence", "The first time you open Lodestar in a mission."], _starting, true] call CBA_fnc_addSetting;
["LODESTAR_bootLength", "SLIDER", ["Length in seconds", "The whole sequence."], _starting, [2, 10, 5, 1]] call CBA_fnc_addSetting;
["LODESTAR_bootLogin", "CHECKBOX", ["Identity screen", "Shows your name, unit, rank and service number."], _starting, true] call CBA_fnc_addSetting;
["LODESTAR_bootScan", "CHECKBOX", ["Scanning line", "A faint line that moves over the screen."], _starting, true] call CBA_fnc_addSetting;
["LODESTAR_bootSound", "CHECKBOX", ["Start-up sounds", "Needs the sounds in Lodestar's own settings too."], _starting, true] call CBA_fnc_addSetting;
["LODESTAR_bootSkipOn", "CHECKBOX", ["Can be skipped", "With Space, Enter or the Skip button."], _starting, true] call CBA_fnc_addSetting;
["LODESTAR_bootRespawn", "CHECKBOX", ["Again after a respawn", "A new body gets a device that still has to start."], _starting, false] call CBA_fnc_addSetting;
["LODESTAR_bootPosts", "CHECKBOX", ["Command posts start up too", "Their panel, and their screens when you first come near."], _starting, true] call CBA_fnc_addSetting;
["LODESTAR_bootLook", "LIST", ["Look", "The colours and texts. Automatic: Star Wars when 3AS or Legion Studios is loaded, also beside OPTRE. Otherwise UNSC."], _starting, [["AUTO"] + (_looks apply {_x get "id"}), ["Automatic"] + (_looks apply {_x get "label"}), 0]] call CBA_fnc_addSetting;
["LODESTAR_bootName", "EDITBOX", ["Name of your unit", "Shows at the top of the start-up instead of the army, for example 501st Legion. Empty: the name that belongs to the look."], _starting, ""] call CBA_fnc_addSetting;

if (!hasInterface) exitWith {};

// The terminal on the arm. The last five are for suits with an unusual arm.
private _wrist = ["Lodestar", "Wrist terminal"];
["LODESTAR_wornOn", "CHECKBOX", ["Show it on the arm", "On the left forearm of everyone who carries one."], _wrist, true] call CBA_fnc_addSetting;
["LODESTAR_wornTurn", "SLIDER", ["Turn around the arm", "In degrees, if the screen doesn't face away from the arm."], _wrist, [-180, 180, 0, 0]] call CBA_fnc_addSetting;
["LODESTAR_wornSlide", "SLIDER", ["Move along the arm", "In centimetres. More is closer to the hand."], _wrist, [-15, 15, 0, 0]] call CBA_fnc_addSetting;
["LODESTAR_wornSide", "SLIDER", ["Move across the arm", "In centimetres. More is toward the top of the screen."], _wrist, [-10, 10, 0, 0]] call CBA_fnc_addSetting;
["LODESTAR_wornLift", "SLIDER", ["Off the arm", "In centimetres. More is further away from the arm, less sinks into it."], _wrist, [-10, 10, 0, 0]] call CBA_fnc_addSetting;
["LODESTAR_wornSize", "SLIDER", ["Bigger or smaller", "In percent, for thick sleeves or armour. Spartan armour already gets a bigger one."], _wrist, [-30, 80, 0, 0]] call CBA_fnc_addSetting;

// Keys. K is 37 in the game's key table.
["Lodestar", "LODESTAR_open", ["Open or close device", "Opens your tablet or wrist terminal."], {
    if (isNull player || {!isNull curatorCamera}) exitWith {false};
    // While you control a drone, the same key gives you back your own body and the tablet.
    if (LODESTAR_drone isNotEqualTo []) exitWith {[true] call LODESTAR_fnc_droneLeave; true};
    [] call LODESTAR_fnc_openDevice;
    true
}, "", [37, [true, false, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_wrist", ["Open or close wrist terminal", "Opens the one on your arm, also when you carry a tablet."], {
    if (isNull player || {!isNull curatorCamera} || {LODESTAR_drone isNotEqualTo []}) exitWith {false};
    if !("LODESTAR_Handheld" in items player) exitWith {false};
    ["", createHashMap, true] call LODESTAR_fnc_openDevice;
    true
}, "", [36, [true, false, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_hud", ["HUD on or off", "Hides everything Lodestar puts in your view."], {
    ["hud", !(["hud"] call LODESTAR_fnc_pref)] call LODESTAR_fnc_setPref;
    true
}, "", [37, [false, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_accept", ["Accept order or answer a call", "Accepts the newest order for your group. At a command post it answers a hologram call first."], {
    if (call LODESTAR_fnc_callAnswer) exitWith {true};
    private _orders = ["ORDER"] call LODESTAR_fnc_records select {_x select 5 select 0 == group player && {_x select 5 select 5 == "NEW"}};
    if (_orders isEqualTo []) exitWith {false};
    ["ORDER_STATE", [_orders select -1 select 0, "ACCEPTED"]] call LODESTAR_fnc_send;
    playSound "LODESTAR_accept";
    true
}, "", [37, [false, false, true]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_range", ["Small map range", "Switches between 100, 250, 500 and 1000 metres."], {
    private _ranges = [100, 250, 500, 1000];
    private _next = _ranges select (((_ranges find (["range"] call LODESTAR_fnc_pref)) + 1) % 4);
    ["range", _next] call LODESTAR_fnc_setPref;
    true
}, "", [37, [false, true, true]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_editMap", ["Quick map to draw on", "Opens a small map in the corner and gives it the mouse. Same key or Escape closes it."], {
    if (isNull player || {!isNull curatorCamera}) exitWith {false};
    ["QUICK"] call LODESTAR_fnc_openDevice;
    true
}, "", [50, [true, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_photo", ["Take a photo", "Keeps what you see now. Send it from the Photos page, or with a contact report."], {
    if (isNull player || {!isNull curatorCamera} || {dialog}) exitWith {false};
    call LODESTAR_fnc_takePhoto;
    true
}, "", [25, [true, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_mark", ["Mark the enemy you aim at", "Puts it on everyone's map. Works through a gun sight or a drone too."], {
    if (isNull player || {!isNull curatorCamera} || {dialog}) exitWith {false};
    call LODESTAR_fnc_laserMark;
    true
}, "", [20, [true, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_land", ["Landing zone where you look", "For pilots. Press again to end it."], {
    if !(objectParent player isKindOf "Air") exitWith {false};
    call LODESTAR_fnc_landingLook;
    true
}, "", [35, [true, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_layout", ["Change the HUD layout", "Move, resize and hide the parts of your visor."], {
    if (isNull player || {!isNull curatorCamera}) exitWith {false};
    ["LAYOUT"] call LODESTAR_fnc_openDevice;
    true
}, "", [38, [true, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_cockpitKey", ["Cockpit screen on or off", "The small moving map in a vehicle."], {
    if (objectParent player isEqualTo objNull) exitWith {false};
    ["cockpit", !(["cockpit"] call LODESTAR_fnc_pref)] call LODESTAR_fnc_setPref;
    true
}, "", [37, [true, false, true]]] call CBA_fnc_addKeybind;
{
    _x params ["_name", "_label", "_key", "_code"];
    ["Lodestar", _name, [_label, "For the cockpit screen and the Flight page."], _code, "", [_key, [false, true, false]]] call CBA_fnc_addKeybind;
} forEach [
    ["LODESTAR_zoomIn", "Cockpit screen: closer", 201, {if (isNull objectParent player) exitWith {false}; [-1] call LODESTAR_fnc_cockpitZoom; true}],
    ["LODESTAR_zoomOut", "Cockpit screen: farther", 209, {if (isNull objectParent player) exitWith {false}; [1] call LODESTAR_fnc_cockpitZoom; true}],
    ["LODESTAR_nextPoint", "Flight path: next point", 207, {if (LODESTAR_route < 0) exitWith {false}; LODESTAR_routeAt = LODESTAR_routeAt + 1; call LODESTAR_fnc_navigate; true}],
    ["LODESTAR_lastPoint", "Flight path: previous point", 199, {if (LODESTAR_route < 0) exitWith {false}; LODESTAR_routeAt = LODESTAR_routeAt - 1; call LODESTAR_fnc_navigate; true}]
];
["Lodestar", "LODESTAR_droneSeat", ["Drone: from flying to its guns, and back", "While you control a drone. The key that opens your device lets go of it."], {
    if (LODESTAR_drone isEqualTo []) exitWith {false};
    LODESTAR_drone params ["_drone", "_role"];
    [_drone, ["DRIVER", "GUNNER"] select (_role == "DRIVER")] call LODESTAR_fnc_droneTake;
    true
}, "", [32, [true, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_chat", ["Open chat, or reply", "Opens the conversation of the newest message."], {
    if (isNull player || {!isNull curatorCamera}) exitWith {false};
    ["COMMS", createHashMapFromArray [["channel", LODESTAR_lastChannel], ["focus", true]]] call LODESTAR_fnc_openDevice;
    true
}, "", [37, [true, true, false]]] call CBA_fnc_addKeybind;
["Lodestar", "LODESTAR_table", ["3D table: choose or send", "Point at a squad on the table and press it, then point at a place and press it again."], {
    [""] call LODESTAR_fnc_tableOrder
}, "", [34, [true, true, false]]] call CBA_fnc_addKeybind;
