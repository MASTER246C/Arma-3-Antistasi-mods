/*
 * Persistent RP groups for Virtual Garage by master246c.
 *
 * These records are deliberately unrelated to Arma engine groups. No player is
 * joined to a squad and no map, radio, AI-command, or position behavior changes.
 *
 * group = [id, name, leaderUID, [[uid, lastKnownName, role], ...], createdAtUTC]
 * role  = "leader" | "member" | "recruit"
 */

M246_VG_fnc_groupOwnerToken = {
    params ["_groupId"];
    format ["M246G_%1", _groupId]
};

M246_VG_fnc_groupIndexForUID = {
    params ["_uid"];
    M246_VG_groups findIf {
        ((_x select 3) findIf {(_x select 0) isEqualTo _uid}) >= 0
    }
};

M246_VG_fnc_groupIndexById = {
    params ["_groupId"];
    M246_VG_groups findIf {(_x select 0) isEqualTo _groupId}
};

M246_VG_fnc_groupRole = {
    params ["_uid", "_group"];
    private _memberIndex = (_group select 3) findIf {(_x select 0) isEqualTo _uid};
    if (_memberIndex < 0) exitWith {""};
    ((_group select 3) select _memberIndex) select 2
};

M246_VG_fnc_groupAccessForUID = {
    params ["_uid"];
    private _index = [_uid] call M246_VG_fnc_groupIndexForUID;
    if (_index < 0) exitWith {[false, "", "", "You are not in an RP group."]};
    private _group = M246_VG_groups select _index;
    private _role = [_uid, _group] call M246_VG_fnc_groupRole;
    if !(_role in ["leader", "member"]) exitWith {
        [false, _group select 0, _role, "Recruits belong to the RP group but do not have shared-garage access."]
    };
    [true, _group select 0, _role, ""]
};

M246_VG_fnc_validGroupName = {
    params ["_rawName"];
    private _characters = toArray _rawName;
    while {count _characters > 0 && {(_characters select 0) in [9, 10, 13, 32]}} do {
        _characters deleteAt 0;
    };
    while {count _characters > 0 && {(_characters select ((count _characters) - 1)) in [9, 10, 13, 32]}} do {
        _characters deleteAt ((count _characters) - 1);
    };
    private _name = toString _characters;
    if ((count _name) < 3 || {(count _name) > 32}) exitWith {
        [false, "Group names must contain 3 to 32 characters."]
    };
    private _allowed = true;
    {
        if !(
            _x isEqualTo 32
            || {_x isEqualTo 45}
            || {_x isEqualTo 95}
            || {_x >= 48 && {_x <= 57}}
            || {_x >= 65 && {_x <= 90}}
            || {_x >= 97 && {_x <= 122}}
        ) exitWith {_allowed = false};
    } forEach (toArray _name);
    if (!_allowed) exitWith {
        [false, "Use letters, numbers, spaces, hyphens, and underscores only."]
    };
    [true, _name]
};

M246_VG_fnc_registerGroupNames = {
    if (!isServer || {isNil "players_NS"}) exitWith {};
    {
        private _token = [(_x select 0)] call M246_VG_fnc_groupOwnerToken;
        players_NS setVariable ["name" + _token, _x select 1, true];
    } forEach M246_VG_groups;
};

M246_VG_fnc_serverLoadGroups = {
    if (!isServer) exitWith {};
    private _saved = profileNamespace getVariable [M246_VG_groupPersistenceKey, [1, [], []]];
    M246_VG_groups = [];
    M246_VG_groupDb = [];
    if (_saved isEqualType [] && {count _saved >= 3} && {(_saved select 0) isEqualTo 1}) then {
        private _groups = _saved select 1;
        private _garages = _saved select 2;
        if (_groups isEqualType []) then {M246_VG_groups = _groups};
        if (_garages isEqualType []) then {M246_VG_groupDb = _garages};
    };
    [] call M246_VG_fnc_registerGroupNames;
};

