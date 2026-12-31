// Where the terminal belongs, seen from the bone: [unit, hidden copy that hangs on that bone] gives [place, along the arm, away from the arm].
// Empty when this body has no such parts.
params ["_unit", "_probe"];
private _find = {
    private _spot = _unit selectionPosition _this;
    if (_spot isEqualTo [0, 0, 0]) exitWith {[]};
    _unit modelToWorldVisualWorld _spot
};
private _elbow = "leftforearm" call _find;
private _hand = "lefthand" call _find;
if (_elbow isEqualTo [] || {_hand isEqualTo []}) exitWith {[]};
private _length = _elbow vectorDistance _hand;
if (_length < 0.08 || {_length > 0.6}) exitWith {[]};
private _along = _elbow vectorFromTo _hand;

// The back of the hand: square to the fingers and the thumb. Without those: away from the body.
private _fingers = "lefthandmiddle1" call _find;
private _thumb = "lefthandthumb1" call _find;
private _away = if (_fingers isEqualTo [] || {_thumb isEqualTo []}) then {
    (_unit modelToWorldVisualWorld [0, 0, 0.9]) vectorFromTo _elbow
} else {
    (_thumb vectorDiff _hand) vectorCrossProduct (_fingers vectorDiff _hand)
};
_away = _away vectorDiff (_along vectorMultiply (_away vectorDotProduct _along));
if (vectorMagnitude _away < 0.00001) exitWith {[]};
_away = vectorNormalized _away;

// Halfway the forearm, a little to the hand.
private _middle = _hand vectorDiff (_along vectorMultiply (0.13 min (_length * 0.55)));

// From the world to the bone, which is how the hidden copy stands now.
private _dir = vectorDirVisual _probe;
private _up = vectorUpVisual _probe;
private _right = _dir vectorCrossProduct _up;
private _local = {[_this vectorDotProduct _right, _this vectorDotProduct _dir, _this vectorDotProduct _up]};
[(_middle vectorDiff (_probe modelToWorldVisualWorld [0, 0, 0])) call _local, _along call _local, _away call _local]
