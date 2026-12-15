class M246_VG_RscText
{
    deletable = 0;
    fade = 0;
    access = 0;
    type = 0;
    idc = -1;
    style = 0;
    colorBackground[] = {0, 0, 0, 0};
    colorText[] = {1, 1, 1, 1};
    font = "RobotoCondensed";
    sizeEx = 0.035;
    shadow = 1;
    colorShadow[] = {0, 0, 0, 0.5};
    fixedWidth = 0;
    lineSpacing = 1;
    text = "";
};

class M246_VG_RscStructuredText
{
    deletable = 0;
    fade = 0;
    access = 0;
    type = 13;
    idc = -1;
    style = 0;
    colorBackground[] = {0, 0, 0, 0};
    size = 0.035;
    shadow = 0;
    lineSpacing = 0;
    text = "";
    class Attributes
    {
        font = "RobotoCondensed";
        color = "#ffffff";
        align = "left";
        shadow = 1;
    };
};

class M246_VG_RscListbox
{
    deletable = 0;
    fade = 0;
    access = 0;
    type = 5;
    idc = -1;
    style = 0;
    font = "RobotoCondensed";
    sizeEx = 0.034;
    rowHeight = 0.044;
    colorText[] = {0.92, 0.92, 0.92, 1};
    colorDisabled[] = {0.4, 0.4, 0.4, 1};
    colorSelect[] = {1, 1, 1, 1};
    colorSelect2[] = {1, 1, 1, 1};
    colorBackground[] = {0.04, 0.05, 0.06, 0.94};
    colorSelectBackground[] = {0.16, 0.42, 0.23, 1};
    colorSelectBackground2[] = {0.16, 0.42, 0.23, 1};
    colorScrollbar[] = {1, 1, 1, 1};
    soundSelect[] = {"\A3\ui_f\data\sound\RscListbox\soundSelect", 0.09, 1};
    period = 1;
    maxHistoryDelay = 1;
    autoScrollSpeed = -1;
    autoScrollDelay = 5;
    autoScrollRewind = 0;
    arrowEmpty = "#(argb,8,8,3)color(1,1,1,1)";
    arrowFull = "#(argb,8,8,3)color(1,1,1,1)";
    colorPicture[] = {1, 1, 1, 1};
    colorPictureSelected[] = {1, 1, 1, 1};
    colorPictureDisabled[] = {1, 1, 1, 0.25};
    colorPictureRight[] = {1, 1, 1, 1};
    colorPictureRightSelected[] = {1, 1, 1, 1};
    colorPictureRightDisabled[] = {1, 1, 1, 0.25};
    colorTextRight[] = {1, 1, 1, 1};
    colorSelectRight[] = {0, 0, 0, 1};
    colorSelect2Right[] = {0, 0, 0, 1};
    tooltipColorText[] = {1, 1, 1, 1};
    tooltipColorBox[] = {1, 1, 1, 1};
    tooltipColorShade[] = {0, 0, 0, 0.65};
    shadow = 0;
    colorShadow[] = {0, 0, 0, 0.5};
    class ListScrollBar
    {
        width = 0;
        height = 0;
        scrollSpeed = 0.01;
        arrowEmpty = "\A3\ui_f\data\gui\cfg\scrollbar\arrowEmpty_ca.paa";
        arrowFull = "\A3\ui_f\data\gui\cfg\scrollbar\arrowFull_ca.paa";
        border = "\A3\ui_f\data\gui\cfg\scrollbar\border_ca.paa";
        thumb = "\A3\ui_f\data\gui\cfg\scrollbar\thumb_ca.paa";
        color[] = {1, 1, 1, 1};
        autoScrollEnabled = 1;
    };
};

