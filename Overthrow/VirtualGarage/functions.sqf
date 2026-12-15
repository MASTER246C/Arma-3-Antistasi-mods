/*
 * Virtual Garage by master246c
 * Reusable, server-authoritative virtual vehicle storage for Arma 3 missions.
 *
 * Database layout:
 *   M246_VG_db = [[playerUID, [entry, ...]], ...]
 *   entry = [id, class, customName, storedAtUTC, overallDamage,
 *            worstHitPointDamage, fuel, state]
 */

M246_VG_fnc_notify = {
    params ["_message"];
    if (!hasInterface) exitWith {};
    if (!isNil "OT_fnc_notifyMinor") then {
        _message call OT_fnc_notifyMinor;
    } else {
        hint _message;
    };
};

M246_VG_fnc_clientNotify = {
    _this call M246_VG_fnc_notify;
};

M246_VG_fnc_getRemotePlayer = {
    params ["_networkOwner"];
    private _result = objNull;
    {
        if ((owner _x) isEqualTo _networkOwner) exitWith {
            _result = _x;
        };
    } forEach allPlayers;
    _result
};

M246_VG_fnc_facilityType = {
    params ["_facility"];
    if (isNull _facility) exitWith {""};
    private _class = typeOf _facility;
    if (_class in M246_VG_hangarClasses) exitWith {"hangar"};
    if (_class in M246_VG_helipadClasses) exitWith {"helipad"};
    if (_class in M246_VG_airportClasses) exitWith {"airport"};
    if (_class in M246_VG_largeGarageClasses) exitWith {"garage"};
    if (_class in M246_VG_gasStationClasses) exitWith {"gas"};
    if (_class in M246_VG_dockClasses) exitWith {"dock"};
    ""
};

M246_VG_fnc_facilityLabel = {
    params ["_facilityType"];
    switch (_facilityType) do {
        case "hangar": {"Hangar"};
        case "helipad": {"Helipad"};
        case "airport": {"Airport"};
        case "garage": {"Large Garage"};
        case "gas": {"Gas Station"};
        case "dock": {"Dock"};
        default {"Garage"};
    }
};

M246_VG_fnc_isGroundVehicle = {
    params ["_class"];
    (_class isKindOf "Car") && {!(_class isKindOf "Tank")}
};

M246_VG_fnc_isSupportedVehicle = {
    params ["_class"];
    ([_class] call M246_VG_fnc_isGroundVehicle) || {_class isKindOf "Air"} || {_class isKindOf "Ship"}
};

M246_VG_fnc_facilityAccessDistance = {
    params ["_facilityType"];
    switch (_facilityType) do {
        case "dock": {M246_VG_dockAccessDistance};
        case "airport": {M246_VG_airportAccessDistance};
        default {M246_VG_accessDistance};
    }
};

M246_VG_fnc_facilityVehicleSearchDistance = {
    params ["_facilityType"];
    if (_facilityType isEqualTo "dock") exitWith {M246_VG_dockVehicleSearchDistance};
    M246_VG_vehicleSearchDistance
};

M246_VG_fnc_facilityPlayerVehicleSelectionDistance = {
    params ["_facilityType"];
    if (_facilityType isEqualTo "dock") exitWith {M246_VG_dockPlayerVehicleSelectionDistance};
    M246_VG_playerVehicleSelectionDistance
};

M246_VG_fnc_vehicleAllowed = {
    params ["_class", "_facilityType", ["_operation", "retrieve"]];

    if !([_class] call M246_VG_fnc_isSupportedVehicle) exitWith {false};

    // Every configured access point accepts supported vehicles for storage.
    if (_operation isEqualTo "store") exitWith {true};

    private _ground = [_class] call M246_VG_fnc_isGroundVehicle;
    switch (_facilityType) do {
        case "hangar": {_ground || {_class isKindOf "Air"}};
        case "helipad": {_ground || {_class isKindOf "Air"}};
        case "airport": {_ground || {_class isKindOf "Air"}};
        case "garage": {_ground};
        case "gas": {_ground};
        case "dock": {_ground || {_class isKindOf "Ship"}};
        default {false};
    }
};

M246_VG_fnc_placementRadius = {
    params ["_facilityType", "_class"];
    if (_facilityType isEqualTo "dock") exitWith {M246_VG_dockPlacementRadius};
    if (_class isKindOf "Ship") exitWith {M246_VG_dockPlacementRadius};
    if ([_class] call M246_VG_fnc_isGroundVehicle) exitWith {M246_VG_groundPlacementRadius};
    if (_facilityType isEqualTo "airport") exitWith {M246_VG_airportPlacementRadius};
    if (_class isKindOf "Plane") exitWith {M246_VG_hangarPlacementRadius};
    if (_facilityType isEqualTo "helipad") exitWith {M246_VG_helipadPlacementRadius};
    M246_VG_hangarPlacementRadius
};

M246_VG_fnc_validateFacilityAccess = {
    params ["_player", "_facility"];
    if (isNull _player || {isNull _facility}) exitWith {[false, "The garage point no longer exists."]};
    private _type = [_facility] call M246_VG_fnc_facilityType;
    if (_type isEqualTo "") exitWith {[false, "This object is not a configured garage point."]};
    if ((damage _facility) >= 1) exitWith {[false, "This garage point is destroyed."]};
    private _accessDistance = [_type] call M246_VG_fnc_facilityAccessDistance;
    if ((_player distance2D _facility) > (_accessDistance + 5)) exitWith {[false, "Move closer to the garage point."]};
    [true, ""]
};

