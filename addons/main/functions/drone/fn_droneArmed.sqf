// Does the gunner of this drone have something to shoot with? A laser or a camera alone doesn't count.
params ["_drone"];
(_drone weaponsTurret [0]) findIf {
    private _low = toLowerANSI _x;
    ["laser", "fake", "horn", "smoke", "flare"] findIf {_x in _low} < 0
} >= 0
