/* Ownership assignment and unattended-vehicle return for Virtual Garage. */

M246_VG_fnc_registerActiveVehicle = {
    if (!isServer) exitWith {};
    params ["_vehicle"];
    if (isNull _vehicle) exitWith {};
    if (isNil "M246_VG_activeVehicles") then {M246_VG_activeVehicles = []};
    M246_VG_activeVehicles pushBackUnique _vehicle;
};

M246_VG_fnc_isPlayerUID = {
    params ["_value"];
    if !(_value isEqualType "" && {count _value >= 10}) exitWith {false};
    private _valid = true;
    {
        if (_x < 48 || {_x > 57}) exitWith {_valid = false};
    } forEach (toArray _value);
    _valid
};

M246_VG_fnc_getVehicleStorageOwner = {
    params ["_vehicle"];
    if (isNull _vehicle) exitWith {["", ""]};

    private _scope = _vehicle getVariable ["M246_VG_storageScope", ""];
    private _key = _vehicle getVariable ["M246_VG_storageKey", ""];
    if (_scope in ["personal", "group"] && {_key isNotEqualTo ""}) exitWith {[_scope, _key]};

    private _otOwner = "";
    if (!isNil "OT_fnc_getOwner") then {
        private _value = _vehicle call OT_fnc_getOwner;
        if (!isNil "_value" && {_value isEqualType ""}) then {_otOwner = _value};
    } else {
        _otOwner = _vehicle getVariable ["owner", ""];
    };
    if (_otOwner isEqualTo "") exitWith {["", ""]};

    if ((_otOwner find "M246G_") isEqualTo 0) exitWith {
        private _groupId = _otOwner select [6];
        _vehicle setVariable ["M246_VG_storageScope", "group", true];
        _vehicle setVariable ["M246_VG_storageKey", _groupId, true];
        ["group", _groupId]
    };
    if ([_otOwner] call M246_VG_fnc_isPlayerUID) exitWith {
        _vehicle setVariable ["M246_VG_storageScope", "personal", true];
        _vehicle setVariable ["M246_VG_storageKey", _otOwner, true];
        ["personal", _otOwner]
    };
    ["", ""]
};

M246_VG_fnc_serverVehicleEntered = {
    if (!isServer) exitWith {};
    params [["_vehicle", objNull]];
    private _player = [remoteExecutedOwner] call M246_VG_fnc_getRemotePlayer;
    if (isNull _player || {isNull _vehicle} || {!alive _vehicle}) exitWith {};
    if !(_player in (crew _vehicle)) exitWith {};
    if !([typeOf _vehicle] call M246_VG_fnc_isSupportedVehicle) exitWith {};
    [_vehicle] call M246_VG_fnc_registerActiveVehicle;

    private _owner = [_vehicle] call M246_VG_fnc_getVehicleStorageOwner;
    if ((_owner select 0) isEqualTo "") then {
        private _uid = getPlayerUID _player;
        _vehicle setVariable ["M246_VG_storageScope", "personal", true];
        _vehicle setVariable ["M246_VG_storageKey", _uid, true];
        if (!isNil "OT_fnc_setOwner") then {
            [_vehicle, _uid] call OT_fnc_setOwner;
        } else {
            _vehicle setVariable ["owner", _uid, true];
        };
    };
    _vehicle setVariable ["M246_VG_lastActive", serverTime, true];
};

M246_VG_fnc_notifyStorageOwners = {
    params ["_scope", "_key", "_message"];
    if (_scope isEqualTo "personal") exitWith {
        {
            if ((getPlayerUID _x) isEqualTo _key) exitWith {
                [_message] remoteExecCall ["M246_VG_fnc_clientNotify", owner _x];
            };
        } forEach allPlayers;
    };
    private _groupIndex = [_key] call M246_VG_fnc_groupIndexById;
    if (_groupIndex < 0) exitWith {};
    private _memberUIDs = ((M246_VG_groups select _groupIndex) select 3) apply {_x select 0};
    {
        if ((getPlayerUID _x) in _memberUIDs) then {
            [_message] remoteExecCall ["M246_VG_fnc_clientNotify", owner _x];
        };
    } forEach allPlayers;
};