M246_VG_fnc_validatePlacement = {
    params ["_facility", "_facilityType", "_position", "_class", ["_preview", objNull]];

    if (isNull _facility) exitWith {[false, "Garage point unavailable"]};
    if !([_class, _facilityType, "retrieve"] call M246_VG_fnc_vehicleAllowed) exitWith {[false, "Vehicle type not allowed here"]};

    private _radius = [_facilityType, _class] call M246_VG_fnc_placementRadius;
    if ((_facility distance2D _position) > _radius) exitWith {
        [false, format ["Outside placement radius (%1 m)", round _radius]]
    };
    private _isBoat = _class isKindOf "Ship";
    if (_isBoat && {!(surfaceIsWater _position)}) exitWith {[false, "Boats must be placed on water"]};
    if (!_isBoat && {surfaceIsWater _position}) exitWith {[false, "Cannot place this vehicle on water"]};

    private _slope = 0;
    if (!_isBoat) then {
        private _cosine = [0, 0, 1] vectorCos (surfaceNormal _position);
        _slope = acos (((_cosine max -1) min 1));
    };
    if (!_isBoat && {_slope > M246_VG_maxSlope}) exitWith {
        [false, format ["Ground is too steep (%1 deg)", round _slope]]
    };

    private _clearance = (((sizeOf _class) * 0.34) max 3.2) min 16;
    private _nearObjects = nearestObjects [_position, ["AllVehicles", "House"], _clearance, true];
    private _blocked = _nearObjects findIf {
        private _object = _x;
        !isNull _object
            && {_object isNotEqualTo _preview}
            && {(_object isNotEqualTo _facility) || {_facilityType isEqualTo "gas"}}
            && {!(_object isKindOf "CAManBase")}
            && {!(_object isKindOf "Animal")}
            && {!(_isBoat && {(typeOf _object) in M246_VG_dockClasses})}
    };
    if (_blocked >= 0) exitWith {[false, "Another vehicle or structure blocks this position"]};

    private _terrain = [];
    if (!_isBoat) then {
        _terrain = nearestTerrainObjects [_position, ["TREE", "SMALL TREE", "ROCK", "ROCKS"], _clearance, false, true];
    };
    if (_terrain isNotEqualTo []) exitWith {[false, "A tree or rock blocks this position"]};

    [true, "Position clear"]
};

M246_VG_fnc_dbGetEntries = {
    params ["_uid"];
    private _index = M246_VG_db findIf {(_x select 0) isEqualTo _uid};
    if (_index < 0) exitWith {[]};
    +((M246_VG_db select _index) select 1)
};

M246_VG_fnc_dbSetEntries = {
    params ["_uid", "_entries"];
    private _index = M246_VG_db findIf {(_x select 0) isEqualTo _uid};
    if (_index < 0) then {
        M246_VG_db pushBack [_uid, _entries];
    } else {
        M246_VG_db set [_index, [_uid, _entries]];
    };
};

M246_VG_fnc_groupDbGetEntries = {
    params ["_groupId"];
    private _index = M246_VG_groupDb findIf {(_x select 0) isEqualTo _groupId};
    if (_index < 0) exitWith {[]};
    +((M246_VG_groupDb select _index) select 1)
};

M246_VG_fnc_groupDbSetEntries = {
    params ["_groupId", "_entries"];
    private _index = M246_VG_groupDb findIf {(_x select 0) isEqualTo _groupId};
    if (_index < 0) then {
        M246_VG_groupDb pushBack [_groupId, _entries];
    } else {
        M246_VG_groupDb set [_index, [_groupId, _entries]];
    };
};

M246_VG_fnc_resolveStorageScope = {
    params ["_uid", ["_scope", "personal"]];
    if (_scope isEqualTo "personal") exitWith {
        [true, _uid, "Personal Garage", M246_VG_maxVehiclesPerPlayer, ""]
    };
    if (_scope isEqualTo "group") exitWith {
        private _access = [_uid] call M246_VG_fnc_groupAccessForUID;
        if (_access select 0) then {
            private _groupIndex = [(_access select 1)] call M246_VG_fnc_groupIndexById;
            private _name = "Group";
            if (_groupIndex >= 0) then {_name = (M246_VG_groups select _groupIndex) select 1};
            [true, _access select 1, format ["%1 Garage", _name], M246_VG_maxVehiclesPerGroup, ""]
        } else {
            [false, "", "Group Garage", M246_VG_maxVehiclesPerGroup, _access select 3]
        }
    };
    [false, "", "Garage", 0, "Unknown garage scope."]
};

M246_VG_fnc_scopeGetEntries = {
    params ["_scope", "_key"];
    if (_scope isEqualTo "group") exitWith {[_key] call M246_VG_fnc_groupDbGetEntries};
    [_key] call M246_VG_fnc_dbGetEntries
};

M246_VG_fnc_scopeSetEntries = {
    params ["_scope", "_key", "_entries"];
    if (_scope isEqualTo "group") exitWith {[_key, _entries] call M246_VG_fnc_groupDbSetEntries};
    [_key, _entries] call M246_VG_fnc_dbSetEntries;
};

M246_VG_fnc_serverSave = {
    if (!isServer) exitWith {};
    profileNamespace setVariable [M246_VG_persistenceKey, [1, M246_VG_db]];
    profileNamespace setVariable [
        M246_VG_groupPersistenceKey,
        [1, missionNamespace getVariable ["M246_VG_groups", []], missionNamespace getVariable ["M246_VG_groupDb", []]]
    ];
    saveProfileNamespace;
};

M246_VG_fnc_serverLoad = {
    if (!isServer) exitWith {};
    private _saved = profileNamespace getVariable [M246_VG_persistenceKey, [1, []]];
    M246_VG_db = [];
    if (_saved isEqualType [] && {count _saved >= 2} && {(_saved select 0) isEqualTo 1}) then {
        private _database = _saved select 1;
        if (_database isEqualType []) then {
            M246_VG_db = _database;
        };
    };
};

M246_VG_fnc_packCargo = {
    params ["_vehicle"];
    [
        getWeaponCargo _vehicle,
        getMagazineCargo _vehicle,
        getItemCargo _vehicle,
        getBackpackCargo _vehicle
    ]
};

