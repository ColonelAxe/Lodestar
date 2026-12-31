// "Item_..." objects can be picked up. Swap one for the matching fixed prop, standing in the same place.
params [["_item", objNull, [objNull]]];

private _class = typeOf _item;
if (toLowerANSI (_class select [0, 5]) != "item_") exitWith {_item};
private _fixed = format ["Land_%1_F", _class select [5]];
if (!isClass (configFile >> "CfgVehicles" >> _fixed)) exitWith {_item};

private _bottom = {(_this modelToWorldWorld [0, 0, (boundingBoxReal _this) select 0 select 2]) select 2};
private _height = _item call _bottom;
private _position = getPosWorld _item;
private _direction = [vectorDir _item, vectorUp _item];

private _prop = createVehicle [_fixed, [0, 0, 0], [], 0, "CAN_COLLIDE"];
_prop setVectorDirAndUp _direction;
_prop setPosWorld _position;
_position set [2, (_position select 2) + _height - (_prop call _bottom)];
_prop setPosWorld _position;
deleteVehicle _item;
_prop
