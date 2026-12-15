/*
 * Virtual Garage by master246c - mission configuration
 *
 * These values may be changed per mission. The module is deliberately
 * namespaced so it can coexist with Overthrow and other mission frameworks.
 */

M246_VG_accessDistance = missionNamespace getVariable ["M246_VG_accessDistance", 45];
M246_VG_vehicleSearchDistance = missionNamespace getVariable ["M246_VG_vehicleSearchDistance", 65];
M246_VG_playerVehicleSelectionDistance = missionNamespace getVariable ["M246_VG_playerVehicleSelectionDistance", 35];
M246_VG_scanDistance = missionNamespace getVariable ["M246_VG_scanDistance", 220];
M246_VG_facilityRescanSeconds = missionNamespace getVariable ["M246_VG_facilityRescanSeconds", 20];
M246_VG_facilityRescanMoveDistance = missionNamespace getVariable ["M246_VG_facilityRescanMoveDistance", 30];
M246_VG_clientLoopSeconds = missionNamespace getVariable ["M246_VG_clientLoopSeconds", 2];
M246_VG_dockAccessDistance = missionNamespace getVariable ["M246_VG_dockAccessDistance", 100];
M246_VG_dockVehicleSearchDistance = missionNamespace getVariable ["M246_VG_dockVehicleSearchDistance", 150];
M246_VG_dockPlayerVehicleSelectionDistance = missionNamespace getVariable ["M246_VG_dockPlayerVehicleSelectionDistance", 75];
M246_VG_airportAccessDistance = missionNamespace getVariable ["M246_VG_airportAccessDistance", 90];
M246_VG_maxVehiclesPerPlayer = missionNamespace getVariable ["M246_VG_maxVehiclesPerPlayer", 60];
M246_VG_maxVehiclesPerGroup = missionNamespace getVariable ["M246_VG_maxVehiclesPerGroup", 120];
M246_VG_inactivityReturnSeconds = missionNamespace getVariable ["M246_VG_inactivityReturnSeconds", 1800];
M246_VG_inactivityScanSeconds = missionNamespace getVariable ["M246_VG_inactivityScanSeconds", 60];
M246_VG_registryDiscoverySeconds = missionNamespace getVariable ["M246_VG_registryDiscoverySeconds", 600];

M246_VG_groundPlacementRadius = missionNamespace getVariable ["M246_VG_groundPlacementRadius", 75];
M246_VG_helipadPlacementRadius = missionNamespace getVariable ["M246_VG_helipadPlacementRadius", 55];
M246_VG_hangarPlacementRadius = missionNamespace getVariable ["M246_VG_hangarPlacementRadius", 160];
M246_VG_airportPlacementRadius = missionNamespace getVariable ["M246_VG_airportPlacementRadius", 200];
M246_VG_dockPlacementRadius = missionNamespace getVariable ["M246_VG_dockPlacementRadius", 150];
M246_VG_maxSlope = missionNamespace getVariable ["M246_VG_maxSlope", 12];

// Hangars retrieve fixed-wing aircraft, helicopters, cars, and trucks.
M246_VG_hangarClasses = missionNamespace getVariable ["M246_VG_hangarClasses", [
    "Land_Hangar_F",
    "Land_TentHangar_V1_F",
    "Land_Airport_01_hangar_F",
    "Land_Airport_02_hangar_left_F",
    "Land_Airport_02_hangar_right_F"
]];

// These are the same four helipad assets offered by Overthrow's base-building menu.
// They retrieve fixed-wing aircraft, helicopters, cars, and trucks.
M246_VG_helipadClasses = missionNamespace getVariable ["M246_VG_helipadClasses", [
    "Land_HelipadCircle_F",
    "Land_HelipadCivil_F",
    "Land_HelipadRescue_F",
    "Land_HelipadSquare_F"
]];