M246_VG_fnc_restoreCargoSet = {
    params ["_vehicle", "_cargo", "_kind"];
    private _classes = _cargo param [0, []];
    private _counts = _cargo param [1, []];
    {
        private _count = _counts param [_forEachIndex, 0];
        if (_count > 0) then {
            switch (_kind) do {
                case "weapon": {_vehicle addWeaponCargoGlobal [_x, _count]};
                case "magazine": {_vehicle addMagazineCargoGlobal [_x, _count]};
                case "item": {_vehicle addItemCargoGlobal [_x, _count]};
                case "backpack": {_vehicle addBackpackCargoGlobal [_x, _count]};
            };
        };
    } forEach _classes;
};

M246_VG_fnc_serializeVehicle = {
    params ["_vehicle"];

    private _hitPoints = getAllHitPointsDamage _vehicle;
    private _worstDamage = damage _vehicle;
    {
        _worstDamage = _worstDamage max _x;
    } forEach (_hitPoints param [2, []]);

    private _textures = getObjectTextures _vehicle;
    private _pylons = getPylonMagazines _vehicle;
    private _weaponAmmo = [];
    {
        _weaponAmmo pushBack [_x, _vehicle ammo _x];
    } forEach (weapons _vehicle);

    private _aceFuel = -1;
    if (!isNil "ace_refuel_fnc_getFuel") then {
        _aceFuel = _vehicle call ace_refuel_fnc_getFuel;
    };

    private _attached = [];
    private _attachedClass = _vehicle getVariable ["OT_attachedClass", ""];
    private _attachedObject = _vehicle getVariable ["OT_attachedWeapon", objNull];
    if (_attachedClass isNotEqualTo "" && {!isNull _attachedObject}) then {
        private _attachedAmmo = [];
        {
            _attachedAmmo pushBack [_x, _attachedObject ammo _x];
        } forEach (_attachedObject weaponsTurret [0]);
        _attached = [_attachedClass, _attachedAmmo];
    };

    private _state = [
        _hitPoints,
        [_vehicle] call M246_VG_fnc_packCargo,
        _textures,
        _pylons,
        _vehicle getVariable ["OT_locked", false],
        _aceFuel,
        _weaponAmmo,
        _attached
    ];

    [_state, _worstDamage]
};

M246_VG_fnc_createStoredEntry = {
    params ["_vehicle", "_storageKey"];
    private _serialized = [_vehicle] call M246_VG_fnc_serializeVehicle;
    private _class = typeOf _vehicle;
    private _entryId = format ["%1_%2_%3", _storageKey, floor (serverTime * 1000), floor random 1000000000];
    [
        _entryId,
        _class,
        _vehicle getVariable ["name", ""],
        systemTimeUTC,
        damage _vehicle,
        _serialized select 1,
        fuel _vehicle,
        _serialized select 0
    ]
};

M246_VG_fnc_removeStoredVehicleFromWorld = {
    params ["_vehicle"];
    private _attachedObject = _vehicle getVariable ["OT_attachedWeapon", objNull];
    if (!isNull _attachedObject) then {deleteVehicle _attachedObject};
    deleteVehicle _vehicle;
};

M246_VG_fnc_restoreVehicle = {
    params ["_vehicle", "_entry"];

    private _overallDamage = _entry param [4, 0];
    private _fuel = _entry param [6, 1];
    private _state = _entry param [7, []];
    private _hitPoints = _state param [0, []];
    private _cargo = _state param [1, []];
    private _textures = _state param [2, []];
    private _pylons = _state param [3, []];
    private _locked = _state param [4, false];
    private _aceFuel = _state param [5, -1];
    private _weaponAmmo = _state param [6, []];
    private _attached = _state param [7, []];

    clearWeaponCargoGlobal _vehicle;
    clearMagazineCargoGlobal _vehicle;
    clearItemCargoGlobal _vehicle;
    clearBackpackCargoGlobal _vehicle;

    [_vehicle, _cargo param [0, [[], []]], "weapon"] call M246_VG_fnc_restoreCargoSet;
    [_vehicle, _cargo param [1, [[], []]], "magazine"] call M246_VG_fnc_restoreCargoSet;
    [_vehicle, _cargo param [2, [[], []]], "item"] call M246_VG_fnc_restoreCargoSet;
    [_vehicle, _cargo param [3, [[], []]], "backpack"] call M246_VG_fnc_restoreCargoSet;

    {
        if (_x isNotEqualTo "") then {
            _vehicle setObjectTextureGlobal [_forEachIndex, _x];
        };
    } forEach _textures;

    {
        _vehicle setPylonLoadOut [_forEachIndex + 1, _x, true];
    } forEach _pylons;

    {
        _x params ["_weapon", "_amount"];
        _vehicle setAmmo [_weapon, _amount];
    } forEach _weaponAmmo;

    _vehicle setFuel _fuel;
    if (_aceFuel >= 0 && {!isNil "ace_refuel_fnc_setFuel"}) then {
        [_vehicle, _aceFuel] call ace_refuel_fnc_setFuel;
    };

    _vehicle setDamage _overallDamage;
    private _hitNames = _hitPoints param [0, []];
    private _hitDamage = _hitPoints param [2, []];
    {
        private _amount = _hitDamage param [_forEachIndex, 0];
        // Restore every saved component, including explicitly undamaged ones.
        _vehicle setHitPointDamage [_x, _amount, false];
    } forEach _hitNames;

    _vehicle setVariable ["OT_locked", _locked, true];

    if (_attached isNotEqualTo [] && {!isNil "OT_fnc_initAttached"}) then {
        _attached params ["_attachedClass", "_attachedAmmo"];
        _vehicle setVariable ["OT_attachedClass", _attachedClass, true];
        [_vehicle, _attachedAmmo] call OT_fnc_initAttached;
    };
};

