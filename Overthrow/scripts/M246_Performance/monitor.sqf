/* Samples local performance and local AI every five seconds. */

private _label = if (isServer) then {"SERVER"} else {"HC1"};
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

    private _west = 0;
    private _east = 0;
    private _independent = 0;
    private _civilian = 0;
    {
        if (local _x && {!isPlayer _x}) then {
            switch (side group _x) do {
                case west: {_west = _west + 1};
                case east: {_east = _east + 1};
                case independent: {_independent = _independent + 1};
                case civilian: {_civilian = _civilian + 1};
            };
        };
    } forEach allUnits;

    private _avg5 = [_samples, 60] call _averageLast;
    private _avg15 = [_samples, 180] call _averageLast;
    private _session = _total / _sampleCount;
    private _low15 = selectMin _samples;

    private _row = [
        _label, _fps, diag_tickTime - _started,
        _west, _east, _independent, _civilian,
        _avg5, _avg15, _session, _low15,
        [_avg15] call _health, serverTime, clientOwner
    ];

    if (isServer) then {
        [_row] call M246_Performance_fnc_receiveSample;
    } else {
        [_row] remoteExecCall ["M246_Performance_fnc_receiveSample", 2];
    };

    sleep 5;
};
