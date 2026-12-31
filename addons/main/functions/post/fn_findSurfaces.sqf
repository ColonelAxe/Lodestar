// Which parts of an object can show a picture? Returns their numbers.
// Works for any mod: it reads how the object is built instead of knowing its name.
// strict: only trust parts that are named as a screen, or carry a screen picture.
params [["_object", objNull, [objNull]], ["_strict", false, [true]]];

private _textures = getObjectTextures _object;
private _count = count _textures;
private _names = getArray (configOf _object >> "hiddenSelections") apply {toLowerANSI _x};

// The game's tripod screens list ten parts for the whole family. Only these are real.
private _class = toLowerANSI typeOf _object;
if ("tripodscreen_01_large" in _class && {_count > 0}) exitWith {[0]};
if ("tripodscreen_01_dual" in _class && {_count > 1}) exitWith {[0, 1]};

private _has = {
    params ["_text", "_words"];
    _words findIf {_x in _text} >= 0
};
private _surfaces = [];
{
    if (_forEachIndex < _count && {[_x, ["screen", "display", "monitor"]] call _has}) then {_surfaces pushBack _forEachIndex};
} forEach _names;

// Some mods share one long list between props. Keep the parts this model really has, and that carry a picture.
if (count _surfaces > 1) then {
    private _parts = selectionNames _object apply {toLowerANSI _x};
    private _real = _surfaces select {_names select _x in _parts};
    if (_real isNotEqualTo []) then {_surfaces = _real};
    private _pictured = _surfaces select {_textures select _x != ""};
    if (_pictured isNotEqualTo []) then {_surfaces = _pictured};
};

// No part says so by name: look at the pictures the object came with.
if (_surfaces isEqualTo []) then {
    {
        // Only the file name counts. Folders are often called "screens" for every part of a prop.
        private _path = (toLowerANSI _x) splitString "\/";
        private _file = if (_path isEqualTo []) then {""} else {_path select -1};
        if ([_file, ["screen", "display", "monitor", "_gui", "_hud"]] call _has) then {_surfaces pushBack _forEachIndex};
    } forEach _textures;
    // When every part of a prop matches, the prop itself is called "screen" and the names say nothing.
    if (count _surfaces > 1 && {count _surfaces == _count}) then {_surfaces = [0]};
};

if (_surfaces isEqualTo [] && {!_strict} && {_count > 0}) then {
    private _text = toLowerANSI (typeOf _object + " " + getText (configOf _object >> "displayName"));
    if ([_text, ["screen", "monitor", "display", "laptop", "tv", "board", "console", "terminal", "computer"]] call _has) then {_surfaces = [0]};
};
_surfaces