M246_VG_fnc_serverSendGroups = {
    if (!isServer) exitWith {};
    params ["_player"];
    if (isNull _player) exitWith {};
    [] call M246_VG_fnc_registerGroupNames;

    private _uid = getPlayerUID _player;
    private _groupIndex = [_uid] call M246_VG_fnc_groupIndexForUID;
    private _myGroupId = "";
    private _myRole = "";
    private _changed = false;
    if (_groupIndex >= 0) then {
        private _group = M246_VG_groups select _groupIndex;
        _myGroupId = _group select 0;
        _myRole = [_uid, _group] call M246_VG_fnc_groupRole;
        private _memberIndex = (_group select 3) findIf {(_x select 0) isEqualTo _uid};
        if (_memberIndex >= 0) then {
            private _member = (_group select 3) select _memberIndex;
            if ((_member select 1) isNotEqualTo (name _player)) then {
                _member set [1, name _player];
                _changed = true;
            };
        };
    };
    if (_changed) then {[] call M246_VG_fnc_serverSave};
    [M246_VG_groups, _myGroupId, _myRole]
        remoteExecCall ["M246_VG_fnc_clientReceiveGroups", owner _player];
};

M246_VG_fnc_serverRequestGroups = {
    if (!isServer) exitWith {};
    private _player = [remoteExecutedOwner] call M246_VG_fnc_getRemotePlayer;
    if (isNull _player) exitWith {};
    [_player] call M246_VG_fnc_serverSendGroups;
};

