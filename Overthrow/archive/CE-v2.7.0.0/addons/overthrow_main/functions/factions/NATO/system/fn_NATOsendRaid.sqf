/* Overthrow Community Edition v2.7.0.0. Original author: ThomasAngel.
   Modified by MASTER246C on 2026-08-30. Archived 2026-12-14.
   GNU GPL v2. See LICENSE.md in CE-v2.7.0.0. */
/* Scheduled-context correction for OT_fnc_NATOsendRaid. */

params ["_spend", "_chance"];

private _resources = server getVariable ["NATOresources", 2000];

{
    _x params ["_ty", "_pos", "", "", ["_done", false]];
    if (!_done) then {
        private _raidChance = 85;
        if (_diff > 1) then {_raidChance = 80};
        if (_diff < 1) then {_raidChance = 90};
        if (_popControl > 1000) then {_raidChance = _raidChance - 5};
        if (_popControl > 2000) then {_raidChance = _raidChance - 10};

        if (_ty isEqualTo "FOB" && {(random 100) > _raidChance}) then {
            // Recon insertion sleeps while creating and positioning the group.
            // Spawn it into scheduled space instead of calling it directly.
            [_pos, "[this] spawn OT_fnc_NATOsiegeFOB"] spawn OT_fnc_NATOMissionReconInsert;
            _spend = _spend - 250;
            _resources = _resources - 250;
            break;
        };
    };
} forEach _knownTargets;

server setVariable ["NATOresources", _resources];
_spend