class M246_VG_RscButton
{
    deletable = 0;
    fade = 0;
    access = 0;
    type = 1;
    idc = -1;
    style = 2;
    font = "RobotoCondensed";
    sizeEx = 0.035;
    colorText[] = {1, 1, 1, 1};
    colorDisabled[] = {0.45, 0.45, 0.45, 1};
    colorBackground[] = {0.16, 0.42, 0.23, 1};
    colorBackgroundDisabled[] = {0.12, 0.12, 0.12, 1};
    colorBackgroundActive[] = {0.22, 0.58, 0.31, 1};
    colorFocused[] = {0.22, 0.58, 0.31, 1};
    colorShadow[] = {0, 0, 0, 0};
    colorBorder[] = {0, 0, 0, 0};
    borderSize = 0;
    shadow = 2;
    offsetX = 0;
    offsetY = 0;
    offsetPressedX = 0.002;
    offsetPressedY = 0.002;
    soundEnter[] = {"\A3\ui_f\data\sound\RscButton\soundEnter", 0.09, 1};
    soundPush[] = {"\A3\ui_f\data\sound\RscButton\soundPush", 0.09, 1};
    soundClick[] = {"\A3\ui_f\data\sound\RscButton\soundClick", 0.09, 1};
    soundEscape[] = {"\A3\ui_f\data\sound\RscButton\soundEscape", 0.09, 1};
};

class M246_VG_RscEdit
{
    deletable = 0;
    fade = 0;
    access = 0;
    type = 2;
    idc = -1;
    style = 0;
    font = "RobotoCondensed";
    sizeEx = 0.035;
    colorText[] = {1, 1, 1, 1};
    colorDisabled[] = {0.4, 0.4, 0.4, 1};
    colorSelection[] = {0.16, 0.42, 0.23, 1};
    colorBackground[] = {0.04, 0.05, 0.06, 0.96};
    autocomplete = "";
    text = "";
    shadow = 0;
    canModify = 1;
};

class M246_VG_Dialog
{
    idd = 88000;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['M246_VG_display', _this select 0]; [] call M246_VG_fnc_refreshDialog;";
    onUnload = "uiNamespace setVariable ['M246_VG_display', displayNull];";

    class ControlsBackground
    {
        class Background: M246_VG_RscText
        {
            x = safeZoneX + safeZoneW * 0.17;
            y = safeZoneY + safeZoneH * 0.14;
            w = safeZoneW * 0.66;
            h = safeZoneH * 0.72;
            colorBackground[] = {0.025, 0.03, 0.035, 0.97};
        };
        class Header: M246_VG_RscText
        {
            x = safeZoneX + safeZoneW * 0.17;
            y = safeZoneY + safeZoneH * 0.14;
            w = safeZoneW * 0.66;
            h = safeZoneH * 0.065;
            colorBackground[] = {0.12, 0.34, 0.18, 1};
        };
    };

