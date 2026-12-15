/*
    Performance - master246c - Overthrow CE Headless Client Manager

    Moves stable foot-garrison groups and ordinary ambient walking civilians to
    HC1 while preserving player groups, vehicles, reserved squads, shops,
    mayors, recruits, mission characters, and explicitly blocked AI.
*/

if (!isServer) exitWith {};

M246_HC_TargetShare = missionNamespace getVariable ["M246_HC_TargetShare", 1.0];
M246_HC_MaxUnits = missionNamespace getVariable ["M246_HC_MaxUnits", 400];
M246_HC_MaxGroupsPerPass = missionNamespace getVariable ["M246_HC_MaxGroupsPerPass", 4];
M246_HC_StableSeconds = missionNamespace getVariable ["M246_HC_StableSeconds", 20];
M246_HC_ScanSeconds = missionNamespace getVariable ["M246_HC_ScanSeconds", 10];
M246_HC_DiagnosticSeconds = missionNamespace getVariable ["M246_HC_DiagnosticSeconds", 60];
M246_HC_EnableAmbientCivilians = missionNamespace getVariable ["M246_HC_EnableAmbientCivilians", true];
M246_HC_MaxAmbientCivilians = missionNamespace getVariable ["M246_HC_MaxAmbientCivilians", 100];

waitUntil {
    sleep 1;
    !isNil "server" && {!isNull server} && {!isNil "OT_fnc_hasOwner"}
};

private _candidate = {
    params ["_group", "_reservedGroups"];

    if (isNull _group || {!local _group}) exitWith {false};
    if (_group in _reservedGroups) exitWith {false};
    if !((side _group) in [west, east, independent]) exitWith {false};
    if (_group getVariable ["Vcm_Disable", false]) exitWith {false};
    if (_group getVariable ["M246_HC_Block", false]) exitWith {false};

    private _units = units _group;
    if (_units isEqualTo []) exitWith {false};
    if ((_units findIf {isPlayer _x}) >= 0) exitWith {false};
    if ((_units findIf {!isNull (objectParent _x)}) >= 0) exitWith {false};
    if ((_units findIf {_x getVariable ["OT_spawntrack", false]}) >= 0) exitWith {false};
    if ((_units findIf {_x getVariable ["hvt", false]}) >= 0) exitWith {false};
    if ((_units findIf {_x getVariable ["NOAI", false]}) >= 0) exitWith {false};
    if ((_units findIf {_x call OT_fnc_hasOwner}) >= 0) exitWith {false};

    // A non-empty Overthrow garrison tag distinguishes safe campaign groups
    // from unrelated or transient mission AI.
    if ((_units findIf {
        private _tag = _x getVariable ["garrison", ""];
        !(_tag isEqualType "") || {_tag isEqualTo ""}
    }) >= 0) exitWith {false};

    true
};

private _ambientCivilianCandidate = {
    params ["_group", "_reservedGroups"];

    if (!M246_HC_EnableAmbientCivilians) exitWith {false};
    if (isNull _group || {!local _group}) exitWith {false};
    if (_group in _reservedGroups) exitWith {false};
    if !(side _group isEqualTo civilian) exitWith {false};
    if (_group getVariable ["M246_HC_Block", false]) exitWith {false};

    // initCivilianGroup applies both of these to ordinary virtualized town
    // pedestrians. Requiring them avoids shops and most mission-created NPCs.
    if !(_group getVariable ["VCM_Disable", false]) exitWith {false};
    if !(_group getVariable ["lambs_danger_disableGroupAI", false]) exitWith {false};

    private _units = units _group;
    if (_units isEqualTo []) exitWith {false};
    if ((_units findIf {isPlayer _x}) >= 0) exitWith {false};
    if ((_units findIf {!isNull (objectParent _x)}) >= 0) exitWith {false};
    if ((_units findIf {_x getVariable ["OT_spawntrack", false]}) >= 0) exitWith {false};
    if ((_units findIf {_x getVariable ["hvt", false]}) >= 0) exitWith {false};
    if ((_units findIf {_x call OT_fnc_hasOwner}) >= 0) exitWith {false};

    // Overthrow's initCivilian marks ambient pedestrians with civ=true. Keep
    // all interactive or persistent civilian roles on the dedicated server.
    if ((_units findIf {!(_x getVariable ["civ", false])}) >= 0) exitWith {false};
    if ((_units findIf {
        _x getVariable ["mayor", false] ||
        {_x getVariable ["shopcheck", false]} ||
        {_x getVariable ["gundealer", false]} ||
        {_x getVariable ["carshop", false]} ||
        {_x getVariable ["factionrep", false]}
    }) >= 0) exitWith {false};
    if ((_units findIf {
        private _home = _x getVariable ["hometown", ""];
        !(_home isEqualType "") || {_home isEqualTo ""}
    }) >= 0) exitWith {false};

    true
};

