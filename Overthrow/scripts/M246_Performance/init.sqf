/* Performance - master246c - bootstrap */

// Object event handlers are local to the machine where they were added.
// Rebind only Overthrow's ambient-civilian FiredNear behavior after the server
// transfers those groups to HC1. The original server handler becomes active
// again automatically if locality returns to the server.
M246_Performance_fnc_prepareAmbientCivilianLocality = {
    params ["_units"];
    [_units] spawn {
        params ["_units"];
        private _deadline = time + 10;
        waitUntil {
            sleep 0.1;
            ({local _x} count _units) isEqualTo count _units || {time >= _deadline}
        };

        {
            if (local _x &&
                {_x getVariable ["civ", false]} &&
                {!(_x getVariable ["M246_HC_FiredNearBound", false])}) then {
                _x addEventHandler [
                    "FiredNear",
                    {
                        params ["_unit"];
                        private _group = group _unit;
                        if !(_group getVariable ["fleeing", false]) then {
                            _group setVariable ["fleeing", true, false];
                            _group setVariable ["fleeingstart", time, false];
                            _group setBehaviour "COMBAT";
                        };
                    }
                ];
                _x setVariable ["M246_HC_FiredNearBound", true, false];
            };
        } forEach _units;
    };
};

if (isServer) then {
    missionNamespace setVariable ["M246_Performance_rows", [[], []], true];

    M246_Performance_fnc_receiveSample = {
        params ["_row"];
        if (!isServer || {!(_row isEqualType [])} || {count _row < 14}) exitWith {};

        private _rows = + (missionNamespace getVariable ["M246_Performance_rows", [[], []]]);
        private _slot = if ((_row # 0) isEqualTo "SERVER") then {0} else {1};
        _rows set [_slot, _row];
        missionNamespace setVariable ["M246_Performance_rows", _rows, true];
    };
    publicVariable "M246_Performance_fnc_receiveSample";

    // Overthrow CE includes HC slots but does not delegate AI itself.
    // This manager conservatively offloads stable foot garrisons and ordinary
    // ambient walking civilians.
    [] execVM "scripts\M246_Performance\hc_manager.sqf";
};

if (isServer || {!hasInterface}) then {
    [] execVM "scripts\M246_Performance\monitor.sqf";
};

if (hasInterface) then {
    [] execVM "scripts\M246_Performance\display.sqf";
};
