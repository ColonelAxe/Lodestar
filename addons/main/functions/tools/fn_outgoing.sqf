#include "..\..\shared.hpp"
// Server: a record as it goes to players. A timer travels as the seconds left, so everyone's clock may differ.
params ["_record"];
if (_record select REC_KIND != "TIMER") exitWith {_record};
_record = +_record;
private _content = _record select REC_DATA;
_content set [2, (_content select 2) - CBA_missionTime];
_record
