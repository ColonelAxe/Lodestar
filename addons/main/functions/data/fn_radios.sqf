// The radios you carry, from TFAR or ACRE: [[name, now, channels], ...]
// now: [channel, frequency or net]. channels: [[number, frequency or net, state], ...]; state: ACTIVE, EXTRA or "".
private _radios = [];

// --- TFAR. Its own functions count channels from 0, except getChannelFrequency.
if (!isNil "TFAR_fnc_radiosList" && {!isNil "TFAR_currentUnit"} && {!isNull TFAR_currentUnit}) then {
    private _add = {
        params ["_radio", "_name", "_active", "_extra"];
        private _channels = [];
        private _now = [_active + 1, ""];
        for "_number" from 1 to 9 do {
            private _frequency = [_radio, _number] call TFAR_fnc_getChannelFrequency;
            if (!isNil "_frequency" && {_frequency isNotEqualTo ""}) then {
                _frequency = format ["%1 MHz", _frequency];
                if (_number == _active + 1) then {_now set [1, _frequency]};
                _channels pushBack [_number, _frequency, switch (_number - 1) do {case _active: {"ACTIVE"}; case _extra: {"EXTRA"}; default {""}}];
            };
        };
        _radios pushBack [_name, _now, _channels];
    };
    {
        private _active = _x call TFAR_fnc_getSwChannel;
        private _extra = _x call TFAR_fnc_getAdditionalSwChannel;
        [_x, getText (configFile >> "CfgWeapons" >> _x >> "displayName"), if (isNil "_active") then {0} else {_active}, if (isNil "_extra") then {-1} else {_extra}] call _add;
    } forEach (TFAR_currentUnit call TFAR_fnc_radiosList);
    {
        private _active = _x call TFAR_fnc_getLrChannel;
        private _extra = _x call TFAR_fnc_getAdditionalLrChannel;
        [_x, getText (configOf (_x select 0) >> "displayName"), if (isNil "_active") then {0} else {_active}, if (isNil "_extra") then {-1} else {_extra}] call _add;
    } forEach (TFAR_currentUnit call TFAR_fnc_lrRadiosList);
};

// --- ACRE. Channels count from 1. Net names and frequencies come from the preset of the mission.
if (!isNil "acre_api_fnc_getCurrentRadioList") then {
    {
        private _base = [_x] call acre_api_fnc_getBaseRadio;
        private _active = [_x] call acre_api_fnc_getRadioChannel;
        private _preset = [_base] call acre_api_fnc_getPreset;
        private _net = {
            private _name = [_base, _preset, _this, "name"] call acre_api_fnc_getPresetChannelField;
            private _frequency = [_base, _preset, _this, "frequencyTX"] call acre_api_fnc_getPresetChannelField;
            private _parts = [];
            if (!isNil "_name" && {_name isEqualType ""} && {_name != ""}) then {_parts pushBack _name};
            if (!isNil "_frequency" && {_frequency isEqualType 0}) then {_parts pushBack format ["%1 MHz", _frequency toFixed 3]};
            _parts joinString ", "
        };
        private _channels = [];
        private _now = [_active, ""];
        if (_active isEqualType []) then {
            // This one has two dials instead of channels.
            _now = ["", format ["Dials %1", _active joinString " / "]];
        } else {
            if (_active > 0) then {_now set [1, _active call _net]};
            // Only the radios with a long list of named nets show the others too.
            if (_base in ["ACRE_PRC148", "ACRE_PRC152", "ACRE_PRC117F"]) then {
                for "_number" from 1 to 8 do {_channels pushBack [_number, _number call _net, ["", "ACTIVE"] select (_number == _active)]};
                if (_active > 8) then {_channels pushBack [_active, _now select 1, "ACTIVE"]};
            };
        };
        _radios pushBack [[_x] call acre_api_fnc_getDisplayName, _now, _channels];
    } forEach ([] call acre_api_fnc_getCurrentRadioList);
};
_radios