    class Controls
    {
        class Title: M246_VG_RscText
        {
            idc = 88001;
            text = "VIRTUAL GARAGE";
            x = safeZoneX + safeZoneW * 0.19;
            y = safeZoneY + safeZoneH * 0.151;
            w = safeZoneW * 0.44;
            h = safeZoneH * 0.042;
            sizeEx = 0.046;
        };
        class Facility: M246_VG_RscText
        {
            idc = 88002;
            x = safeZoneX + safeZoneW * 0.59;
            y = safeZoneY + safeZoneH * 0.154;
            w = safeZoneW * 0.22;
            h = safeZoneH * 0.035;
            style = 1;
        };
        class PersonalTab: M246_VG_RscButton
        {
            idc = 88020;
            text = "PERSONAL";
            x = safeZoneX + safeZoneW * 0.19;
            y = safeZoneY + safeZoneH * 0.215;
            w = safeZoneW * 0.19;
            h = safeZoneH * 0.043;
            action = "['personal'] call M246_VG_fnc_switchGarageScope;";
        };
        class GroupTab: M246_VG_RscButton
        {
            idc = 88021;
            text = "GROUP";
            x = safeZoneX + safeZoneW * 0.395;
            y = safeZoneY + safeZoneH * 0.215;
            w = safeZoneW * 0.195;
            h = safeZoneH * 0.043;
            action = "['group'] call M246_VG_fnc_switchGarageScope;";
        };
        class ScopeLabel: M246_VG_RscText
        {
            idc = 88015;
            x = safeZoneX + safeZoneW * 0.61;
            y = safeZoneY + safeZoneH * 0.219;
            w = safeZoneW * 0.19;
            h = safeZoneH * 0.034;
            style = 2;
            colorText[] = {0.62, 0.88, 0.68, 1};
        };
        class VehicleList: M246_VG_RscListbox
        {
            idc = 88010;
            x = safeZoneX + safeZoneW * 0.19;
            y = safeZoneY + safeZoneH * 0.275;
            w = safeZoneW * 0.40;
            h = safeZoneH * 0.475;
            onLBSelChanged = "_this call M246_VG_fnc_dialogSelectionChanged;";
        };
        class Details: M246_VG_RscStructuredText
        {
            idc = 88011;
            x = safeZoneX + safeZoneW * 0.61;
            y = safeZoneY + safeZoneH * 0.275;
            w = safeZoneW * 0.19;
            h = safeZoneH * 0.355;
            colorBackground[] = {0.06, 0.07, 0.08, 0.95};
        };
        class Retrieve: M246_VG_RscButton
        {
            idc = 88012;
            text = "PLACE VEHICLE";
            x = safeZoneX + safeZoneW * 0.61;
            y = safeZoneY + safeZoneH * 0.66;
            w = safeZoneW * 0.19;
            h = safeZoneH * 0.055;
            action = "[] call M246_VG_fnc_retrieveSelected;";
        };
        class Close: M246_VG_RscButton
        {
            idc = 88013;
            text = "CLOSE";
            x = safeZoneX + safeZoneW * 0.61;
            y = safeZoneY + safeZoneH * 0.73;
            w = safeZoneW * 0.19;
            h = safeZoneH * 0.055;
            colorBackground[] = {0.28, 0.10, 0.10, 1};
            colorBackgroundActive[] = {0.42, 0.14, 0.14, 1};
            colorFocused[] = {0.42, 0.14, 0.14, 1};
            action = "closeDialog 0;";
        };
        class Help: M246_VG_RscStructuredText
        {
            idc = 88014;
            x = safeZoneX + safeZoneW * 0.19;
            y = safeZoneY + safeZoneH * 0.77;
            w = safeZoneW * 0.40;
            h = safeZoneH * 0.055;
            text = "Select a vehicle to inspect its stored damage, then place it exactly where you want.";
        };
    };
};

class M246_VG_StoreDialog
{
    idd = 88200;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['M246_VG_storeDisplay', _this select 0]; [] call M246_VG_fnc_refreshStoreDialog;";
    onUnload = "uiNamespace setVariable ['M246_VG_storeDisplay', displayNull];";

    class ControlsBackground
    {
        class Background: M246_VG_RscText
        {
            x = safeZoneX + safeZoneW * 0.31;
            y = safeZoneY + safeZoneH * 0.27;
            w = safeZoneW * 0.38;
            h = safeZoneH * 0.46;
            colorBackground[] = {0.025, 0.03, 0.035, 0.98};
        };
        class Header: M246_VG_RscText
        {
            x = safeZoneX + safeZoneW * 0.31;
            y = safeZoneY + safeZoneH * 0.27;
            w = safeZoneW * 0.38;
            h = safeZoneH * 0.06;
            colorBackground[] = {0.12, 0.34, 0.18, 1};
        };
    };
    class Controls
    {
        class Title: M246_VG_RscText
        {
            text = "STORE VEHICLE";
            x = safeZoneX + safeZoneW * 0.33;
            y = safeZoneY + safeZoneH * 0.282;
            w = safeZoneW * 0.34;
            h = safeZoneH * 0.035;
            sizeEx = 0.043;
        };
        class Details: M246_VG_RscStructuredText
        {
            idc = 88202;
            x = safeZoneX + safeZoneW * 0.33;
            y = safeZoneY + safeZoneH * 0.35;
            w = safeZoneW * 0.34;
            h = safeZoneH * 0.18;
        };
        class Personal: M246_VG_RscButton
        {
            text = "STORE IN PERSONAL GARAGE";
            x = safeZoneX + safeZoneW * 0.33;
            y = safeZoneY + safeZoneH * 0.545;
            w = safeZoneW * 0.16;
            h = safeZoneH * 0.06;
            action = "['personal'] call M246_VG_fnc_chooseStoreScope;";
        };
        class Group: M246_VG_RscButton
        {
            text = "DONATE TO GROUP";
            x = safeZoneX + safeZoneW * 0.51;
            y = safeZoneY + safeZoneH * 0.545;
            w = safeZoneW * 0.16;
            h = safeZoneH * 0.06;
            colorBackground[] = {0.15, 0.28, 0.48, 1};
            colorBackgroundActive[] = {0.20, 0.39, 0.66, 1};
            colorFocused[] = {0.20, 0.39, 0.66, 1};
            action = "['group'] call M246_VG_fnc_chooseStoreScope;";
        };
        class Cancel: M246_VG_RscButton
        {
            text = "CANCEL";
            x = safeZoneX + safeZoneW * 0.33;
            y = safeZoneY + safeZoneH * 0.63;
            w = safeZoneW * 0.34;
            h = safeZoneH * 0.055;
            colorBackground[] = {0.28, 0.10, 0.10, 1};
            colorBackgroundActive[] = {0.42, 0.14, 0.14, 1};
            colorFocused[] = {0.42, 0.14, 0.14, 1};
            action = "closeDialog 0;";
        };
    };
};