M246_VG_fnc_serverRequestList = {
    if (!isServer) exitWith {};
    params [["_facility", objNull], ["_scope", "personal"]];

    private _player = [remoteExecutedOwner] call M246_VG_fnc_getRemotePlayer;
    private _access = [_player, _facility] call M246_VG_fnc_validateFacilityAccess;
    if !(_access select 0) exitWith {
        [_access select 1] remoteExecCall ["M246_VG_fnc_clientNotify", remoteExecutedOwner];
    };

    private _uid = getPlayerUID _player;
    private _storage = [_uid, _scope] call M246_VG_fnc_resolveStorageScope;
    if !(_storage select 0) exitWith {
        [_storage select 4] remoteExecCall ["M246_VG_fnc_clientNotify", owner _player];
    };
    private _storageKey = _storage select 1;
    private _scopeLabel = _storage select 2;
    private _maximum = _storage select 3;
    private _facilityType = [_facility] call M246_VG_fnc_facilityType;
    private _entries = [_scope, _storageKey] call M246_VG_fnc_scopeGetEntries;
    private _summaries = [];

    {
        private _class = _x select 1;
        if ([_class, _facilityType, "retrieve"] call M246_VG_fnc_vehicleAllowed) then {
            private _displayName = getText (configFile >> "CfgVehicles" >> _class >> "displayName");
            if (_displayName isEqualTo "") then {_displayName = _class};
            _summaries pushBack [
                _x select 0,
                _class,
                _displayName,
                _x select 2,
                _x select 4,
                _x select 5,
                _x select 6,
                _x select 3
            ];
        };
    } forEach _entries;

    [_facility, _facilityType, _summaries, count _entries, _maximum, _scope, _scopeLabel]
        remoteExecCall ["M246_VG_fnc_clientReceiveList", owner _player];
};