M246_VG_fnc_serverGroupAction = {
    if (!isServer) exitWith {};
    params [
        ["_action", ""],
        ["_groupId", ""],
        ["_targetUID", ""],
        ["_requestedName", ""]
    ];

    private _player = [remoteExecutedOwner] call M246_VG_fnc_getRemotePlayer;
    if (isNull _player) exitWith {};
    private _uid = getPlayerUID _player;
    private _message = "No group change was made.";
    private _changed = false;

    switch (_action) do {
        case "create": {
            if (([_uid] call M246_VG_fnc_groupIndexForUID) >= 0) then {
                _message = "Leave your current RP group before creating another one.";
            } else {
                private _validation = [_requestedName] call M246_VG_fnc_validGroupName;
                if !(_validation select 0) then {
                    _message = _validation select 1;
                } else {
                    private _name = _validation select 1;
                    private _duplicate = M246_VG_groups findIf {(toLower (_x select 1)) isEqualTo (toLower _name)};
                    if (_duplicate >= 0) then {
                        _message = "That RP group name is already in use.";
                    } else {
                        private _newId = format ["G%1_%2", floor (serverTime * 1000), floor random 1000000000];
                        M246_VG_groups pushBack [_newId, _name, _uid, [[_uid, name _player, "leader"]], systemTimeUTC];
                        M246_VG_groupDb pushBack [_newId, []];
                        _message = format ["Created RP group %1. You are its leader.", _name];
                        _changed = true;
                    };
                };
            };
        };

        case "join": {
            if (([_uid] call M246_VG_fnc_groupIndexForUID) >= 0) then {
                _message = "You are already in an RP group.";
            } else {
                private _index = [_groupId] call M246_VG_fnc_groupIndexById;
                if (_index < 0) then {
                    _message = "That RP group no longer exists.";
                } else {
                    private _group = M246_VG_groups select _index;
                    (_group select 3) pushBack [_uid, name _player, "recruit"];
                    _message = format ["Joined %1 as a recruit. A leader can promote you to member.", _group select 1];
                    _changed = true;
                };
            };
        };

        case "leave": {
            private _index = [_uid] call M246_VG_fnc_groupIndexForUID;
            if (_index < 0) then {
                _message = "You are not in an RP group.";
            } else {
                private _group = M246_VG_groups select _index;
                private _role = [_uid, _group] call M246_VG_fnc_groupRole;
                if (_role isEqualTo "leader") then {
                    _message = "A leader must disband the group instead of leaving it.";
                } else {
                    private _memberIndex = (_group select 3) findIf {(_x select 0) isEqualTo _uid};
                    if (_memberIndex >= 0) then {(_group select 3) deleteAt _memberIndex};
                    _message = format ["You left %1.", _group select 1];
                    _changed = true;
                };
            };
        };

        case "promote": {
            private _index = [_uid] call M246_VG_fnc_groupIndexForUID;
            if (_index < 0 || {((M246_VG_groups select _index) select 0) isNotEqualTo _groupId}) then {
                _message = "You cannot manage that RP group.";
            } else {
                private _group = M246_VG_groups select _index;
                if (([_uid, _group] call M246_VG_fnc_groupRole) isNotEqualTo "leader") then {
                    _message = "Only the group leader can promote recruits.";
                } else {
                    private _memberIndex = (_group select 3) findIf {(_x select 0) isEqualTo _targetUID};
                    if (_memberIndex < 0) then {
                        _message = "Select a current recruit.";
                    } else {
                        private _member = (_group select 3) select _memberIndex;
                        if ((_member select 2) isNotEqualTo "recruit") then {
                            _message = "Only recruits can be promoted.";
                        } else {
                            _member set [2, "member"];
                            _message = format ["%1 is now a member with shared-garage access.", _member select 1];
                            _changed = true;
                        };
                    };
                };
            };
        };

        case "demote": {
            private _index = [_uid] call M246_VG_fnc_groupIndexForUID;
            if (_index < 0 || {((M246_VG_groups select _index) select 0) isNotEqualTo _groupId}) then {
                _message = "You cannot manage that RP group.";
            } else {
                private _group = M246_VG_groups select _index;
                if (([_uid, _group] call M246_VG_fnc_groupRole) isNotEqualTo "leader") then {
                    _message = "Only the group leader can demote members.";
                } else {
                    private _memberIndex = (_group select 3) findIf {(_x select 0) isEqualTo _targetUID};
                    if (_memberIndex < 0) then {
                        _message = "Select a current member.";
                    } else {
                        private _member = (_group select 3) select _memberIndex;
                        if ((_member select 2) isNotEqualTo "member") then {
                            _message = "Only members can be demoted.";
                        } else {
                            _member set [2, "recruit"];
                            _message = format ["%1 is now a recruit without shared-garage access.", _member select 1];
                            _changed = true;
                        };
                    };
                };
            };
        };

        case "remove": {
            private _index = [_uid] call M246_VG_fnc_groupIndexForUID;
            if (_index < 0 || {((M246_VG_groups select _index) select 0) isNotEqualTo _groupId}) then {
                _message = "You cannot manage that RP group.";
            } else {
                private _group = M246_VG_groups select _index;
                if (([_uid, _group] call M246_VG_fnc_groupRole) isNotEqualTo "leader") then {
                    _message = "Only the group leader can remove people.";
                } else {
                    private _memberIndex = (_group select 3) findIf {(_x select 0) isEqualTo _targetUID};
                    if (_memberIndex < 0 || {_targetUID isEqualTo _uid}) then {
                        _message = "Select a recruit or member other than yourself.";
                    } else {
                        private _removed = (_group select 3) deleteAt _memberIndex;
                        _message = format ["Removed %1 from the RP group.", _removed select 1];
                        _changed = true;
                    };
                };
            };
        };

        case "disband": {
            private _index = [_uid] call M246_VG_fnc_groupIndexForUID;
            if (_index < 0 || {((M246_VG_groups select _index) select 0) isNotEqualTo _groupId}) then {
                _message = "You cannot disband that RP group.";
            } else {
                private _group = M246_VG_groups select _index;
                if (([_uid, _group] call M246_VG_fnc_groupRole) isNotEqualTo "leader") then {
                    _message = "Only the group leader can disband it.";
                } else {
                    private _garageIndex = M246_VG_groupDb findIf {(_x select 0) isEqualTo _groupId};
                    if (_garageIndex >= 0) then {
                        private _entries = (M246_VG_groupDb select _garageIndex) select 1;
                        private _personal = [_uid] call M246_VG_fnc_dbGetEntries;
                        _personal append _entries;
                        [_uid, _personal] call M246_VG_fnc_dbSetEntries;
                        M246_VG_groupDb deleteAt _garageIndex;
                    };
                    {
                        private _vehicleOwner = [_x] call M246_VG_fnc_getVehicleStorageOwner;
                        if ((_vehicleOwner select 0) isEqualTo "group"
                            && {(_vehicleOwner select 1) isEqualTo _groupId}) then {
                            _x setVariable ["M246_VG_storageScope", "personal", true];
                            _x setVariable ["M246_VG_storageKey", _uid, true];
                            if (!isNil "OT_fnc_setOwner") then {[_x, _uid] call OT_fnc_setOwner};
                        };
                    } forEach vehicles;
                    M246_VG_groups deleteAt _index;
                    _message = format ["Disbanded %1. Its stored and active vehicles now belong to your personal garage.", _group select 1];
                    _changed = true;
                };
            };
        };
    };

    if (_changed) then {
        [] call M246_VG_fnc_registerGroupNames;
        [] call M246_VG_fnc_serverSave;
    };
    [_message] remoteExecCall ["M246_VG_fnc_clientNotify", owner _player];
    [_player] call M246_VG_fnc_serverSendGroups;
};

