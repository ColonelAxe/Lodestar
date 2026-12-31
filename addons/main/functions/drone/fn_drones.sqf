// The drones of this player's side that still work.
private _side = side group player;
allUnitsUAV select {alive _x && {side _x == _side}}
