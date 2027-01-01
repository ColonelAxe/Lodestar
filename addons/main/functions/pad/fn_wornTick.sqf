// Twice a second on each player's machine: straps a wrist terminal to the left forearm of everyone close by who carries one.
// The copies exist only on this machine, so they cost the network nothing.
#define WORN_DISTANCE 60
#define MAX_WORN 24
#define WORN_MODEL "\x\lodestar\addons\main\model\handheld_worn.p3d"
#define SAMPLES 8
private _wearers = [];
if (missionNamespace getVariable ["LODESTAR_wornOn", true]) then {
    private _eye = positionCameraToWorld [0, 0, 0];
    _wearers = (_eye nearEntities [["CAManBase"], WORN_DISTANCE]) select {
        alive _x && {isNull objectParent _x} && {!isObjectHidden _x} && {"LODESTAR_Handheld" in items _x}
    };
    _wearers = (_wearers apply {[_x distance _eye, _x]});
    _wearers = ([_wearers, [], {_x select 0}, "ASCEND"] call BIS_fnc_sortBy) select [0, MAX_WORN] apply {_x select 1};
};

// Changed settings: everything is fitted again.
private _wish = ["LODESTAR_wornTurn", "LODESTAR_wornSlide", "LODESTAR_wornSize", "LODESTAR_wornSide", "LODESTAR_wornLift"] apply {missionNamespace getVariable [_x, 0]};
if (_wish isNotEqualTo LODESTAR_wornWish) then {
    LODESTAR_wornWish = _wish;
    {deleteVehicle (_x select 1)} forEach LODESTAR_worn;
    LODESTAR_worn = [];
};
LODESTAR_worn = LODESTAR_worn select {
    _x params ["_unit", "_object"];
    private _keep = !isNull _object && {_unit in _wearers};
    if (!_keep) then {deleteVehicle _object};
    _keep
};
if (_wearers isEqualTo []) exitWith {
    deleteVehicle LODESTAR_wornProbe;
    LODESTAR_wornProbe = objNull;
};

// How a bone is turned isn't written down anywhere, so it is measured once: a hidden copy hangs on the bone of the nearest wearer
// and fn_wornMeasure compares it with where that arm really is.
if (count LODESTAR_wornSamples < SAMPLES) exitWith {
    // Somebody who stands still, because a moving arm runs ahead of the copy on it.
    private _still = _wearers findIf {stance _x == "STAND" && {vectorMagnitude velocity _x < 0.3}};
    if (_still < 0) exitWith {};
    private _unit = _wearers select _still;
    if (isNull LODESTAR_wornProbe || {attachedTo LODESTAR_wornProbe != _unit}) exitWith {
        deleteVehicle LODESTAR_wornProbe;
        LODESTAR_wornProbe = createSimpleObject [WORN_MODEL, getPosASL _unit, true];
        LODESTAR_wornProbe hideObject true;
        LODESTAR_wornProbe attachTo [_unit, [0, 0, 0], "LeftForeArm", true];
        LODESTAR_wornProbe setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
    };
    private _sample = [_unit, LODESTAR_wornProbe] call LODESTAR_fnc_wornMeasure;
    if (_sample isEqualTo []) exitWith {
        LODESTAR_wornFailed = LODESTAR_wornFailed + 1;
        if (LODESTAR_wornFailed == 20) then {diag_log text format ["[Lodestar] Wrist terminal: can't find the forearm of %1.", typeOf _unit]};
    };
    LODESTAR_wornSamples pushBack _sample;
    if (count LODESTAR_wornSamples < SAMPLES) exitWith {};
    deleteVehicle LODESTAR_wornProbe;
    LODESTAR_wornProbe = objNull;
    // The middle of all measurements, as the hand moves a little in each.
    private _sum = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
    {
        private _one = _x;
        {_sum set [_forEachIndex, (_sum select _forEachIndex) vectorAdd _x]} forEach _one;
    } forEach LODESTAR_wornSamples;
    private _place = (_sum select 0) vectorMultiply (1 / SAMPLES);
    private _along = vectorNormalized (_sum select 1);
    private _away = vectorNormalized (_sum select 2);
    _away = vectorNormalized (_away vectorDiff (_along vectorMultiply (_away vectorDotProduct _along)));
    private _top = _away vectorCrossProduct _along;
    private _mix = {
        params ["_a", "_t", "_w"];
        (_along vectorMultiply _a) vectorAdd (_top vectorMultiply _t) vectorAdd (_away vectorMultiply _w)
    };
    // The game's points for the elbow and the hand don't lie on the middle of the arm. In version 1.0.29 the terminal hung 12 cm too far
    // to the hand, 5 cm beside the arm and 30 degrees askew. These numbers come from measuring it in a picture of the game.
    LODESTAR_wornFit = [_place vectorAdd ([-0.117, -0.05, 0.042] call _mix), [0.863, -0.21, -0.457] call _mix, _away];
    diag_log text format ["[Lodestar] Wrist terminal measured %1 on %2, fits at %3.", [_place, _along, _away], typeOf _unit, LODESTAR_wornFit];
};

private _have = LODESTAR_worn apply {_x select 0};
{
    if !(_x in _have) then {
        private _object = createSimpleObject [WORN_MODEL, getPosASL _x, true];
        [_x, _object] call LODESTAR_fnc_wornFit;
        LODESTAR_worn pushBack [_x, _object];
    };
} forEach _wearers;