M246_VG_fnc_openGroupMenu = {
    if (!hasInterface) exitWith {};
    [] remoteExecCall ["M246_VG_fnc_serverRequestGroups", 2];
};

M246_VG_fnc_clientReceiveGroups = {
    _this spawn {
        params ["_groups", "_myGroupId", "_myRole"];
        M246_VG_groupSnapshot = _groups;
        M246_VG_myGroupId = _myGroupId;
        M246_VG_myGroupRole = _myRole;
        if (isNull (uiNamespace getVariable ["M246_VG_groupDisplay", displayNull])) then {
            createDialog "M246_VG_GroupDialog";
        } else {
            [] call M246_VG_fnc_refreshGroupDialog;
        };
    };
};

M246_VG_fnc_refreshGroupDialog = {
    disableSerialization;
    private _display = uiNamespace getVariable ["M246_VG_groupDisplay", displayNull];
    if (isNull _display) exitWith {};
    private _groupList = _display displayCtrl 88110;
    private _selectedId = missionNamespace getVariable ["M246_VG_selectedGroupId", M246_VG_myGroupId];
    lbClear _groupList;
    private _selectedRow = -1;
    {
        private _row = _groupList lbAdd format ["%1  (%2)", _x select 1, count (_x select 3)];
        _groupList lbSetData [_row, _x select 0];
        if ((_x select 0) isEqualTo _selectedId) then {_selectedRow = _row};
    } forEach M246_VG_groupSnapshot;
    if (_selectedRow < 0 && {(lbSize _groupList) > 0}) then {_selectedRow = 0};
    if (_selectedRow >= 0) then {
        _groupList lbSetCurSel _selectedRow;
    } else {
        [_groupList, -1] call M246_VG_fnc_groupSelectionChanged;
    };

    private _status = _display displayCtrl 88102;
    if (M246_VG_myGroupId isEqualTo "") then {
        _status ctrlSetText "Not in an RP group";
    } else {
        private _myIndex = M246_VG_groupSnapshot findIf {(_x select 0) isEqualTo M246_VG_myGroupId};
        private _myName = "Unknown group";
        if (_myIndex >= 0) then {_myName = (M246_VG_groupSnapshot select _myIndex) select 1};
        _status ctrlSetText format ["%1  •  %2", _myName, toUpper M246_VG_myGroupRole];
    };
    (_display displayCtrl 88113) ctrlEnable (M246_VG_myGroupId isEqualTo "");
    (_display displayCtrl 88115) ctrlEnable (M246_VG_myGroupId isNotEqualTo "" && {M246_VG_myGroupRole isNotEqualTo "leader"});
    (_display displayCtrl 88119) ctrlEnable (M246_VG_myGroupRole isEqualTo "leader");
};

