// Which layout is in use: "FOOT", "DRIVE" (a seat with controls or a station) or "FLY". The layout editor can show another one.
if (LODESTAR_layoutPreview != "") exitWith {LODESTAR_layoutPreview};
if ([player] call LODESTAR_fnc_seat == "") exitWith {"FOOT"};
["DRIVE", "FLY"] select (objectParent player isKindOf "Air")
