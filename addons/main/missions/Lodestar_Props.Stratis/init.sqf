// No saved games here: a save keeps the scripts of the version it was made with, also after an update.
enableSaving [false, false];
// Lines up every OPTRE prop that may hold a picture and puts Lodestar on it. The class name floats above each one.
if (hasInterface) then {
    [] spawn {
        waitUntil {!isNull player && {time > 0}};
        player addItem "LODESTAR_Tablet";
        if (!isClass (configFile >> "CfgPatches" >> "OPTRE_Core")) then {
            systemChat "Lodestar: OPTRE_Core was not found. Load OPTRE to see its props here.";
        };
        addMissionEventHandler ["Draw3D", {
            {
                private _prop = _x;
                if (!isNull _prop && {player distance _prop < 12}) then {
                    drawIcon3D ["", [0.86, 0.96, 1, 1], _prop modelToWorldVisual [0, 0, 1.6], 0, 0, 0, typeOf _prop, 2, 0.032, "RobotoCondensed", "center"];
                };
            } forEach (missionNamespace getVariable ["demo_props", []]);
        }];
    };
};
if (!isServer) exitWith {};

private _origin = [1870, 5512, 0];
private _classes = ["OPTRE_"] call LODESTAR_fnc_listProps;
demo_props = [];
// Rows of 12, spaced by the real size of each prop. Physics stays off, so nothing is pushed around.
isNil {
    private _east = 0;
    private _north = 0;
    private _depth = 0;
    {
        _x params ["_class"];
        if (_forEachIndex % 12 == 0 && {_forEachIndex > 0}) then {
            _east = 0;
            _north = _north + _depth + 4;
            _depth = 0;
        };
        private _prop = createVehicle [_class, [0, 0, 0], [], 0, "CAN_COLLIDE"];
        if (!isNull _prop) then {
            _prop enableSimulationGlobal false;
            (0 boundingBoxReal _prop) params ["_low", "_high"];
            private _width = ((_high select 0) - (_low select 0)) max 1;
            private _long = ((_high select 1) - (_low select 1)) max 1;
            _prop setDir 180;
            _prop setPosATL (_origin vectorAdd [_east + _width / 2 - 25, _north + _long / 2, 0]);
            _east = _east + _width + 2;
            _depth = _depth max _long;
            demo_props pushBack _prop;
        };
    } forEach (_classes select [0, 84]);
};
publicVariable "demo_props";

// One command post for each row, eight at most.
for "_row" from 0 to 7 do {
    private _props = demo_props select [_row * 12, 12];
    if (_props isNotEqualTo []) then {[format ["Row %1", _row + 1], sideUnknown, _props] call LODESTAR_fnc_createPost};
};
if (demo_props isEqualTo []) then {
    [{systemChat "Lodestar: no OPTRE props with a screen were found."}, [], 3] call CBA_fnc_waitAndExecute;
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
            private _vehicle = createVehicle [configName (_classes select _index), _origin vectorAdd [-120 - _forEachIndex * 35, -40, 0], [], 20, "NONE"];
            createVehicleCrew _vehicle;
            private _group = createGroup [west, true];
            crew _vehicle joinSilent _group;
            _group setGroupIdGlobal [_name];
        };
    } forEach [[["pelican"], "Kestrel 1"], [["falcon"], "Kestrel 2"], [["hornet"], "Kestrel 3"], [["warthog", "m12 "], "Anvil 3"], [["scorpion", "m808"], "Anvil 4"], [["mongoose", "m274"], "Anvil 5"], [["longsword"], "Kestrel 4"]];
};
