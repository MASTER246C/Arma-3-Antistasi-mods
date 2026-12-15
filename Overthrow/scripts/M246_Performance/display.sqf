/* Movable, cached, three-mode map performance panel - master246c. */

waitUntil {!isNull findDisplay 46};
disableSerialization;

private _formatUptime = {
    params ["_seconds"];
    private _s = floor _seconds;
    private _h = floor (_s / 3600);
    private _m = floor ((_s mod 3600) / 60);
    private _r = _s mod 60;
    private _pad = {params ["_n"]; if (_n < 10) then {format ["0%1", _n]} else {str _n}};
    format ["%1:%2:%3", [_h] call _pad, [_m] call _pad, [_r] call _pad]
};

private _savedMode = profileNamespace getVariable ["M246_Performance_mode", 0];
if !(_savedMode in [0, 1, 2]) then {_savedMode = 0};
uiNamespace setVariable ["M246_Performance_mode", _savedMode];
uiNamespace setVariable ["M246_Performance_dragging", false];

while {true} do {
    waitUntil {sleep 0.2; visibleMap};
    disableSerialization;
    waitUntil {sleep 0.01; !visibleMap || {!isNull (findDisplay 12)}};
    if (!visibleMap) then {continue};

    private _mapDisplay = findDisplay 12;
    if (isNull _mapDisplay) then {continue};

    private _panelWidth = (0.49 min (safeZoneW - 0.04)) max 0.36;
    private _headerHeight = 0.046;
    private _padding = 0.008;
    private _buttonWidth = 0.073;
    private _buttonGap = 0.004;
    private _defaultPosition = [safeZoneX + safeZoneW - _panelWidth - 0.025, safeZoneY + 0.03];
    private _position = profileNamespace getVariable ["M246_Performance_position", _defaultPosition];
    if !(_position isEqualType [] && {count _position >= 2}) then {_position = _defaultPosition};
    uiNamespace setVariable ["M246_Performance_position", +_position];

    private _background = _mapDisplay ctrlCreate ["RscText", -1];
    private _header = _mapDisplay ctrlCreate ["RscText", -1];
    private _title = _mapDisplay ctrlCreate ["RscStructuredText", -1];
    private _content = _mapDisplay ctrlCreate ["RscStructuredText", -1];
    private _fullButton = _mapDisplay ctrlCreate ["RscButton", -1];
    private _statsButton = _mapDisplay ctrlCreate ["RscButton", -1];
    private _minButton = _mapDisplay ctrlCreate ["RscButton", -1];
    private _controls = [_background, _header, _title, _content, _fullButton, _statsButton, _minButton];

    _background ctrlSetBackgroundColor [0.015, 0.02, 0.025, 0.90];
    _header ctrlSetBackgroundColor [0.08, 0.22, 0.36, 0.98];
    _title ctrlSetBackgroundColor [0, 0, 0, 0];
    _title ctrlEnable true;
    _title ctrlSetTooltip "Drag to move the performance panel";
    _title ctrlSetStructuredText parseText "<t size='1.02' color='#F1D47A'>PERFORMANCE</t>";
    _content ctrlSetBackgroundColor [0, 0, 0, 0];

    _fullButton ctrlSetText "FULL";
    _statsButton ctrlSetText "STATS";
    _minButton ctrlSetText "MIN";
    {
        _x ctrlSetTextColor [0.92, 0.94, 0.96, 1];
        _x ctrlSetFontHeight 0.022;
    } forEach [_fullButton, _statsButton, _minButton];
    _fullButton ctrlSetTooltip "Full statistics and performance scale";
    _statsButton ctrlSetTooltip "Statistics only";
    _minButton ctrlSetTooltip "Minimize the panel";

    _fullButton buttonSetAction "uiNamespace setVariable ['M246_Performance_mode', 0]; profileNamespace setVariable ['M246_Performance_mode', 0]; saveProfileNamespace;";
    _statsButton buttonSetAction "uiNamespace setVariable ['M246_Performance_mode', 1]; profileNamespace setVariable ['M246_Performance_mode', 1]; saveProfileNamespace;";
    _minButton buttonSetAction "uiNamespace setVariable ['M246_Performance_mode', 2]; profileNamespace setVariable ['M246_Performance_mode', 2]; saveProfileNamespace;";

    _title ctrlAddEventHandler ["MouseButtonDown", {
        params ["_control", "_button"];
        if (_button isNotEqualTo 0) exitWith {false};
        private _mouse = getMousePosition;
        private _panelPosition = uiNamespace getVariable ["M246_Performance_position", [safeZoneX, safeZoneY]];
        uiNamespace setVariable [
            "M246_Performance_dragOffset",
            [(_mouse # 0) - (_panelPosition # 0), (_mouse # 1) - (_panelPosition # 1)]
        ];
        uiNamespace setVariable ["M246_Performance_dragging", true];
        true
    }];
    _title ctrlAddEventHandler ["MouseButtonUp", {
        params ["_control", "_button"];
        if (_button isEqualTo 0) then {
            uiNamespace setVariable ["M246_Performance_dragging", false];
            profileNamespace setVariable [
                "M246_Performance_position",
                +(uiNamespace getVariable ["M246_Performance_position", [safeZoneX, safeZoneY]])
            ];
            saveProfileNamespace;
        };
        true
    }];

    private _mouseUpHandler = _mapDisplay displayAddEventHandler ["MouseButtonUp", {
        params ["_display", "_button"];
        if (_button isEqualTo 0 && {uiNamespace getVariable ["M246_Performance_dragging", false]}) then {
            uiNamespace setVariable ["M246_Performance_dragging", false];
            profileNamespace setVariable [
                "M246_Performance_position",
                +(uiNamespace getVariable ["M246_Performance_position", [safeZoneX, safeZoneY]])
            ];
            saveProfileNamespace;
        };
        false
    }];

    private _lastRows = [];
    private _lastMode = -1;
    private _statsHtml = "";
    private _fullHtml = "";
    private _contentHeight = 0;
    private _panelHeight = _headerHeight;
    private _layoutDirty = true;

    while {visibleMap && {!isNull _mapDisplay}} do {
        private _mode = uiNamespace getVariable ["M246_Performance_mode", 0];
        if !(_mode in [0, 1, 2]) then {_mode = 0};
        private _rows = missionNamespace getVariable ["M246_Performance_rows", [[], []]];
        private _dataChanged = !(_rows isEqualTo _lastRows);
        private _modeChanged = _mode isNotEqualTo _lastMode;

        if (_dataChanged) then {
            _statsHtml = "";
            private _validRows = 0;
            {
                if (count _x >= 14) then {
                    _validRows = _validRows + 1;
                    _x params ["_name", "_fps", "_up", "_west", "_east", "_ind", "_civ", "_avg5", "_avg15", "_session", "_low", "_health"];
                    private _color = switch (_health) do {
                        case "EXCELLENT": {"#63D471"};
                        case "GOOD": {"#B7D968"};
                        case "MODERATE": {"#FFD166"};
                        case "HEAVY LOAD": {"#F8964D"};
                        default {"#EF476F"};
                    };
                    _statsHtml = _statsHtml + format [
                        "<t color='#FFFFFF' size='1.04'>%1</t>  <t color='%12' size='1.04'>%2 FPS — %11</t><br/><t color='#C7CDD4'>Up %3  |  AI W:%4 E:%5 I:%6 C:%7</t><br/><t color='#C7CDD4'>5m %8  |  15m %9  |  Session %10  |  15m Low %13</t><br/>",
                        _name, _fps toFixed 1, [_up] call _formatUptime,
                        _west, _east, _ind, _civ,
                        _avg5 toFixed 1, _avg15 toFixed 1, _session toFixed 1,
                        _health, _color, _low toFixed 1
                    ];
                    if (_forEachIndex < ((count _rows) - 1)) then {_statsHtml = _statsHtml + "<br/>"};
                };
            } forEach _rows;
            if (_validRows isEqualTo 0) then {
                _statsHtml = "<t color='#B8BEC5'>Waiting for server and headless-client samples...</t>";
            };
            _fullHtml = _statsHtml + "<br/><br/><t color='#E6C56C'>FPS PERFORMANCE SCALE</t><br/><t color='#63D471'>45–50 EXCELLENT</t>   <t color='#B7D968'>35–45 GOOD</t><br/><t color='#FFD166'>25–35 MODERATE</t>   <t color='#F8964D'>15–25 HEAVY LOAD</t><br/><t color='#EF476F'>&lt;15 CRITICAL</t><br/><br/><t size='0.80' color='#8F9AA5'>Drag the header to move this panel. Position and view mode are saved.</t>";
            _lastRows = +_rows;
        };

        if (_dataChanged || {_modeChanged}) then {
            _content ctrlShow (_mode isNotEqualTo 2);
            if (_mode isEqualTo 2) then {
                _contentHeight = 0;
                _panelHeight = _headerHeight;
            } else {
                private _contentHtml = [_fullHtml, _statsHtml] select (_mode isEqualTo 1);
                _content ctrlSetPosition [0, 0, _panelWidth - (2 * _padding), 0.8];
                _content ctrlSetStructuredText parseText _contentHtml;
                _content ctrlCommit 0;
                _contentHeight = (ctrlTextHeight _content) + 0.012;
                _panelHeight = _headerHeight + _padding + _contentHeight + _padding;
            };
            _fullButton ctrlSetBackgroundColor (if (_mode isEqualTo 0) then {[0.18, 0.48, 0.29, 1]} else {[0.10, 0.12, 0.14, 0.96]});
            _statsButton ctrlSetBackgroundColor (if (_mode isEqualTo 1) then {[0.18, 0.48, 0.29, 1]} else {[0.10, 0.12, 0.14, 0.96]});
            _minButton ctrlSetBackgroundColor (if (_mode isEqualTo 2) then {[0.18, 0.48, 0.29, 1]} else {[0.10, 0.12, 0.14, 0.96]});
            _lastMode = _mode;
            _layoutDirty = true;
        };

        private _dragging = uiNamespace getVariable ["M246_Performance_dragging", false];
        if (_dragging) then {
            private _mouse = getMousePosition;
            private _offset = uiNamespace getVariable ["M246_Performance_dragOffset", [0, 0]];
            _position = [(_mouse # 0) - (_offset # 0), (_mouse # 1) - (_offset # 1)];
            _layoutDirty = true;
        } else {
            _position = +(uiNamespace getVariable ["M246_Performance_position", _defaultPosition]);
        };

        if (_layoutDirty) then {
            _position set [0, ((_position # 0) max safeZoneX) min (safeZoneX + safeZoneW - _panelWidth)];
            _position set [1, ((_position # 1) max safeZoneY) min (safeZoneY + safeZoneH - _panelHeight)];
            uiNamespace setVariable ["M246_Performance_position", +_position];

            private _x = _position # 0;
            private _y = _position # 1;
            private _buttonsWidth = (3 * _buttonWidth) + (2 * _buttonGap);
            private _buttonsX = _x + _panelWidth - _padding - _buttonsWidth;
            private _titleWidth = (_buttonsX - _x) - (2 * _padding);
            _background ctrlSetPosition [_x, _y, _panelWidth, _panelHeight];
            _header ctrlSetPosition [_x, _y, _panelWidth, _headerHeight];
            _title ctrlSetPosition [_x + _padding, _y + 0.004, _titleWidth, _headerHeight - 0.006];
            _fullButton ctrlSetPosition [_buttonsX, _y + 0.006, _buttonWidth, _headerHeight - 0.012];
            _statsButton ctrlSetPosition [_buttonsX + _buttonWidth + _buttonGap, _y + 0.006, _buttonWidth, _headerHeight - 0.012];
            _minButton ctrlSetPosition [_buttonsX + (2 * (_buttonWidth + _buttonGap)), _y + 0.006, _buttonWidth, _headerHeight - 0.012];
            if (_mode isNotEqualTo 2) then {
                _content ctrlSetPosition [_x + _padding, _y + _headerHeight + _padding, _panelWidth - (2 * _padding), _contentHeight];
            };
            {_x ctrlCommit 0} forEach _controls;
            _layoutDirty = false;
        };

        sleep ([0.25, 0.05] select _dragging);
    };

    uiNamespace setVariable ["M246_Performance_dragging", false];
    profileNamespace setVariable [
        "M246_Performance_position",
        +(uiNamespace getVariable ["M246_Performance_position", _defaultPosition])
    ];
    saveProfileNamespace;
    if (!isNull _mapDisplay && {_mouseUpHandler >= 0}) then {
        _mapDisplay displayRemoveEventHandler ["MouseButtonUp", _mouseUpHandler];
    };
    {if (!isNull _x) then {ctrlDelete _x}} forEach _controls;
};