// Airport terminals, terminal sections, control towers, and airstrip platforms provide
// aircraft access where no hangar exists. Covers Altis, Malden, Tanoa, and Livonia.
M246_VG_airportClasses = missionNamespace getVariable ["M246_VG_airportClasses", [
    "Land_Airport_center_F",
    "Land_Airport_left_F",
    "Land_Airport_right_F",
    "Land_AirstripPlatform_01_F",
    "Land_Airport_01_terminal_F",
    "Land_Airport_01_controlTower_F",
    "Land_Airport_02_terminal_F",
    "Land_Airport_02_controlTower_F",
    "Land_Airport_Tower_F"
]];

// Large garages retrieve cars, trucks, MRAPs, and other wheeled Car subclasses.
// The industrial garage and metal-shed classes cover the older Altis/Malden assets.
M246_VG_largeGarageClasses = missionNamespace getVariable ["M246_VG_largeGarageClasses", [
    "Land_GarageRow_01_F",
    "Land_GarageShelter_01_F",
    "Land_i_Garage_V1_F",
    "Land_i_Garage_V2_F",
    "Land_Metal_Shed_F",
    "Land_CarService_F",
    "Land_FuelStation_01_workshop_F",
    "Land_FuelStation_02_workshop_F",
    "Land_Warehouse_03_F",
    "Land_i_Shed_Ind_F",
    "Land_dp_smallFactory_F"
]];

// Gas-station pumps retrieve the same ground vehicles as large garages.
M246_VG_gasStationClasses = missionNamespace getVariable ["M246_VG_gasStationClasses", [
    "Land_FuelStation_02_pump_F",
    "Land_FuelStation_01_pump_F",
    "Land_fs_feed_F",
    "Land_FuelStation_Feed_F",
    "Land_FuelStation_03_pump_F",
    "Land_FuelStation_01_pump_malevil_F"
]];

// Docks retrieve boats, cars, and trucks. Includes Tanoa wooden/concrete pier segments,
// Overthrow's boat-dealer piers, quays, and the common Altis/Malden pier assets.
M246_VG_dockClasses = missionNamespace getVariable ["M246_VG_dockClasses", [
    "Land_PierConcrete_01_4m_ladders_F",
    "Land_PierConcrete_01_16m_F",
    "Land_PierConcrete_01_30deg_F",
    "Land_PierConcrete_01_end_F",
    "Land_PierConcrete_01_steps_F",
    "Land_PierWooden_01_10m_noRails_F",
    "Land_PierWooden_01_16m_F",
    "Land_PierWooden_01_dock_F",
    "Land_PierWooden_01_platform_F",
    "Land_PierWooden_01_hut_F",
    "Land_PierWooden_01_ladder_F",
    "Land_PierWooden_02_16m_F",
    "Land_PierWooden_02_30deg_F",
    "Land_PierWooden_02_barrel_F",
    "Land_PierWooden_02_hut_F",
    "Land_PierWooden_02_ladder_F",
    "Land_PierWooden_03_F",
    "Land_QuayConcrete_01_5m_ladder_F",
    "Land_QuayConcrete_01_20m_F",
    "Land_Pier_F",
    "Land_Pier_small_F",
    "Land_nav_pier_c_F",
    "Land_nav_pier_m_F",
    "Land_Pier_addon",
    "Land_Pier_Box_F",
    "Land_Pier_wall_F",
    "Land_PierLadder_F"
]];

// One persistent pool per player, shared between compatible facilities.
M246_VG_persistenceKey = missionNamespace getVariable [
    "M246_VG_persistenceKey",
    format ["VirtualGarage_v1_%1", worldName]
];

// RP groups and their shared garages are stored separately from personal garages.
M246_VG_groupPersistenceKey = missionNamespace getVariable [
    "M246_VG_groupPersistenceKey",
    format ["VirtualGarageGroups_v1_%1", worldName]
];

M246_VG_allFacilityClasses = [];
{
    M246_VG_allFacilityClasses append _x;
} forEach [
    M246_VG_hangarClasses,
    M246_VG_helipadClasses,
    M246_VG_airportClasses,
    M246_VG_largeGarageClasses,
    M246_VG_gasStationClasses,
    M246_VG_dockClasses
];
M246_VG_allFacilityClasses = M246_VG_allFacilityClasses arrayIntersect M246_VG_allFacilityClasses;
