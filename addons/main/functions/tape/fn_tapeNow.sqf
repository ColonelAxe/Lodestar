// Which second of the tape shows now: [samples, when it started]. It plays six times as fast, waits at the end and starts again.
params ["_samples", "_start"];
private _length = -(_samples select 0 select 0) max 1;
private _speed = 1 max (_length / 40) max (6 min (_length / 8));
private _age = ((CBA_missionTime - _start) max 0) % (_length / _speed + 5);
0 min (_age * _speed - _length)
