/*
    Restart-time simulation limits for the persistent FSO Tanoa campaign.

    Human clients keep BloodLust visuals. Dedicated server and headless-client
    instances skip the visual effect work because they have no display and were
    producing large bloodsplatter/object-not-found log and network bursts.
*/

if (!hasInterface) then {
    [] spawn {
        waitUntil {
            sleep 0.1;
            !isNil "BloodLust_IsBloodLustEnabled"
        };

        BloodLust_IsBloodLustEnabled = false;
        diag_log "M246 load limits: BloodLust visual processing disabled on non-interface machine";
    };
};

if (isServer) then {
    [] spawn {
        waitUntil {
            sleep 0.1;
            !isNil "OT_spawnCivPercentage" &&
            {!isNil "OT_spawnVehiclePercentage"} &&
            {!isNil "OT_spawnDistance"}
        };

        // Preserve campaign population/economy while reducing currently
        // simulated civilians, ambient vehicles and adjacent active areas.
        OT_spawnCivPercentage = 0.02;
        OT_spawnVehiclePercentage = 0.02;
        OT_spawnDistance = 1000;

        publicVariable "OT_spawnCivPercentage";
        publicVariable "OT_spawnVehiclePercentage";
        publicVariable "OT_spawnDistance";

        diag_log format [
            "M246 load limits: civ=%1 vehicle=%2 spawnDistance=%3",
            OT_spawnCivPercentage,
            OT_spawnVehiclePercentage,
            OT_spawnDistance
        ];
    };
};
