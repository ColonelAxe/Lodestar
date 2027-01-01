// Server only. Sets up the furniture of a command post: [place ASL, heading, screens, with 3D table]
// Returns [everything, what the post uses, marks for a 3D table]. You stand at the place and look at the screens.
params ["_place", "_heading", "_screens", "_table"];
private _all = [];
// On open ground every piece follows the slope. On a floor they share its height.
private _ground = (ASLToATL _place) select 2 < 0.4;
private _put = {
    params ["_class", "_across", "_ahead", ["_turn", 0], ["_height", 0]];
    private _spot = _place vectorAdd [_across * cos _heading + _ahead * sin _heading, _ahead * cos _heading - _across * sin _heading, 0];
    if (_ground) then {_spot set [2, getTerrainHeightASL _spot]};
    _spot set [2, (_spot select 2) + _height];
    private _object = createVehicle [_class, ASLToAGL _spot, [], 0, "CAN_COLLIDE"];
    // Without physics. Otherwise things that touch each other are thrown away.
    _object enableSimulationGlobal false;
    _object setDir (_heading + _turn);
    _object setPosASL _spot;
    _all pushBack _object;
    _object
};
private _useful = [];
private _marks = [];
// Within one frame, so nothing has time to collide.
isNil {
    ["Land_CampingTable_F", -1.5, 1.2, 180] call _put;
    _useful pushBack (["Land_Laptop_unfolded_F", -1.5, 1.2, 0, 0.82] call _put);
    for "_i" from 0 to (_screens - 1) do {
        _useful pushBack (["Land_TripodScreen_01_large_F", (_i - (_screens - 1) / 2) * 2.5, 4.5, 180] call _put);
    };
    if (_table) then {
        private _class = call LODESTAR_fnc_holoTableClass;
        private _holo = objNull;
        if (_class != "") then {
            _holo = [_class, 3, 1.2] call _put;
            (0 boundingBoxReal _holo) params ["_low", "_high"];
            private _wide = (_high select 0) - (_low select 0);
            if (_class != "OPTRE_holotable_sm" && {_wide > 3}) then {
                // Too wide for this spot, it would stand in the desk: move it aside.
                private _more = _wide / 2 - 1.5;
                _holo setPosASL (getPosASL _holo vectorAdd [_more * cos _heading, -_more * sin _heading, 0]);
            };
        };
        if (!isNull _holo) then {
            _useful pushBack _holo;
        } else {
            private _desk = ["Land_CampingTable_F", 2.2, 1] call _put;
            (0 boundingBoxReal _desk) params ["_low", "_high"];
            private _wide = (_high select 0) - (_low select 0);
            private _deep = (_high select 1) - (_low select 1);
            ["Land_CampingTable_F", 2.2, 1 + _deep] call _put;
            _useful pushBack _desk;
            private _mark = ["Land_HelipadEmpty_F", 2.2, 1 + _deep / 2, 0, 0.85] call _put;
            _mark setVariable ["LODESTAR_tableSize", 0.9 * (_wide min (2 * _deep))];
            _marks pushBack _mark;
        };
    };
};
[_all, _useful, _marks]
