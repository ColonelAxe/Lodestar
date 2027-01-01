// No saved games here: a save keeps the scripts of the version it was made with, also after an update.
enableSaving [false, false];
// Lines up every prop of OPTRE, 3AS and Legion Studios that may hold a picture and puts Lodestar on it. The class name floats above each one.
if (hasInterface) then {
    [] spawn {
        waitUntil {!isNull player && {time > 0}};
        player addItem "LODESTAR_Tablet";
        if !(["HALO"] call LODESTAR_fnc_modLoaded || {["STARWARS"] call LODESTAR_fnc_modLoaded}) then {
            systemChat "Lodestar: load OPTRE, 3AS or Legion Studios to see their props here.";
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
private _classes = [];
// Star Wars first: there is room for 84, and its units usually load OPTRE too.
if (["STARWARS"] call LODESTAR_fnc_modLoaded) then {_classes append (["STARWARS"] call LODESTAR_fnc_listProps)};
if (["HALO"] call LODESTAR_fnc_modLoaded) then {_classes append (["OPTRE_"] call LODESTAR_fnc_listProps)};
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
    [{systemChat "Lodestar: no props with a screen were found."}, [], 3] call CBA_fnc_waitAndExecute;
};

// With OPTRE, 3AS or Legion Studios loaded: one of each of their best-known vehicles, to see their symbols on the map.
[_origin vectorAdd [-120, -40, 0], -35] call LODESTAR_fnc_showVehicles;
