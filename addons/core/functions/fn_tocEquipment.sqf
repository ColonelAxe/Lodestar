// Filters objects down to usable TOC equipment: ["MASTER",objects] or ["SCREEN",objects]. Best matches come first.
params [["_kind","MASTER",[""]],["_objects",[],[[]]]];
private _valid=_objects select {!isNull _x && {alive _x} && {!(_x isKindOf "Logic")} && {!(_x isKindOf "AllVehicles")} && {!(_x isKindOf "ATLAS_IPCamera")}};
if (_kind=="SCREEN") exitWith {
    private _classes=["ATLAS_TOCMonitor","Land_TripodScreen_01_large_F","Land_TripodScreen_01_dual_v1_F","Land_TripodScreen_01_dual_v2_F","Land_PCSet_01_screen_F","Land_FlatTV_01_F","Land_BriefingRoomScreen_01_F"];
    _valid select {private _object=_x;_classes findIf {_object isKindOf _x}>=0 && {!(_x isKindOf "ATLAS_TOCWorkstation")} && {!(_x isKindOf "ATLAS_Projector")} && {getObjectTextures _x isNotEqualTo []}}
};
private _stations=_valid select {_x isKindOf "ATLAS_TOCWorkstation" || {_x isKindOf "ATLAS_Projector"}};
// Ordinary laptops and computers, including inventory-item versions placed from Eden.
private _computers=_valid select {
    private _type=toLowerANSI typeOf _x;
    !(_x in _stations) && {["laptop","pcset_01_case","computer","toughbook"] findIf {_type find _x>=0}>=0}
};
_stations+_computers
