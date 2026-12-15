/* Start the legacy MARTA map-symbol FSM only on human clients. */

if (!hasInterface) exitWith {};

waitUntil {!isNull player};

if (missionNamespace getVariable ["M246_MartaClientStarted", false]) exitWith {};
missionNamespace setVariable ["M246_MartaClientStarted", true];

private _fsm = [] execFSM "A3\modules_f\Marta\data\fsms\marta_local.fsm";
missionNamespace setVariable ["M246_MartaClientFSM", _fsm];
diag_log "M246 MARTA guard: client map-symbol FSM started";
