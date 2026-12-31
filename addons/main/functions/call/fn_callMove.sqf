// The figure carries no weapon, so it takes the empty-handed version of a movement: the same steps, stance and direction.
// "amovpknlmstpsraswrfldnon" becomes "amovpknlmstpsnonwnondnon". Movements without such a version become the plain stance.
params ["_move"];
private _states = configFile >> "CfgMovesMaleSdr" >> "States";
private _low = toLowerANSI _move;
if (count _low in [22, 23, 24] && {_low select [0, 4] == "amov"}) then {_low = (_low select [0, 12]) + "snonwnon" + (_low select [20, 4])};
if (isClass (_states >> _low)) exitWith {_low};
switch (true) do {
    case ("pknl" in _low): {"amovpknlmstpsnonwnondnon"};
    case ("ppne" in _low): {"amovppnemstpsnonwnondnon"};
    default {"amovpercmstpsnonwnondnon"};
}
