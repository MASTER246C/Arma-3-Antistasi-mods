/* Virtual Garage by master246c bootstrap. Run once from the mission's init.sqf. */

if (missionNamespace getVariable ["M246_VG_initialized", false]) exitWith {};
missionNamespace setVariable ["M246_VG_initialized", true];

call compile preprocessFileLineNumbers "VirtualGarage\config.sqf";
call compile preprocessFileLineNumbers "VirtualGarage\functions.sqf";
call compile preprocessFileLineNumbers "VirtualGarage\groups.sqf";
call compile preprocessFileLineNumbers "VirtualGarage\ownership.sqf";

if (isServer) then {
    [] call M246_VG_fnc_serverInit;
};

if (hasInterface) then {
    [] spawn M246_VG_fnc_clientInit;
};