private _lastStatus = [];
private _lastDiagnostic = -1e9;
private _lastHCOwner = -1;
diag_log "M246 Performance HC Manager: started; waiting for HC1";

while {true} do {
    private _clients = (entities "HeadlessClient_F") select {owner _x > 2};
    private _namedIndex = _clients findIf {(vehicleVarName _x) isEqualTo "HC1"};
    private _hc = if (_namedIndex >= 0) then {_clients # _namedIndex} else {_clients param [0, objNull]};

    if (isNull _hc) then {
        private _status = ["WAITING", 0, 0, 0];
        if !(_status isEqualTo _lastStatus) then {
            missionNamespace setVariable ["M246_HC_Status", _status, true];
            _lastStatus = _status;
            diag_log "M246 Performance HC Manager: HC1 not connected";
        };
        sleep M246_HC_ScanSeconds;
        continue;
    };

    private _hcOwner = owner _hc;
    private _reservedGroups = [];
    {
        if (_x isEqualType [] && {count _x > 2} && {(_x # 2) isEqualType grpNull}) then {
            _reservedGroups pushBackUnique (_x # 2);
        };
    } forEach (server getVariable ["squads", []]);

    private _hcGroups = allGroups select {groupOwner _x isEqualTo _hcOwner};
    private _managedHCGroups = _hcGroups select {
        _x getVariable ["M246_HC_Managed", false] ||
        {_x getVariable ["FSO_HC_Managed", false]}
    };
    private _eligibleServerGroups = allGroups select {
        [_x, _reservedGroups] call _candidate
    };
    private _eligibleAmbientGroups = allGroups select {
        [_x, _reservedGroups] call _ambientCivilianCandidate
    };
    private _eligibleAmbientUnits = 0;
    {_eligibleAmbientUnits = _eligibleAmbientUnits + count (units _x)} forEach _eligibleAmbientGroups;

    private _managedAmbientGroups = _managedHCGroups select {
        (_x getVariable ["M246_HC_Class", "COMBAT"]) isEqualTo "AMBIENT_CIV"
    };
    private _managedAmbientUnits = 0;
    {_managedAmbientUnits = _managedAmbientUnits + count (units _x)} forEach _managedAmbientGroups;

    // Never let ambient civilians crowd combat groups out of the HC budget.
    // Select whole groups up to the separate civilian cap.
    private _ambientBudget = (M246_HC_MaxAmbientCivilians - _managedAmbientUnits) max 0;
    private _selectedAmbientGroups = [];
    private _selectedAmbientUnits = 0;
    {
        private _unitCount = count (units _x);
        if (_selectedAmbientUnits + _unitCount <= _ambientBudget) then {
            _selectedAmbientGroups pushBack _x;
            _selectedAmbientUnits = _selectedAmbientUnits + _unitCount;
        };
    } forEach _eligibleAmbientGroups;
    _eligibleServerGroups append _selectedAmbientGroups;

    private _hcUnits = 0;
    {_hcUnits = _hcUnits + count (units _x)} forEach _hcGroups;
    private _managedHCUnits = 0;
    {_managedHCUnits = _managedHCUnits + count (units _x)} forEach _managedHCGroups;
    private _eligibleServerUnits = 0;
    {_eligibleServerUnits = _eligibleServerUnits + count (units _x)} forEach _eligibleServerGroups;

    private _eligibleTotal = _eligibleServerUnits + _managedHCUnits;
    private _targetHCUnits = (round (_eligibleTotal * M246_HC_TargetShare)) min M246_HC_MaxUnits;
    private _movedGroups = 0;
    private _movedUnits = 0;
    private _returnedGroups = 0;
    private _returnedUnits = 0;

    if (_managedHCUnits > _targetHCUnits) then {
        {
            if (_returnedGroups >= M246_HC_MaxGroupsPerPass) exitWith {};
            private _group = _x;
            private _unitCount = count (units _group);
            private _before = abs (_managedHCUnits - _targetHCUnits);
            private _after = abs ((_managedHCUnits - _unitCount) - _targetHCUnits);
            if (_after < _before && {_group setGroupOwner 2}) then {
                _group setVariable ["M246_HC_Managed", false, true];
                _group setVariable ["FSO_HC_Managed", false, true];
                _managedHCUnits = _managedHCUnits - _unitCount;
                _returnedGroups = _returnedGroups + 1;
                _returnedUnits = _returnedUnits + _unitCount;
            };
        } forEach _managedHCGroups;
    };

    {
        if (_managedHCUnits >= _targetHCUnits ||
            {_managedHCUnits >= M246_HC_MaxUnits} ||
            {_movedGroups >= M246_HC_MaxGroupsPerPass}) exitWith {};

        private _group = _x;
        private _unitCount = count (units _group);
        private _stable = _group getVariable ["M246_HC_Stable", [-1, time]];

        if ((_stable # 0) isNotEqualTo _unitCount) then {
            _group setVariable ["M246_HC_Stable", [_unitCount, time], false];
        } else {
            private _before = abs (_managedHCUnits - _targetHCUnits);
            private _after = abs ((_managedHCUnits + _unitCount) - _targetHCUnits);
            if ((time - (_stable # 1)) >= M246_HC_StableSeconds &&
                {_after <= _before} &&
                {_managedHCUnits + _unitCount <= M246_HC_MaxUnits} &&
                {_group setGroupOwner _hcOwner}) then {
                _group setVariable ["M246_HC_Managed", true, true];
                _group setVariable ["FSO_HC_Managed", false, true];
                _group setVariable [
                    "M246_HC_Class",
                    if (side _group isEqualTo civilian) then {"AMBIENT_CIV"} else {"COMBAT"},
                    true
                ];
                if (side _group isEqualTo civilian) then {
                    [units _group] remoteExecCall [
                        "M246_Performance_fnc_prepareAmbientCivilianLocality",
                        _hcOwner,
                        false
                    ];
                };
                _managedHCUnits = _managedHCUnits + _unitCount;
                _movedGroups = _movedGroups + 1;
                _movedUnits = _movedUnits + _unitCount;
            };
        };
    } forEach _eligibleServerGroups;

    _hcGroups = allGroups select {groupOwner _x isEqualTo _hcOwner};
    _hcUnits = 0;
    {_hcUnits = _hcUnits + count (units _x)} forEach _hcGroups;

    private _status = ["CONNECTED", _hcOwner, count _hcGroups, _hcUnits];
    if !(_status isEqualTo _lastStatus) then {
        missionNamespace setVariable ["M246_HC_Status", _status, true];
        _lastStatus = _status;
    };

    if (_movedGroups > 0) then {
        diag_log format [
            "M246 Performance HC Manager: moved %1 groups / %2 AI to HC1; target %3 eligible AI; HC now owns %4 groups / %5 AI",
            _movedGroups, _movedUnits, _targetHCUnits, count _hcGroups, _hcUnits
        ];
    };
    if (_returnedGroups > 0) then {
        diag_log format [
            "M246 Performance HC Manager: returned %1 groups / %2 AI to server; target %3 eligible AI",
            _returnedGroups, _returnedUnits, _targetHCUnits
        ];
    };

    if (_hcOwner isNotEqualTo _lastHCOwner || {time - _lastDiagnostic >= M246_HC_DiagnosticSeconds}) then {
        diag_log format [
            "M246 Performance HC Manager: status owner=%1 eligibleServer=%2 groups/%3 AI managedHC=%4 groups/%5 AI totalHC=%6 groups/%7 AI target=%8 AI ambientEligible=%9 groups/%10 AI ambientManaged=%11 groups/%12 AI",
            _hcOwner,
            count _eligibleServerGroups,
            _eligibleServerUnits,
            count _managedHCGroups,
            _managedHCUnits,
            count _hcGroups,
            _hcUnits,
            _targetHCUnits,
            count _eligibleAmbientGroups,
            _eligibleAmbientUnits,
            count _managedAmbientGroups,
            _managedAmbientUnits
        ];
        _lastHCOwner = _hcOwner;
        _lastDiagnostic = time;
    };

    sleep M246_HC_ScanSeconds;
};
