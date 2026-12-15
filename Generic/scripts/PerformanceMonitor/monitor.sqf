/* Samples local performance and locally-owned AI. */

private _role = if (isServer) then {0} else {1};
private _label = if (isServer) then {SPM_serverLabel} else {SPM_hcLabel};
private _started = diag_tickTime;
private _samples = [];
private _total = 0;
private _sampleCount = 0;

private _averageLast = {
    params ["_values", "_number"];
    private _count = count _values;
    if (_count isEqualTo 0) exitWith {0};
    private _from = (_count - _number) max 0;
    private _sum = 0;
    for "_i" from _from to (_count - 1) do {_sum = _sum + (_values # _i)};
    _sum / (_count - _from)
};

private _health = {
    params ["_fps"];
    if (_fps >= 45) exitWith {"EXCELLENT"};
    if (_fps >= 35) exitWith {"GOOD"};
    if (_fps >= 25) exitWith {"MODERATE"};
    if (_fps >= 15) exitWith {"HEAVY LOAD"};
    "CRITICAL"
};

while {true} do {
    private _fps = diag_fps;
    _samples pushBack _fps;
    if (count _samples > 180) then {_samples deleteAt 0};
    _total = _total + _fps;
    _sampleCount = _sampleCount + 1;

    private _localAI = allUnits select {local _x && {!isPlayer _x}};
    private _sides = _localAI apply {side group _x};
    private _west = {_x isEqualTo west} count _sides;
    private _east = {_x isEqualTo east} count _sides;
    private _independent = {_x isEqualTo independent} count _sides;
    private _civilian = {_x isEqualTo civilian} count _sides;
    private _avg5 = [_samples, 60] call _averageLast;
    private _avg15 = [_samples, 180] call _averageLast;
    private _session = _total / _sampleCount;
    private _low15 = selectMin _samples;

    private _row = [
        _role, _label, _fps, diag_tickTime - _started,
        _west, _east, _independent, _civilian,
        _avg5, _avg15, _session, _low15,
        [_avg15] call _health, serverTime, clientOwner
    ];

    if (isServer) then {
        [_row] call SPM_fnc_receiveSample;
    } else {
        [_row] remoteExecCall ["SPM_fnc_receiveSample", 2];
    };

    sleep SPM_sampleInterval;
};
