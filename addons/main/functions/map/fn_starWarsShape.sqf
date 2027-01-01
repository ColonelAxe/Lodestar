// Name of the map picture for a vehicle class from a Star Wars mod. "" when its name says nothing we know.
params ["_class"];
// Long words may be anywhere in the name. Short codes such as AAT must stand on their own, or "LAAT" would be one.
// A word with = in front must match exactly.
private _rules = [
    [["=laatc", "laatcarrier"], "sw_laatc"],
    [["laat"], "sw_laat"],
    [["hmp", "droidgunship"], "sw_hmp"],
    [["nuclass", "rhoclass", "thetaclass", "nu", "rho"], "sw_rho"],
    [["lambda", "shuttle", "aegis"], "sw_lambda"],
    [["tie", "tieln", "tiefighter", "tiebomber", "tieinterceptor"], "sw_tie"],
    [["trifighter"], "sw_trifighter"],
    [["vulture", "hyena"], "sw_vulture"],
    [["arc170"], "sw_arc170"],
    [["xwing", "z95"], "sw_xwing"],
    [["ywing"], "sw_ywing"],
    [["eta2"], "sw_eta2"],
    [["delta7"], "sw_delta7"],
    [["vwing"], "sw_vwing"],
    [["v19"], "sw_v19"],
    [["starfighter", "awing"], "starfighter"],
    [["gozanti", "maf"], "lander"],
    [["las"], "sw_las"],
    [["snowspeeder", "airspeeder", "t47"], "sw_snowspeeder"],
    [["combatspeeder", "isp"], "skimmer"],
    [["stap"], "sw_stap"],
    [["barc", "swoop", "74z", "fliknot", "flitknot", "speeder"], "sw_barc"],
    [["atte"], "sw_atte"],
    [["atat"], "sw_atat"],
    [["atrt"], "sw_atrt"],
    [["atst"], "sw_atst"],
    [["atap"], "sw_atap"],
    [["octuptarra"], "sw_octuptarra"],
    [["og9", "adsd", "spiderdroid"], "sw_spider"],
    [["mtt"], "sw_mtt"],
    [["itt", "rtt", "trooptransport"], "sw_hauler"],
    [["aat", "hagm", "gat"], "sw_aat"],
    [["saber", "tx130"], "sw_saber"],
    [["utat"], "hovertank"],
    [["juggernaut"], "sw_juggernaut"],
    [["rx200"], "sw_rx200"],
    [["n99", "nrn99"], "sw_n99"],
    [["keeradak"], "glider"]
];
private _shape = "";
// Its own class and name first, then the classes it is built on, so repaints in other mods are known too.
private _config = configFile >> "CfgVehicles" >> _class;
private _texts = [_class, getText (_config >> "displayName")];
while {_shape == "" && {_texts isNotEqualTo []}} do {
    private _words = [];
    {
        private _parts = toLowerANSI _x splitString " _-/.,()[]'";
        _words append _parts;
        // "AT-TE" and "ARC 170" also as one word.
        for "_i" from 1 to (count _parts - 1) do {_words pushBack ((_parts select (_i - 1)) + (_parts select _i))};
    } forEach _texts;
    {
        _x params ["_names", "_picture"];
        private _fits = _names findIf {
            private _name = _x;
            private _length = count _name;
            _words findIf {
                _x == _name
                || {_length > 4 && {_name select [0, 1] != "="} && {_name in _x}}
                || {_name select [0, 1] == "=" && {_x == (_name select [1])}}
                || {_length == 4 && {_x find _name == 0}}
            } >= 0
        } >= 0;
        if (_fits) exitWith {_shape = _picture};
    } forEach _rules;
    _config = inheritsFrom _config;
    _texts = if (isClass _config && {[configName _config] call LODESTAR_fnc_universe == "STARWARS"}) then {[configName _config]} else {[]};
};
_shape
