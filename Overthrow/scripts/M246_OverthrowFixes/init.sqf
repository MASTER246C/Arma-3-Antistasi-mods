/* Mission-local Overthrow CE correctness guards - master246c. */

if (isServer) then {
    // Overthrow CE compiles these addon functions as final. Assignment attempts
    // are rejected by the engine, so do not generate misleading startup warnings.
    diag_log "M246 Overthrow fixes: final addon functions left unchanged";
};

// Overthrow broadcasts notifications to target 0. A headless client has no UI
// and does not initialize the notification history used by those functions.
if (!hasInterface && {!isServer}) then {
    [] spawn {
        waitUntil {sleep 0.1; !isNil "OT_fnc_notifyMinor"};
        OT_notifyHistory = [];
        OT_notifies = [];
        {
            missionNamespace setVariable [_x, {}];
        } forEach [
            "OT_fnc_notifyMinor",
            "OT_fnc_notifyBig",
            "OT_fnc_notifyGood",
            "OT_fnc_notifyBad",
            "OT_fnc_notifySilent",
            "OT_fnc_notifyVehicle",
            "OT_fnc_notifyStart",
            "OT_fnc_topMessage",
            "OT_fnc_startSleeping"
        ];
        diag_log "M246 Overthrow fixes: HC notification guard attempted; check RPT for rejected overrides";
    };
};
