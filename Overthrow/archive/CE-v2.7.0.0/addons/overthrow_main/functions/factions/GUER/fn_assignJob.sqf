/* Overthrow Community Edition v2.7.0.0.
   Modified by MASTER246C on 2026-08-30. Archived 2026-12-14.
   GNU GPL v2. See LICENSE.md in CE-v2.7.0.0. */
params ["_id", "_jobdef", "_params"];

_jobdef params ["_name", "_target", "_condition", "_code", "_repeat", "_chance", "_expires"];

private _active = spawner getVariable ["OT_activeJobs", []];
private _job = [_id, _params] call _code;
if (isNil "_job" || {!(_job isEqualType [])} || {count _job < 7}) exitWith {
    diag_log format [
        "M246 Overthrow fixes: skipped invalid job result id=%1 name=%2 params=%3",
        _id,
        _name,
        _params
    ];
};
private _j = [_id, _job, _repeat, _expires];
_active pushBack _j;

spawner setVariable ["OT_activeJobs", _active, true];

private _activeJobIds = spawner getVariable ["OT_activeJobIds", []];
_activeJobIds pushBack _id;
spawner setVariable ["OT_activeJobIds", _activeJobIds, false];

_j spawn OT_fnc_startJob;
