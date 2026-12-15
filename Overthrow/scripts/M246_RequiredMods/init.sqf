/* ComHub required human-player mod check - master246c. */

if (!hasInterface) exitWith {};

[] spawn {
    waitUntil {!isNull player && {time > 1}};

    private _mods = getLoadedModsInfo;
    private _matchesMod = {
        params ["_requiredWords", ["_excludedWords", []]];
        (_mods findIf {
            private _text = toLower str _x;
            private _allRequired = (_requiredWords findIf {(_text find _x) < 0}) < 0;
            private _hasExcluded = (_excludedWords findIf {(_text find _x) >= 0}) >= 0;
            _allRequired && {!_hasExcluded}
        }) >= 0
    };

    private _missing = [];
    private _hasBloodLust = isClass (configFile >> "CfgPatches" >> "BloodSplatter")
        || {[["bloodlust"]] call _matchesMod};
    private _hasRemoveStamina = isClass (configFile >> "CfgPatches" >> "RemoveStamina")
        || {[["remove", "stamina"], ["ace"]] call _matchesMod};
    private _hasRemoveStaminaACE = isClass (configFile >> "CfgPatches" >> "RemoveStamina_ACE")
        || {[["remove", "stamina", "ace"]] call _matchesMod};
    private _hasLAMBSTurrets = isClass (configFile >> "CfgPatches" >> "lambs_turrets")
        || {[["lambs", "turret"]] call _matchesMod};

    if (!_hasBloodLust) then {_missing pushBack "BloodLust"};
    if (!_hasRemoveStamina) then {_missing pushBack "Remove Stamina"};
    if (!_hasRemoveStaminaACE) then {_missing pushBack "Remove Stamina - ACE 3"};
    if (!_hasLAMBSTurrets) then {_missing pushBack "LAMBS Turrets"};

    if (_missing isNotEqualTo []) then {
        private _message = format [
            "Missing required mods: %1. Enable them and reconnect.",
            _missing joinString ", "
        ];
        systemChat _message;
        titleText [_message, "BLACK FADED", 0.5];
        [_message, "Required mods missing", false, false] call BIS_fnc_guiMessage;
        sleep 2;
        endMission "LOSER";
    };
};
