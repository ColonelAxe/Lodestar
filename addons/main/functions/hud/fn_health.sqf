// How a person is doing: [health from 0 to 1, down]. ACE keeps wounds and blood of its own; without ACE the game's damage is used.
params ["_unit"];
if (isNull _unit || {!alive _unit}) exitWith {[0, true]};
private _worst = 0;
{_worst = _worst max _x} forEach (_unit getVariable ["ace_medical_bodyPartDamage", []]);
private _health = (1 - damage _unit) min (1 - (_worst / 8 min 0.8)) min ((_unit getVariable ["ace_medical_bloodVolume", 6]) / 6);
[0 max _health, lifeState _unit == "INCAPACITATED" || {_unit getVariable ["ACE_isUnconscious", false]}]
