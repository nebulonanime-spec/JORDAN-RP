// =============================================================================
//  JORDAN_RP - Vehicle System Module
// =============================================================================

stock InitVehicles()
{
    // LSPD Vehicles
    CreateVehicle(596, 1543.0, -1634.0, 13.5, 90.0, 1, 1, -1);  // Police Car
    CreateVehicle(596, 1547.0, -1634.0, 13.5, 90.0, 1, 1, -1);
    CreateVehicle(597, 1551.0, -1634.0, 13.5, 90.0, 1, 1, -1);  // Police2
    CreateVehicle(598, 1555.0, -1634.0, 13.5, 90.0, 1, 1, -1);  // Police3
    CreateVehicle(427, 1559.0, -1634.0, 13.5, 90.0, 1, 1, -1);  // Enforcer

    // EMS Vehicles
    CreateVehicle(416, 1190.0, -1476.0, 13.5, 0.0, 3, 1, -1);   // Ambulance
    CreateVehicle(416, 1194.0, -1476.0, 13.5, 0.0, 3, 1, -1);
    CreateVehicle(433, 1198.0, -1476.0, 13.5, 0.0, 3, 1, -1);   // Ambulance Bike

    // Army Vehicles
    CreateVehicle(432, -1620.0, 2335.0, 7.5, 0.0, 4, 1, -1);    // Rhino
    CreateVehicle(433, -1616.0, 2335.0, 7.5, 0.0, 4, 1, -1);    // Barracks

    // Public Vehicles (Spawn Area)
    CreateVehicle(445, 1955.0, -1038.0, 23.5, 270.0, -1, -1, 60000); // Infernus
    CreateVehicle(411, 1960.0, -1038.0, 23.5, 270.0, -1, -1, 60000); // Infernus

    print("[Vehicles] Server vehicles created.");
}

// Pickup creation for job zones
stock CreatePickups()
{
    g_MinerPickup   = CreatePickup(1239, 1, 1677.9, 419.6, 7.7, -1);
    g_FisherPickup  = CreatePickup(1239, 1, -2232.0, -214.6, 35.3, -1);
    g_TruckerPickup = CreatePickup(1239, 1, -1980.0, 143.0, 28.6, -1);
    g_TaxiPickup    = CreatePickup(1239, 1, 1958.3, -1040.5, 23.5, -1);
    g_MechanicPickup= CreatePickup(1239, 1, -1984.0, -57.0, 45.4, -1);
    print("[Pickups] Job pickups created.");
}
