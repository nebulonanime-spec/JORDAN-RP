// =============================================================================
//  JORDAN_RP - Mapping Module (Map Objects & Icons)
// =============================================================================

stock CreateMapObjects()
{
    // Bank icon & checkpoint
    CreatePickup(1274, 1, 2316.8, -14.9, 26.8, -1);

    // Hospital icon
    CreatePickup(1240, 1, 1188.0, -1474.0, 13.5, -1);

    // Police Station icon
    CreatePickup(1272, 1, 1553.0, -1675.0, 16.2, -1);

    // Ammu-Nation icon
    CreatePickup(1239, 1, 315.6, -140.2, 999.6, -1);

    // Fuel Stations
    CreatePickup(1650, 1, 615.5, -1.2, 18.4, -1);
    CreatePickup(1650, 1, -1674.0, 415.5, 7.2, -1);

    // Map Icons (shown on minimap)
    SetMapIcon(0, 2316.8, -14.9, 26.8, 52, 0xFFFFFFFF, MAPICON_LOCAL); // Bank
    SetMapIcon(1, 1188.0, -1474.0, 13.5, 56, 0xFF0000FF, MAPICON_LOCAL); // Hospital
    SetMapIcon(2, 1553.0, -1675.0, 16.2, 60, 0x0000FFFF, MAPICON_LOCAL); // Police

    print("[Mapping] Map objects and icons created.");
}