class M246_VG_GroupDialog
{
    idd = 88100;
    movingEnable = 0;
    enableSimulation = 1;
    onLoad = "uiNamespace setVariable ['M246_VG_groupDisplay', _this select 0]; [] call M246_VG_fnc_refreshGroupDialog;";
    onUnload = "uiNamespace setVariable ['M246_VG_groupDisplay', displayNull];";

    class ControlsBackground
    {
        class Background: M246_VG_RscText
        {
            x = safeZoneX + safeZoneW * 0.13;
            y = safeZoneY + safeZoneH * 0.10;
            w = safeZoneW * 0.74;
            h = safeZoneH * 0.80;
            colorBackground[] = {0.025, 0.03, 0.035, 0.98};
        };
        class Header: M246_VG_RscText
        {
            x = safeZoneX + safeZoneW * 0.13;
            y = safeZoneY + safeZoneH * 0.10;
            w = safeZoneW * 0.74;
            h = safeZoneH * 0.065;
            colorBackground[] = {0.12, 0.27, 0.46, 1};
        };
    };
    class Controls
    {
        class Title: M246_VG_RscText
        {
            text = "RP GROUPS";
            x = safeZoneX + safeZoneW * 0.15;
            y = safeZoneY + safeZoneH * 0.112;
            w = safeZoneW * 0.24;
            h = safeZoneH * 0.04;
            sizeEx = 0.046;
        };
        class Status: M246_VG_RscText
        {
            idc = 88102;
            x = safeZoneX + safeZoneW * 0.48;
            y = safeZoneY + safeZoneH * 0.115;
            w = safeZoneW * 0.36;
            h = safeZoneH * 0.035;
            style = 1;
        };
        class GroupList: M246_VG_RscListbox
        {
            idc = 88110;
            x = safeZoneX + safeZoneW * 0.15;
            y = safeZoneY + safeZoneH * 0.19;
            w = safeZoneW * 0.31;
            h = safeZoneH * 0.46;
            onLBSelChanged = "_this call M246_VG_fnc_groupSelectionChanged;";
        };
        class MemberList: M246_VG_RscListbox
        {
            idc = 88111;
            x = safeZoneX + safeZoneW * 0.48;
            y = safeZoneY + safeZoneH * 0.19;
            w = safeZoneW * 0.36;
            h = safeZoneH * 0.32;
            onLBSelChanged = "_this call M246_VG_fnc_groupMemberSelectionChanged;";
        };
        class NameLabel: M246_VG_RscText
        {
            text = "CREATE A NEW GROUP";
            x = safeZoneX + safeZoneW * 0.15;
            y = safeZoneY + safeZoneH * 0.648;
            w = safeZoneW * 0.31;
            h = safeZoneH * 0.027;
            sizeEx = 0.029;
            colorText[] = {0.72, 0.78, 0.86, 1};
        };
        class NameInput: M246_VG_RscEdit
        {
            idc = 88112;
            x = safeZoneX + safeZoneW * 0.15;
            y = safeZoneY + safeZoneH * 0.68;
            w = safeZoneW * 0.21;
            h = safeZoneH * 0.052;
            maxChars = 32;
            text = "";
        };
        class Create: M246_VG_RscButton
        {
            idc = 88113;
            text = "CREATE";
            x = safeZoneX + safeZoneW * 0.37;
            y = safeZoneY + safeZoneH * 0.68;
            w = safeZoneW * 0.09;
            h = safeZoneH * 0.052;
            action = "['create'] call M246_VG_fnc_groupDialogAction;";
        };
        class Join: M246_VG_RscButton
        {
            idc = 88114;
            text = "JOIN AS RECRUIT";
            x = safeZoneX + safeZoneW * 0.15;
            y = safeZoneY + safeZoneH * 0.75;
            w = safeZoneW * 0.15;
            h = safeZoneH * 0.055;
            action = "['join'] call M246_VG_fnc_groupDialogAction;";
        };
        class Leave: M246_VG_RscButton
        {
            idc = 88115;
            text = "LEAVE GROUP";
            x = safeZoneX + safeZoneW * 0.31;
            y = safeZoneY + safeZoneH * 0.75;
            w = safeZoneW * 0.15;
            h = safeZoneH * 0.055;
            colorBackground[] = {0.28, 0.10, 0.10, 1};
            action = "['leave'] call M246_VG_fnc_groupDialogAction;";
        };
        class Promote: M246_VG_RscButton
        {
            idc = 88116;
            text = "PROMOTE";
            x = safeZoneX + safeZoneW * 0.48;
            y = safeZoneY + safeZoneH * 0.54;
            w = safeZoneW * 0.11;
            h = safeZoneH * 0.052;
            action = "['promote'] call M246_VG_fnc_groupDialogAction;";
        };
        class Demote: M246_VG_RscButton
        {
            idc = 88117;
            text = "DEMOTE";
            x = safeZoneX + safeZoneW * 0.60;
            y = safeZoneY + safeZoneH * 0.54;
            w = safeZoneW * 0.11;
            h = safeZoneH * 0.052;
            action = "['demote'] call M246_VG_fnc_groupDialogAction;";
        };
        class Remove: M246_VG_RscButton
        {
            idc = 88118;
            text = "REMOVE";
            x = safeZoneX + safeZoneW * 0.72;
            y = safeZoneY + safeZoneH * 0.54;
            w = safeZoneW * 0.12;
            h = safeZoneH * 0.052;
            colorBackground[] = {0.28, 0.10, 0.10, 1};
            action = "['remove'] call M246_VG_fnc_groupDialogAction;";
        };
        class RoleHelp: M246_VG_RscStructuredText
        {
            x = safeZoneX + safeZoneW * 0.48;
            y = safeZoneY + safeZoneH * 0.61;
            w = safeZoneW * 0.36;
            h = safeZoneH * 0.12;
            text = "<t color='#91b9ff'>Leader</t>: creator and manager<br/><t color='#8fe39f'>Member</t>: shared-garage access<br/><t color='#dddddd'>Recruit</t>: RP membership only<br/><br/>RP groups never change Arma squads or player map visibility.";
        };
        class Disband: M246_VG_RscButton
        {
            idc = 88119;
            text = "DISBAND GROUP";
            x = safeZoneX + safeZoneW * 0.48;
            y = safeZoneY + safeZoneH * 0.75;
            w = safeZoneW * 0.17;
            h = safeZoneH * 0.055;
            colorBackground[] = {0.36, 0.08, 0.08, 1};
            action = "['disband'] call M246_VG_fnc_groupDialogAction;";
        };
        class Close: M246_VG_RscButton
        {
            idc = 88120;
            text = "CLOSE";
            x = safeZoneX + safeZoneW * 0.67;
            y = safeZoneY + safeZoneH * 0.75;
            w = safeZoneW * 0.17;
            h = safeZoneH * 0.055;
            action = "closeDialog 0;";
        };
    };
};
