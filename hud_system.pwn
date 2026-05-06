// =============================================================================
//  JORDAN_RP - HUD System Module
// =============================================================================

stock CreatePlayerHUD(playerid)
{
    DestroyPlayerHUD(playerid);

    // Money
    g_PHUD[playerid][0] = CreatePlayerTextDraw(playerid, 500.0, 380.0, "Money: $0");
    PlayerTextDrawFont(playerid, g_PHUD[playerid][0], 2);
    PlayerTextDrawLetterSize(playerid, g_PHUD[playerid][0], 0.25, 1.0);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][0], COLOR_GREEN);
    PlayerTextDrawSetShadow(playerid, g_PHUD[playerid][0], 1);
    PlayerTextDrawShow(playerid, g_PHUD[playerid][0]);

    // Hunger
    g_PHUD[playerid][1] = CreatePlayerTextDraw(playerid, 500.0, 395.0, "Hunger: 100%");
    PlayerTextDrawFont(playerid, g_PHUD[playerid][1], 2);
    PlayerTextDrawLetterSize(playerid, g_PHUD[playerid][1], 0.25, 1.0);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][1], COLOR_ORANGE);
    PlayerTextDrawSetShadow(playerid, g_PHUD[playerid][1], 1);
    PlayerTextDrawShow(playerid, g_PHUD[playerid][1]);

    // Thirst
    g_PHUD[playerid][2] = CreatePlayerTextDraw(playerid, 500.0, 410.0, "Thirst: 100%");
    PlayerTextDrawFont(playerid, g_PHUD[playerid][2], 2);
    PlayerTextDrawLetterSize(playerid, g_PHUD[playerid][2], 0.25, 1.0);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][2], COLOR_LIGHTBLUE);
    PlayerTextDrawSetShadow(playerid, g_PHUD[playerid][2], 1);
    PlayerTextDrawShow(playerid, g_PHUD[playerid][2]);

    // Level
    g_PHUD[playerid][3] = CreatePlayerTextDraw(playerid, 500.0, 425.0, "Level: 1");
    PlayerTextDrawFont(playerid, g_PHUD[playerid][3], 2);
    PlayerTextDrawLetterSize(playerid, g_PHUD[playerid][3], 0.25, 1.0);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][3], COLOR_GOLD);
    PlayerTextDrawSetShadow(playerid, g_PHUD[playerid][3], 1);
    PlayerTextDrawShow(playerid, g_PHUD[playerid][3]);

    // Job / Faction
    g_PHUD[playerid][4] = CreatePlayerTextDraw(playerid, 500.0, 440.0, "Job: None");
    PlayerTextDrawFont(playerid, g_PHUD[playerid][4], 2);
    PlayerTextDrawLetterSize(playerid, g_PHUD[playerid][4], 0.25, 1.0);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][4], COLOR_WHITE);
    PlayerTextDrawSetShadow(playerid, g_PHUD[playerid][4], 1);
    PlayerTextDrawShow(playerid, g_PHUD[playerid][4]);

    // Server name watermark
    g_PHUD[playerid][5] = CreatePlayerTextDraw(playerid, 320.0, 3.0, "JORDAN_RP");
    PlayerTextDrawFont(playerid, g_PHUD[playerid][5], 3);
    PlayerTextDrawLetterSize(playerid, g_PHUD[playerid][5], 0.5, 2.0);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][5], COLOR_GOLD);
    PlayerTextDrawSetShadow(playerid, g_PHUD[playerid][5], 2);
    PlayerTextDrawShow(playerid, g_PHUD[playerid][5]);
}

stock UpdateHUD(playerid)
{
    if(!IsPlayerConnected(playerid) || !PlayerData[playerid][pLogged]) return;

    new str[64];

    // Money
    format(str, sizeof(str), "Money: $%d", GetPlayerMoney(playerid));
    PlayerTextDrawSetString(playerid, g_PHUD[playerid][0], str);

    // Hunger
    new hungerColor = PlayerData[playerid][pHunger] > 40 ? COLOR_ORANGE : COLOR_RED;
    format(str, sizeof(str), "Hunger: %d%%", PlayerData[playerid][pHunger]);
    PlayerTextDrawSetString(playerid, g_PHUD[playerid][1], str);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][1], hungerColor);

    // Thirst
    new thirstColor = PlayerData[playerid][pThirst] > 40 ? COLOR_LIGHTBLUE : COLOR_RED;
    format(str, sizeof(str), "Thirst: %d%%", PlayerData[playerid][pThirst]);
    PlayerTextDrawSetString(playerid, g_PHUD[playerid][2], str);
    PlayerTextDrawColor(playerid, g_PHUD[playerid][2], thirstColor);

    // Level
    format(str, sizeof(str), "Level: %d | XP: %d", PlayerData[playerid][pLevel], PlayerData[playerid][pExp]);
    PlayerTextDrawSetString(playerid, g_PHUD[playerid][3], str);

    // Job / Faction
    if(PlayerData[playerid][pFaction] != FACTION_NONE) {
        format(str, sizeof(str), "Faction: %s", FactionData[PlayerData[playerid][pFaction]][fName]);
    } else if(PlayerData[playerid][pJob] != JOB_NONE) {
        format(str, sizeof(str), "Job: %s", JobData[PlayerData[playerid][pJob]][jName]);
    } else {
        str = "Civilian";
    }
    PlayerTextDrawSetString(playerid, g_PHUD[playerid][4], str);
}

stock DestroyPlayerHUD(playerid)
{
    for(new i = 0; i < 10; i++) {
        if(g_PHUD[playerid][i] != PlayerText:INVALID_TEXT_DRAW) {
            PlayerTextDrawDestroy(playerid, g_PHUD[playerid][i]);
            g_PHUD[playerid][i] = PlayerText:INVALID_TEXT_DRAW;
        }
    }
}
