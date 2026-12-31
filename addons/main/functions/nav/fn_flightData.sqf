// How the vehicle moves: [km/h, metres above ground or sea, metres above sea level, metres per second up, heading]
private _vehicle = vehicle player;
private _sea = getPosASLVisual _vehicle select 2;
[round abs speed _vehicle, round ((getPosATLVisual _vehicle select 2) min _sea), round _sea, round (velocity _vehicle select 2), getDirVisual _vehicle]
