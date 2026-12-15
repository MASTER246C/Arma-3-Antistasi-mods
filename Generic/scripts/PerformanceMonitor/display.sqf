/* Creates a map-only performance panel for normal players. */

waitUntil {!isNull findDisplay 46};
disableSerialization;

private _control = controlNull;
private _formatUptime = {
    params ["_seconds"];
    private _s = floor _seconds;
    private _h = floor (_s / 3600);
    private _m = floor ((_s mod 3600) / 60);
    private _r = _s mod 60;
    private _pad = {params ["_n"]; if (_n < 10) then {format ["0%1", _n]} else {str _n}};
    format ["%1:%2:%3", [_h] call _pad, [_m] call _pad, [_r] call _pad]
};

while {true} do {
    waitUntil {sleep 0.2; visibleMap};
    disableSerialization;
    private _mapDisplay = findDisplay 12;
    if (isNull _mapDisplay) then {_mapDisplay = findDisplay 46};

    if (isNull _control) then {
        _control = _mapDisplay ctrlCreate ["RscStructuredText", -1];
        _control ctrlSetPosition [
            safeZoneX + safeZoneW - SPM_panelWidth - SPM_panelRightMargin,
            safeZoneY + SPM_panelTopMargin,
            SPM_panelWidth,
            0.62
        ];
        _control ctrlSetBackgroundColor SPM_panelBackground;
        _control ctrlCommit 0;
    };

    while {visibleMap} do {
        private _rows = missionNamespace getVariable ["SPM_rows", [[], []]];
        private _html = format ["<t size='1.15' color='#E6C56C'>%1</t><br/>", SPM_panelTitle];
        private _shown = 0;

        {
            if (count _x >= 15) then {
                _x params ["_role", "_name", "_fps", "_up", "_west", "_east", "_ind", "_civ", "_avg5", "_avg15", "_session", "_low", "_health"];
                private _color = switch (_health) do {
                    case "EXCELLENT": {"#63D471"}; case "GOOD": {"#B7D968"};
                    case "MODERATE": {"#FFD166"}; case "HEAVY LOAD": {"#F8964D"};
                    default {"#EF476F"};
                };
                _html = _html + format [
                    "<br/><t color='#FFFFFF'>%1</t>  <t color='%12'>%2 FPS — %11</t><br/>Up %3 | AI W:%4 E:%5 I:%6 C:%7<br/>5m %8 | 15m %9 | Session %10 | 15m Low %13<br/>",
                    _name, _fps toFixed 1, [_up] call _formatUptime, _west, _east, _ind, _civ,
                    _avg5 toFixed 1, _avg15 toFixed 1, _session toFixed 1, _health, _color, _low toFixed 1
                ];
                _shown = _shown + 1;
            };
        } forEach _rows;

        if (_shown isEqualTo 0) then {
            _html = _html + "<br/><t color='#CCCCCC'>Waiting for server sample…</t><br/>";
        };

        _html = _html + "<br/><t color='#E6C56C'>FPS PERFORMANCE SCALE</t><br/><t color='#63D471'>45–50 EXCELLENT</t><br/><t color='#B7D968'>35–45 GOOD</t><br/><t color='#FFD166'>25–35 MODERATE</t><br/><t color='#F8964D'>15–25 HEAVY LOAD</t><br/><t color='#EF476F'>&lt;15 CRITICAL</t>";
        _control ctrlSetStructuredText parseText _html;
        _control ctrlSetPositionH ((ctrlTextHeight _control) + 0.03);
        _control ctrlCommit 0;
        sleep 1;
    };

    ctrlDelete _control;
    _control = controlNull;
};
