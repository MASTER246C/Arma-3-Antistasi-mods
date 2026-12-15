/* Arma 3 Server Performance Monitor - bootstrap */

if (missionNamespace getVariable ["SPM_bootstrapped", false]) exitWith {};
missionNamespace setVariable ["SPM_bootstrapped", true];

call compile preprocessFileLineNumbers "scripts\PerformanceMonitor\config.sqf";

if (isServer) then {
    missionNamespace setVariable ["SPM_rows", [[], []], true];

    SPM_fnc_receiveSample = {
        params ["_row"];
        if (!isServer || {!(_row isEqualType [])} || {count _row < 15}) exitWith {};

        private _slot = _row # 0;
        if !(_slot in [0, 1]) exitWith {};

        private _rows = + (missionNamespace getVariable ["SPM_rows", [[], []]]);
        _rows set [_slot, _row];
        missionNamespace setVariable ["SPM_rows", _rows, true];
    };
};

if (isServer || {!hasInterface}) then {
    [] execVM "scripts\PerformanceMonitor\monitor.sqf";
};

if (hasInterface) then {
    [] execVM "scripts\PerformanceMonitor\display.sqf";
};
