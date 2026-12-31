// The vehicles of your side: with crew, empty ones of your own forces, and those that were lost. Worked out once a second.
if (diag_tickTime < (missionNamespace getVariable ["LODESTAR_fleetAt", -9]) + 1) exitWith {LODESTAR_fleet};
LODESTAR_fleetAt = diag_tickTime;
private _side = side group player;
private _number = [east, west, independent, civilian] find _side;
private _empty = missionNamespace getVariable ["LODESTAR_trackAll", true];
private _now = vehicles select {
    private _vehicle = _x;
    alive _vehicle
    && {["LandVehicle", "Air", "Ship"] findIf {_vehicle isKindOf _x} >= 0}
    && {!(_vehicle isKindOf "StaticWeapon")}
    && {!isObjectHidden _vehicle}
    && {
        private _crew = crew _vehicle select {alive _x};
        if (_crew isEqualTo []) then {_empty && {getNumber (configOf _vehicle >> "side") == _number}} else {side group (_crew select 0) == _side}
    }
};
{LODESTAR_fleetSeen pushBackUnique [_x, _side]} forEach _now;
LODESTAR_fleetSeen = LODESTAR_fleetSeen select {!isNull (_x select 0)};
LODESTAR_fleet = _now + ((LODESTAR_fleetSeen select {!alive (_x select 0) && {_x select 1 == _side}}) apply {_x select 0});
LODESTAR_fleet
