// One radio in one line: "AN/PRC-152, CH 3, 45.2 MHz"
params ["_name", "_now"];
_now params ["_channel", "_net"];
([_name, if (_channel isEqualTo "") then {""} else {format ["CH %1", _channel]}, _net] select {_x != ""}) joinString ", "