M246_VG_fnc_serverAutoReturnVehicle = {
    if (!isServer) exitWith {};
    params ["_vehicle", "_scope", "_storageKey"];
    if (isNull _vehicle || {!alive _vehicle} || {_vehicle getVariable ["M246_VG_storing", false]}) exitWith {};
    if ((crew _vehicle) isNotEqualTo [] || {isEngineOn _vehicle} || {(abs speed _vehicle) > 1}) exitWith {
        _vehicle setVariable ["M246_VG_lastActive", serverTime, true];
    };

    private _maximum = M246_VG_maxVehiclesPerPlayer;
    private _scopeLabel = "Personal Garage";
    private _validScope = true;
    if (_scope isEqualTo "group") then {
        private _groupIndex = [_storageKey] call M246_VG_fnc_groupIndexById;
        if (_groupIndex < 0) then {
            _validScope = false;
        } else {
            _maximum = M246_VG_maxVehiclesPerGroup;
            _scopeLabel = format ["%1 Garage", (M246_VG_groups select _groupIndex) select 1];
        };
    };
    if (!_validScope) exitWith {};

    private _entries = [_scope, _storageKey] call M246_VG_fnc_scopeGetEntries;
    if ((count _entries) >= _maximum) exitWith {
        _vehicle setVariable ["M246_VG_lastActive", serverTime, true];
        [_scope, _storageKey, format ["%1 is full, so an inactive vehicle could not return.", _scopeLabel]]
            call M246_VG_fnc_notifyStorageOwners;
    };

    _vehicle setVariable ["M246_VG_storing", true, true];
    private _displayName = getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName");
    if (_displayName isEqualTo "") then {_displayName = typeOf _vehicle};
    private _entry = [_vehicle, _storageKey] call M246_VG_fnc_createStoredEntry;
    _entries pushBack _entry;
    [_scope, _storageKey, _entries] call M246_VG_fnc_scopeSetEntries;
    [] call M246_VG_fnc_serverSave;
    [_vehicle] call M246_VG_fnc_removeStoredVehicleFromWorld;
    M246_VG_activeVehicles = M246_VG_activeVehicles select {!isNull _x && {_x isNotEqualTo _vehicle}};

    private _message = format ["%1 returned to %2 after %3 minutes without use.", _displayName, _scopeLabel, round (M246_VG_inactivityReturnSeconds / 60)];
    [_scope, _storageKey, _message] call M246_VG_fnc_notifyStorageOwners;
    diag_log format ["Virtual Garage: auto-returned %1 to %2 (%3)", _displayName, _scope, _storageKey];
};

M246_VG_fnc_serverInactivityMonitor = {
    if (!isServer) exitWith {};
    sleep 15;
    [] call M246_VG_fnc_registerGroupNames;
    if (isNil "M246_VG_activeVehicles") then {M246_VG_activeVehicles = []};
    private _nextDiscovery = 0;
    while {true} do {
        if (serverTime >= _nextDiscovery) then {
            {
                private _storageOwner = [_x] call M246_VG_fnc_getVehicleStorageOwner;
                if ((_storageOwner select 0) in ["personal", "group"]
                    && {(_storageOwner select 1) isNotEqualTo ""}) then {
                    [_x] call M246_VG_fnc_registerActiveVehicle;
                };
            } forEach vehicles;
            _nextDiscovery = serverTime + M246_VG_registryDiscoverySeconds;
        };

        M246_VG_activeVehicles = M246_VG_activeVehicles select {!isNull _x && {alive _x}};
        {
            private _vehicle = _x;
            if (alive _vehicle
                && {!(_vehicle getVariable ["M246_VG_storing", false])}
                && {[typeOf _vehicle] call M246_VG_fnc_isSupportedVehicle}) then {
                private _storageOwner = [_vehicle] call M246_VG_fnc_getVehicleStorageOwner;
                private _scope = _storageOwner select 0;
                private _storageKey = _storageOwner select 1;
                if (_scope in ["personal", "group"] && {_storageKey isNotEqualTo ""}) then {
                    private _active = (crew _vehicle) isNotEqualTo [] || {isEngineOn _vehicle} || {(abs speed _vehicle) > 1};
                    if (_active) then {
                        _vehicle setVariable ["M246_VG_lastActive", serverTime, true];
                    } else {
                        private _lastActive = _vehicle getVariable ["M246_VG_lastActive", -1];
                        if (_lastActive < 0) then {
                            _vehicle setVariable ["M246_VG_lastActive", serverTime, true];
                        } else {
                            if ((serverTime - _lastActive) >= M246_VG_inactivityReturnSeconds) then {
                                [_vehicle, _scope, _storageKey] call M246_VG_fnc_serverAutoReturnVehicle;
                            };
                        };
                    };
                };
            };
        } forEach (+M246_VG_activeVehicles);
        sleep M246_VG_inactivityScanSeconds;
    };
};
