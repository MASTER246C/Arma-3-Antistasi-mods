/*
    Arma 3 Server Performance Monitor - user configuration

    Edit the three labels below. No map name is required: the monitor works
    with any terrain because it only reads engine and locality information.
*/

SPM_panelTitle = "COMMUNITY PERFORMANCE";
SPM_serverLabel = "SERVER";
SPM_hcLabel = "HC1";

// Panel placement and appearance (safe-zone coordinates).
SPM_panelWidth = 0.46;
SPM_panelRightMargin = 0.03;
SPM_panelTopMargin = 0.03;
SPM_panelBackground = [0, 0, 0, 0.72];

// Five seconds gives 60 samples per 5 minutes and 180 per 15 minutes.
SPM_sampleInterval = 5;