M246_VG_fnc_serverStore = {
    if (!isServer) exitWith {};
    params [["_facility", objNull], ["_vehicle", objNull], ["_scope", "personal"]];

    private _targetOwner = remoteExecutedOwner;
    private _player = [_targetOwner] call M246_VG_fnc_getRemotePlayer;
    private _access = [_player, _facility] call M246_VG_fnc_validateFacilityAccess;
    if !(_access select 0) exitWith {
        [_access select 1] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };
    if (isNull _vehicle || {!alive _vehicle}) exitWith {
        ["That vehicle is unavailable or destroyed."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };
    if (_vehicle getVariable ["M246_VG_storing", false]) exitWith {
        ["That vehicle is already being stored."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    private _class = typeOf _vehicle;
    private _facilityType = [_facility] call M246_VG_fnc_facilityType;
    if !([_class, _facilityType, "store"] call M246_VG_fnc_vehicleAllowed) exitWith {
        ["Only planes, helicopters, cars, trucks, and boats can be stored."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };
    private _vehicleSearchDistance = [_facilityType] call M246_VG_fnc_facilityVehicleSearchDistance;
    if ((_vehicle distance2D _facility) > _vehicleSearchDistance) exitWith {
        ["Park the vehicle closer to the garage point."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };
    if ((abs speed _vehicle) > 1 || {isEngineOn _vehicle} || {(crew _vehicle) isNotEqualTo []}) exitWith {
        ["Stop, shut down, and empty the vehicle before storing it."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    private _uid = getPlayerUID _player;
    private _storage = [_uid, _scope] call M246_VG_fnc_resolveStorageScope;
    if !(_storage select 0) exitWith {
        [_storage select 4] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };
    private _storageKey = _storage select 1;
    private _scopeLabel = _storage select 2;
    private _maximum = _storage select 3;

    private _ownershipAllowed = true;
    private _vehicleOwner = [_vehicle] call M246_VG_fnc_getVehicleStorageOwner;
    private _currentScope = _vehicleOwner select 0;
    private _currentKey = _vehicleOwner select 1;
    if (_currentScope isEqualTo "personal" && {_currentKey isNotEqualTo _uid}) then {
        _ownershipAllowed = false;
    };
    if (_currentScope isEqualTo "group" && {!(_scope isEqualTo "group" && {_currentKey isEqualTo _storageKey})}) then {
        _ownershipAllowed = false;
    };
    if (_currentScope isEqualTo "") then {
        if (!isNil "OT_fnc_getOwner") then {
            private _otOwner = _vehicle call OT_fnc_getOwner;
            if (!isNil "_otOwner" && {_otOwner isEqualType ""} && {_otOwner isNotEqualTo ""} && {_otOwner isNotEqualTo _uid}) then {
                _ownershipAllowed = false;
            };
        };
    };
    if (!_ownershipAllowed) exitWith {
        ["You cannot store another player or RP group's vehicle."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    private _entries = [_scope, _storageKey] call M246_VG_fnc_scopeGetEntries;
    if ((count _entries) >= _maximum) exitWith {
        [format ["%1 is full (%2 vehicles).", _scopeLabel, _maximum]]
            remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    _vehicle setVariable ["M246_VG_storing", true, true];
    private _entry = [_vehicle, _storageKey] call M246_VG_fnc_createStoredEntry;

    _entries pushBack _entry;
    [_scope, _storageKey, _entries] call M246_VG_fnc_scopeSetEntries;
    [] call M246_VG_fnc_serverSave;

    [_vehicle] call M246_VG_fnc_removeStoredVehicleFromWorld;

    private _displayName = getText (configFile >> "CfgVehicles" >> _class >> "displayName");
    if (_displayName isEqualTo "") then {_displayName = _class};
    [format ["%1 stored in %2 at %3%% overall damage.", _displayName, _scopeLabel, round ((_entry select 4) * 100)]]
        remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
};

M246_VG_fnc_serverRetrieve = {
    if (!isServer) exitWith {};
    params [
        ["_facility", objNull],
        ["_entryId", ""],
        ["_position", [0, 0, 0]],
        ["_direction", 0],
        ["_scope", "personal"]
    ];

    private _targetOwner = remoteExecutedOwner;
    private _player = [_targetOwner] call M246_VG_fnc_getRemotePlayer;
    private _access = [_player, _facility] call M246_VG_fnc_validateFacilityAccess;
    if !(_access select 0) exitWith {
        [_access select 1] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };
    if (_entryId in M246_VG_busyEntries) exitWith {
        ["That vehicle is already being retrieved."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    private _uid = getPlayerUID _player;
    private _storage = [_uid, _scope] call M246_VG_fnc_resolveStorageScope;
    if !(_storage select 0) exitWith {
        [_storage select 4] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };
    private _storageKey = _storage select 1;
    private _entries = [_scope, _storageKey] call M246_VG_fnc_scopeGetEntries;
    private _entryIndex = _entries findIf {(_x select 0) isEqualTo _entryId};
    if (_entryIndex < 0) exitWith {
        ["That stored vehicle no longer exists."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    private _entry = _entries select _entryIndex;
    private _class = _entry select 1;
    private _facilityType = [_facility] call M246_VG_fnc_facilityType;
    private _placement = [_facility, _facilityType, _position, _class, objNull] call M246_VG_fnc_validatePlacement;
    if !(_placement select 0) exitWith {
        [format ["Cannot place vehicle: %1.", _placement select 1]]
            remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    M246_VG_busyEntries pushBack _entryId;
    private _vehicle = createVehicle [_class, _position, [], 0, "CAN_COLLIDE"];
    if (isNull _vehicle) exitWith {
        private _busyIndex = M246_VG_busyEntries find _entryId;
        if (_busyIndex >= 0) then {M246_VG_busyEntries deleteAt _busyIndex};
        ["Vehicle creation failed; it remains safely stored."] remoteExecCall ["M246_VG_fnc_clientNotify", _targetOwner];
    };

    _vehicle enableSimulationGlobal false;
    _vehicle setDir _direction;
    if (_class isKindOf "Ship") then {
        _vehicle setVehiclePosition [_position, [], 0, "CAN_COLLIDE"];
    } else {
        _vehicle setPosATL _position;
    };
    _vehicle setVectorUp ([[0, 0, 1], surfaceNormal _position] select !(_class isKindOf "Ship"));
    [_vehicle, _entry] call M246_VG_fnc_restoreVehicle;

    private _customName = _entry select 2;
    _vehicle setVariable ["name", _customName, true];
    _vehicle setVariable ["OT_spawntrack", true, true];
    _vehicle setVariable ["M246_VG_entryId", _entryId, true];
    _vehicle setVariable ["M246_VG_storageScope", _scope, true];
    _vehicle setVariable ["M246_VG_storageKey", _storageKey, true];
    _vehicle setVariable ["M246_VG_lastActive", serverTime, true];
    [_vehicle] call M246_VG_fnc_registerActiveVehicle;
    if (!isNil "OT_fnc_setOwner") then {
        if (_scope isEqualTo "group") then {
            [_vehicle, [_storageKey] call M246_VG_fnc_groupOwnerToken] call OT_fnc_setOwner;
            _vehicle setVariable ["OT_locked", false, true];
        } else {
            [_vehicle, _uid] call OT_fnc_setOwner;
        };
    } else {
        private _fallbackOwner = [_uid, [_storageKey] call M246_VG_fnc_groupOwnerToken] select (_scope isEqualTo "group");
        _vehicle setVariable ["owner", _fallbackOwner, true];
    };
    _vehicle enableSimulationGlobal true;

    _entries deleteAt _entryIndex;
    [_scope, _storageKey, _entries] call M246_VG_fnc_scopeSetEntries;
    [] call M246_VG_fnc_serverSave;
    private _busyIndex = M246_VG_busyEntries find _entryId;
    if (_busyIndex >= 0) then {M246_VG_busyEntries deleteAt _busyIndex};

    private _displayName = getText (configFile >> "CfgVehicles" >> _class >> "displayName");
    if (_displayName isEqualTo "") then {_displayName = _class};
    [_vehicle, _displayName] remoteExecCall ["M246_VG_fnc_clientRetrieved", owner _player];
};

M246_VG_fnc_serverInit = {
    if (!isServer) exitWith {};
    M246_VG_busyEntries = [];
    M246_VG_activeVehicles = [];
    [] call M246_VG_fnc_serverLoad;
    [] call M246_VG_fnc_serverLoadGroups;
    [] spawn M246_VG_fnc_serverInactivityMonitor;
    diag_log format [
        "Virtual Garage by master246c: loaded %1 personal garage(s), %2 RP group(s), and %3 shared garage(s)",
        count M246_VG_db,
        count M246_VG_groups,
        count M246_VG_groupDb
    ];
};

M246_VG_fnc_formatStoredAt = {
    params ["_date"];
    if !(_date isEqualType [] && {count _date >= 5}) exitWith {"Unknown"};
    format ["%1-%2-%3 %4:%5 UTC", _date select 0, _date select 1, _date select 2, _date select 3, _date select 4]
};

M246_VG_fnc_clientReceiveList = {
    _this spawn {
        params ["_facility", "_facilityType", "_summaries", "_totalCount", "_maximum", "_scope", "_scopeLabel"];
        if (isNull _facility) exitWith {"Garage point unavailable." call M246_VG_fnc_notify};
        M246_VG_currentFacility = _facility;
        M246_VG_currentFacilityType = _facilityType;
        M246_VG_currentList = _summaries;
        M246_VG_currentTotal = _totalCount;
        M246_VG_currentMaximum = _maximum;
        M246_VG_currentScope = _scope;
        M246_VG_currentScopeLabel = _scopeLabel;
        if (isNull (uiNamespace getVariable ["M246_VG_display", displayNull])) then {
            createDialog "M246_VG_Dialog";
        } else {
            [] call M246_VG_fnc_refreshDialog;
        };
    };
};

M246_VG_fnc_refreshDialog = {
    disableSerialization;
    private _display = uiNamespace getVariable ["M246_VG_display", displayNull];
    if (isNull _display) exitWith {};
    private _list = _display displayCtrl 88010;
    lbClear _list;

    {
        private _displayName = _x select 2;
        private _customName = _x select 3;
        private _label = [_displayName, format ["%1 (%2)", _customName, _displayName]] select (_customName isNotEqualTo "");
        private _row = _list lbAdd format ["%1  |  Damage %2%%  |  Fuel %3%%", _label, round ((_x select 4) * 100), round ((_x select 6) * 100)];
        _list lbSetData [_row, _x select 0];
    } forEach M246_VG_currentList;

    private _facilityLabel = [M246_VG_currentFacilityType] call M246_VG_fnc_facilityLabel;
    (_display displayCtrl 88002) ctrlSetText format ["%1  •  %2/%3", _facilityLabel, M246_VG_currentTotal, M246_VG_currentMaximum];
    (_display displayCtrl 88015) ctrlSetText M246_VG_currentScopeLabel;
    (_display displayCtrl 88020) ctrlSetBackgroundColor ([[0.10, 0.11, 0.12, 1], [0.16, 0.42, 0.23, 1]] select (M246_VG_currentScope isEqualTo "personal"));
    (_display displayCtrl 88021) ctrlSetBackgroundColor ([[0.10, 0.11, 0.12, 1], [0.16, 0.42, 0.23, 1]] select (M246_VG_currentScope isEqualTo "group"));

    if ((count M246_VG_currentList) > 0) then {
        _list lbSetCurSel 0;
    } else {
        (_display displayCtrl 88011) ctrlSetStructuredText parseText "<t size='1.1'>No compatible vehicles are stored.</t><br/><br/>Planes and helicopters appear at hangars, airports, and helipads. Boats appear at docks. Cars and trucks appear everywhere.";
        (_display displayCtrl 88012) ctrlEnable false;
    };
};

M246_VG_fnc_dialogSelectionChanged = {
    disableSerialization;
    params ["_control", "_selectedIndex"];
    private _display = ctrlParent _control;
    private _button = _display displayCtrl 88012;
    private _details = _display displayCtrl 88011;
    if (_selectedIndex < 0) exitWith {
        _button ctrlEnable false;
        _details ctrlSetStructuredText parseText "Select a vehicle.";
    };

    private _entryId = _control lbData _selectedIndex;
    private _index = M246_VG_currentList findIf {(_x select 0) isEqualTo _entryId};
    if (_index < 0) exitWith {_button ctrlEnable false};

    private _entry = M246_VG_currentList select _index;
    private _name = _entry select 2;
    if ((_entry select 3) isNotEqualTo "") then {
        _name = format ["%1<br/><t size='0.8' color='#bbbbbb'>%2</t>", _entry select 3, _entry select 2];
    };
    private _storedAt = [_entry select 7] call M246_VG_fnc_formatStoredAt;
    _details ctrlSetStructuredText parseText format [
        "<t size='1.25' color='#8fe39f'>%1</t><br/><br/><t color='#dddddd'>Overall damage</t><br/><t size='1.45'>%2%%</t><br/><br/><t color='#dddddd'>Worst component</t><br/>%3%%<br/><br/><t color='#dddddd'>Fuel</t><br/>%4%%<br/><br/><t color='#aaaaaa'>Stored %5</t>",
        _name,
        round ((_entry select 4) * 100),
        round ((_entry select 5) * 100),
        round ((_entry select 6) * 100),
        _storedAt
    ];
    _button ctrlEnable true;
};

M246_VG_fnc_openGarage = {
    params ["_facility"];
    if (missionNamespace getVariable ["M246_VG_placementActive", false]) exitWith {
        "Finish or cancel vehicle placement first." call M246_VG_fnc_notify;
    };
    M246_VG_currentScope = "personal";
    [_facility, M246_VG_currentScope] remoteExecCall ["M246_VG_fnc_serverRequestList", 2];
};

M246_VG_fnc_switchGarageScope = {
    params ["_scope"];
    if (isNull M246_VG_currentFacility) exitWith {};
    [M246_VG_currentFacility, _scope] remoteExecCall ["M246_VG_fnc_serverRequestList", 2];
};

M246_VG_fnc_retrieveSelected = {
    disableSerialization;
    private _display = uiNamespace getVariable ["M246_VG_display", displayNull];
    if (isNull _display) exitWith {};
    private _list = _display displayCtrl 88010;
    private _selected = lbCurSel _list;
    if (_selected < 0) exitWith {};
    private _entryId = _list lbData _selected;
    private _index = M246_VG_currentList findIf {(_x select 0) isEqualTo _entryId};
    if (_index < 0) exitWith {};
    private _summary = M246_VG_currentList select _index;
    closeDialog 0;
    [_entryId, _summary select 1, M246_VG_currentFacility, M246_VG_currentFacilityType, M246_VG_currentScope] spawn M246_VG_fnc_beginPlacement;
};

M246_VG_fnc_cleanupPlacement = {
    private _placement = missionNamespace getVariable ["M246_VG_placement", []];
    if (_placement isEqualTo []) exitWith {};

    private _preview = _placement param [4, objNull];
    if (!isNull _preview) then {deleteVehicle _preview};

    private _missionHandlers = missionNamespace getVariable ["M246_VG_placementMissionHandlers", []];
    if ((count _missionHandlers) >= 2) then {
        removeMissionEventHandler ["EachFrame", _missionHandlers select 0];
        removeMissionEventHandler ["Draw3D", _missionHandlers select 1];
    };

    private _display = findDisplay 46;
    private _displayHandlers = missionNamespace getVariable ["M246_VG_placementDisplayHandlers", []];
    if (!isNull _display && {(count _displayHandlers) >= 2}) then {
        _display displayRemoveEventHandler ["KeyDown", _displayHandlers select 0];
        _display displayRemoveEventHandler ["MouseButtonDown", _displayHandlers select 1];
    };

    missionNamespace setVariable ["M246_VG_placement", []];
    missionNamespace setVariable ["M246_VG_placementActive", false];
    missionNamespace setVariable ["M246_VG_placementMissionHandlers", []];
    missionNamespace setVariable ["M246_VG_placementDisplayHandlers", []];
    hintSilent "";
};

M246_VG_fnc_cancelPlacement = {
    [] call M246_VG_fnc_cleanupPlacement;
    "Vehicle placement cancelled; it remains stored." call M246_VG_fnc_notify;
};

M246_VG_fnc_confirmPlacement = {
    private _placement = missionNamespace getVariable ["M246_VG_placement", []];
    if (_placement isEqualTo []) exitWith {};
    if !(_placement param [6, false]) exitWith {
        format ["Cannot place here: %1.", _placement param [7, "Position blocked"]] call M246_VG_fnc_notify;
    };

    private _facility = _placement select 2;
    private _entryId = _placement select 0;
    private _position = _placement select 8;
    private _direction = _placement select 5;
    private _scope = _placement select 9;
    [] call M246_VG_fnc_cleanupPlacement;
    [_facility, _entryId, _position, _direction, _scope] remoteExecCall ["M246_VG_fnc_serverRetrieve", 2];
};

M246_VG_fnc_placementKeyDown = {
    params ["_display", "_key"];
    private _placement = missionNamespace getVariable ["M246_VG_placement", []];
    if (_placement isEqualTo []) exitWith {false};

    switch (_key) do {
        case 1: {[] call M246_VG_fnc_cancelPlacement; true};
        case 16: {
            _placement set [5, ((_placement select 5) - 5 + 360) % 360];
            true
        };
        case 18: {
            _placement set [5, ((_placement select 5) + 5) % 360];
            true
        };
        case 28: {[] call M246_VG_fnc_confirmPlacement; true};
        case 57: {[] call M246_VG_fnc_confirmPlacement; true};
        default {false};
    }
};

M246_VG_fnc_placementMouseDown = {
    params ["_display", "_button"];
    if !(missionNamespace getVariable ["M246_VG_placementActive", false]) exitWith {false};
    if (_button isEqualTo 0) exitWith {[] call M246_VG_fnc_confirmPlacement; true};
    if (_button isEqualTo 1) exitWith {[] call M246_VG_fnc_cancelPlacement; true};
    false
};

M246_VG_fnc_updatePlacement = {
    private _placement = missionNamespace getVariable ["M246_VG_placement", []];
    if (_placement isEqualTo []) exitWith {};

    private _position = screenToWorld [0.5, 0.5];
    _position set [2, 0];
    private _preview = _placement select 4;
    private _direction = _placement select 5;
    private _isBoat = (_placement select 1) isKindOf "Ship";
    _preview setDir _direction;
    if (_isBoat) then {
        _preview setVehiclePosition [_position, [], 0, "CAN_COLLIDE"];
    } else {
        _preview setPosATL _position;
    };
    _preview setVectorUp ([[0, 0, 1], surfaceNormal _position] select !_isBoat);

    private _validation = [
        _placement select 2,
        _placement select 3,
        _position,
        _placement select 1,
        _preview
    ] call M246_VG_fnc_validatePlacement;
    _placement set [6, _validation select 0];
    _placement set [7, _validation select 1];
    _placement set [8, _position];
};

M246_VG_fnc_drawPlacement = {
    private _placement = missionNamespace getVariable ["M246_VG_placement", []];
    if (_placement isEqualTo []) exitWith {};
    private _valid = _placement select 6;
    private _color = [[0.95, 0.2, 0.15, 1], [0.2, 0.95, 0.35, 1]] select _valid;
    private _text = format [
        "%1 | Left click/Space: place | Q/E: rotate | Right click/Esc: cancel",
        _placement select 7
    ];
    drawIcon3D ["\A3\ui_f\data\map\markers\military\dot_CA.paa", _color, _placement select 8, 1.1, 1.1, 0, _text, 2, 0.034, "RobotoCondensed", "center", true];
};

M246_VG_fnc_beginPlacement = {
    params ["_entryId", "_class", "_facility", "_facilityType", ["_scope", "personal"]];
    waitUntil {!isNull findDisplay 46};
    if (missionNamespace getVariable ["M246_VG_placementActive", false]) exitWith {};

    private _start = getPosATL player;
    private _preview = createVehicleLocal [_class, _start, [], 0, "CAN_COLLIDE"];
    if (isNull _preview) exitWith {"Unable to create placement preview." call M246_VG_fnc_notify};
    _preview enableSimulation false;
    _preview allowDamage false;
    _preview lock true;
    {
        _preview setObjectTexture [_forEachIndex, "#(argb,8,8,3)color(0.15,0.85,0.25,0.55,ca)"];
    } forEach (getObjectTextures _preview);

    private _placementHint = ["Aim at clear ground", "Aim at clear water"] select (_class isKindOf "Ship");
    private _placement = [_entryId, _class, _facility, _facilityType, _preview, getDir player, false, _placementHint, _start, _scope];
    missionNamespace setVariable ["M246_VG_placement", _placement];
    missionNamespace setVariable ["M246_VG_placementActive", true];

    private _eachFrame = addMissionEventHandler ["EachFrame", {[] call M246_VG_fnc_updatePlacement}];
    private _draw3D = addMissionEventHandler ["Draw3D", {[] call M246_VG_fnc_drawPlacement}];
    missionNamespace setVariable ["M246_VG_placementMissionHandlers", [_eachFrame, _draw3D]];

    private _display = findDisplay 46;
    private _key = _display displayAddEventHandler ["KeyDown", {_this call M246_VG_fnc_placementKeyDown}];
    private _mouse = _display displayAddEventHandler ["MouseButtonDown", {_this call M246_VG_fnc_placementMouseDown}];
    missionNamespace setVariable ["M246_VG_placementDisplayHandlers", [_key, _mouse]];
};

M246_VG_fnc_storeNearest = {
    params ["_facility"];
    [_facility] spawn {
        params ["_facility"];
        private _facilityType = [_facility] call M246_VG_fnc_facilityType;
        private _vehicleSearchDistance = [_facilityType] call M246_VG_fnc_facilityVehicleSearchDistance;
        private _playerSelectionDistance = [_facilityType] call M246_VG_fnc_facilityPlayerVehicleSelectionDistance;
        private _vehicles = nearestObjects [_facility, ["Car", "Air", "Ship"], _vehicleSearchDistance, true] select {
            alive _x
                && {[typeOf _x, _facilityType, "store"] call M246_VG_fnc_vehicleAllowed}
                && {(crew _x) isEqualTo []}
                && {(abs speed _x) <= 1}
                && {!isEngineOn _x}
                && {(_x distance2D player) <= _playerSelectionDistance}
                && {!(_x getVariable ["M246_VG_storing", false])}
        };

        if (_vehicles isEqualTo []) exitWith {
            "No empty, stopped plane, helicopter, car, truck, or boat is close enough to you and this garage point." call M246_VG_fnc_notify;
        };
        _vehicles = [_vehicles, [], {_x distance2D player}, "ASCEND"] call BIS_fnc_sortBy;
        private _vehicle = _vehicles select 0;
        private _displayName = getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "displayName");
        if (_displayName isEqualTo "") then {_displayName = typeOf _vehicle};
        M246_VG_storeFacility = _facility;
        M246_VG_storeVehicle = _vehicle;
        M246_VG_storeDisplayName = _displayName;
        createDialog "M246_VG_StoreDialog";
    };
};

M246_VG_fnc_refreshStoreDialog = {
    disableSerialization;
    private _display = uiNamespace getVariable ["M246_VG_storeDisplay", displayNull];
    if (isNull _display) exitWith {};
    private _vehicle = missionNamespace getVariable ["M246_VG_storeVehicle", objNull];
    if (isNull _vehicle) exitWith {closeDialog 0};
    (_display displayCtrl 88202) ctrlSetStructuredText parseText format [
        "<t size='1.2' color='#8fe39f'>%1</t><br/><br/>Overall damage: %2%%<br/>Fuel: %3%%<br/><br/>Choose its destination. Donating to the group makes it a shared group vehicle.",
        M246_VG_storeDisplayName,
        round ((damage _vehicle) * 100),
        round ((fuel _vehicle) * 100)
    ];
};

M246_VG_fnc_chooseStoreScope = {
    params ["_scope"];
    private _facility = missionNamespace getVariable ["M246_VG_storeFacility", objNull];
    private _vehicle = missionNamespace getVariable ["M246_VG_storeVehicle", objNull];
    if (isNull _facility || {isNull _vehicle}) exitWith {closeDialog 0};
    closeDialog 0;
    [_facility, _vehicle, _scope] remoteExecCall ["M246_VG_fnc_serverStore", 2];
};

M246_VG_fnc_addFacilityActions = {
    params ["_facility"];
    if (isNull _facility || {_facility getVariable ["M246_VG_actionsAdded", false]}) exitWith {};
    _facility setVariable ["M246_VG_actionsAdded", true];

    private _facilityType = [_facility] call M246_VG_fnc_facilityType;
    private _accessDistance = [_facilityType] call M246_VG_fnc_facilityAccessDistance;
    private _condition = format ["alive _target && {_this distance2D _target <= %1} && {!(missionNamespace getVariable ['M246_VG_placementActive', false])}", _accessDistance];
    _facility addAction [
        "<t color='#8FE39F'>Open Virtual Garage</t>",
        {params ["_target"]; [_target] call M246_VG_fnc_openGarage},
        nil,
        7,
        true,
        true,
        "",
        _condition,
        _accessDistance
    ];
    _facility addAction [
        "<t color='#F3D37A'>Store Nearby Vehicle</t>",
        {params ["_target"]; [_target] call M246_VG_fnc_storeNearest},
        nil,
        6.9,
        true,
        true,
        "",
        _condition,
        _accessDistance
    ];
};

M246_VG_fnc_clientRetrieved = {
    params ["_vehicle", "_displayName"];
    if (!isNull _vehicle) then {player reveal _vehicle};
    format ["%1 retrieved with its stored damage and fuel.", _displayName] call M246_VG_fnc_notify;
};

M246_VG_fnc_clientInit = {
    waitUntil {!isNull player && {time > 0}};
    M246_VG_currentList = [];
    M246_VG_currentFacility = objNull;
    M246_VG_currentFacilityType = "";
    M246_VG_currentScope = "personal";
    M246_VG_currentScopeLabel = "Personal Garage";
    M246_VG_groupSnapshot = [];
    M246_VG_myGroupId = "";
    M246_VG_myGroupRole = "";
    missionNamespace setVariable ["M246_VG_placementActive", false];
    private _lastFacilityScanPosition = [-10000, -10000, 0];
    private _lastFacilityScanTime = -M246_VG_facilityRescanSeconds;

    while {true} do {
        if (alive player) then {
            if !(player getVariable ["M246_VG_clientHandlersAdded", false]) then {
                player setVariable ["M246_VG_clientHandlersAdded", true];
                player addEventHandler ["GetInMan", {
                    params ["_unit", "_position", "_vehicle"];
                    if (!isNull _vehicle && {[typeOf _vehicle] call M246_VG_fnc_isSupportedVehicle}) then {
                        [_vehicle] remoteExecCall ["M246_VG_fnc_serverVehicleEntered", 2];
                    };
                }];
                player addAction [
                    "<t color='#91B9FF'>Open RP Groups</t>",
                    {[] call M246_VG_fnc_openGroupMenu},
                    nil,
                    5.8,
                    false,
                    true,
                    "",
                    "alive _this && {!(missionNamespace getVariable ['M246_VG_placementActive', false])}",
                    2
                ];
            };
            private _playerPosition = getPosATL player;
            if ((time - _lastFacilityScanTime) >= M246_VG_facilityRescanSeconds
                || {_playerPosition distance2D _lastFacilityScanPosition >= M246_VG_facilityRescanMoveDistance}) then {
                private _facilities = nearestObjects [player, M246_VG_allFacilityClasses, M246_VG_scanDistance, true];
                {[_x] call M246_VG_fnc_addFacilityActions} forEach _facilities;
                _lastFacilityScanPosition = _playerPosition;
                _lastFacilityScanTime = time;
            };
        };
        sleep M246_VG_clientLoopSeconds;
    };
};