M246_VG_fnc_groupSelectionChanged = {
    disableSerialization;
    params ["_control", "_selectedIndex"];
    private _display = ctrlParent _control;
    private _members = _display displayCtrl 88111;
    lbClear _members;
    missionNamespace setVariable ["M246_VG_selectedGroupId", ""];
    if (_selectedIndex < 0) exitWith {
        (_display displayCtrl 88114) ctrlEnable false;
        (_display displayCtrl 88119) ctrlEnable false;
        {(_display displayCtrl _x) ctrlEnable false} forEach [88116, 88117, 88118];
    };
    private _groupId = _control lbData _selectedIndex;
    missionNamespace setVariable ["M246_VG_selectedGroupId", _groupId];
    private _groupIndex = M246_VG_groupSnapshot findIf {(_x select 0) isEqualTo _groupId};
    if (_groupIndex < 0) exitWith {};
    private _group = M246_VG_groupSnapshot select _groupIndex;
    {
        private _row = _members lbAdd format ["%1  —  %2", _x select 1, toUpper (_x select 2)];
        _members lbSetData [_row, _x select 0];
    } forEach (_group select 3);
    (_display displayCtrl 88114) ctrlEnable (M246_VG_myGroupId isEqualTo "" && {_groupId isNotEqualTo ""});
    (_display displayCtrl 88119) ctrlEnable (M246_VG_myGroupRole isEqualTo "leader" && {_groupId isEqualTo M246_VG_myGroupId});
    {(_display displayCtrl _x) ctrlEnable false} forEach [88116, 88117, 88118];
};

M246_VG_fnc_groupMemberSelectionChanged = {
    disableSerialization;
    params ["_control", "_selectedIndex"];
    private _display = ctrlParent _control;
    private _canManage = false;
    private _canPromote = false;
    private _canDemote = false;
    if (_selectedIndex >= 0 && {M246_VG_myGroupRole isEqualTo "leader"}) then {
        private _groupId = missionNamespace getVariable ["M246_VG_selectedGroupId", ""];
        if (_groupId isEqualTo M246_VG_myGroupId) then {
            private _targetUID = _control lbData _selectedIndex;
            private _groupIndex = M246_VG_groupSnapshot findIf {(_x select 0) isEqualTo _groupId};
            if (_groupIndex >= 0) then {
                private _memberIndex = ((M246_VG_groupSnapshot select _groupIndex) select 3) findIf {(_x select 0) isEqualTo _targetUID};
                if (_memberIndex >= 0) then {
                    private _role = (((M246_VG_groupSnapshot select _groupIndex) select 3) select _memberIndex) select 2;
                    _canManage = _role isNotEqualTo "leader";
                    _canPromote = _role isEqualTo "recruit";
                    _canDemote = _role isEqualTo "member";
                };
            };
        };
    };
    (_display displayCtrl 88116) ctrlEnable _canPromote;
    (_display displayCtrl 88117) ctrlEnable _canDemote;
    (_display displayCtrl 88118) ctrlEnable _canManage;
};

M246_VG_fnc_groupDialogAction = {
    params ["_action"];
    disableSerialization;
    private _display = uiNamespace getVariable ["M246_VG_groupDisplay", displayNull];
    if (isNull _display) exitWith {};
    private _groupId = missionNamespace getVariable ["M246_VG_selectedGroupId", ""];
    private _targetUID = "";
    private _memberList = _display displayCtrl 88111;
    private _memberRow = lbCurSel _memberList;
    if (_memberRow >= 0) then {_targetUID = _memberList lbData _memberRow};
    private _requestedName = ctrlText (_display displayCtrl 88112);

    private _proceed = true;
    if (_action in ["disband", "remove"]) then {
        private _question = ["Disband this RP group and move its vehicles to your personal garage?", "Remove this person from the RP group?"] select (_action isEqualTo "remove");
        private _confirmed = [_question, "RP Groups", true, true] call BIS_fnc_guiMessage;
        if (!_confirmed) then {_proceed = false};
    };
    if (!_proceed) exitWith {};
    [_action, _groupId, _targetUID, _requestedName]
        remoteExecCall ["M246_VG_fnc_serverGroupAction", 2];
};
