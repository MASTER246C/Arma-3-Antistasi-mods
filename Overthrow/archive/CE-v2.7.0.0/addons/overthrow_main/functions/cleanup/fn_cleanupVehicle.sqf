/* Overthrow Community Edition v2.7.0.0. Original author: ThomasAngel.
   Modified by MASTER246C on 2026-08-30. Archived 2026-12-14.
   GNU GPL v2. See LICENSE.md in CE-v2.7.0.0. */
/* Null-safe replacement for OT_fnc_cleanupVehicle. */

params [["_vehicle", objNull, [objNull]]];

if (isNull _vehicle) exitWith {
    diag_log "M246 Overthrow fixes: ignored cleanup request for a null vehicle";
    false
};

if (local _vehicle) exitWith {
    deleteVehicleCrew _vehicle;
    deleteVehicle _vehicle;
    true
};

[_vehicle] remoteExecCall ["OT_fnc_cleanupVehicle", _vehicle, false];
false
