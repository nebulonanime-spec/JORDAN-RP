// =============================================================================
//  JORDAN_RP - Faction System Module
// =============================================================================

stock InitFactions()
{
    // FACTION_NONE (0) - skip

    // LSPD
    FactionData[FACTION_LSPD][fName]    = "LSPD";
    FactionData[FACTION_LSPD][fColor]   = COLOR_LSPD;
    FactionData[FACTION_LSPD][fType]    = 0; // Law
    FactionData[FACTION_LSPD][fSalary]  = 1500;
    FactionData[FACTION_LSPD][fRankName][0] = "Cadet";
    FactionData[FACTION_LSPD][fRankName][1] = "Officer";
    FactionData[FACTION_LSPD][fRankName][2] = "Detective";
    FactionData[FACTION_LSPD][fRankName][3] = "Sergeant";
    FactionData[FACTION_LSPD][fRankName][4] = "Lieutenant";
    FactionData[FACTION_LSPD][fRankName][5] = "Chief";
    FactionData[FACTION_LSPD][fSkin][0] = 280;
    FactionData[FACTION_LSPD][fSkin][1] = 281;
    FactionData[FACTION_LSPD][fSkin][2] = 282;
    FactionData[FACTION_LSPD][fSkin][3] = 283;
    FactionData[FACTION_LSPD][fSkin][4] = 284;

    // EMS
    FactionData[FACTION_EMS][fName]    = "EMS";
    FactionData[FACTION_EMS][fColor]   = COLOR_EMS;
    FactionData[FACTION_EMS][fType]    = 1; // Medical
    FactionData[FACTION_EMS][fSalary]  = 1200;
    FactionData[FACTION_EMS][fRankName][0] = "Trainee";
    FactionData[FACTION_EMS][fRankName][1] = "Paramedic";
    FactionData[FACTION_EMS][fRankName][2] = "Doctor";
    FactionData[FACTION_EMS][fRankName][3] = "Surgeon";
    FactionData[FACTION_EMS][fRankName][4] = "Head Doctor";
    FactionData[FACTION_EMS][fRankName][5] = "Chief Medical";
    FactionData[FACTION_EMS][fSkin][0] = 276;
    FactionData[FACTION_EMS][fSkin][1] = 277;
    FactionData[FACTION_EMS][fSkin][2] = 278;
    FactionData[FACTION_EMS][fSkin][3] = 279;
    FactionData[FACTION_EMS][fSkin][4] = 275;

    // ARMY
    FactionData[FACTION_ARMY][fName]    = "Army";
    FactionData[FACTION_ARMY][fColor]   = COLOR_ARMY;
    FactionData[FACTION_ARMY][fType]    = 2; // Military
    FactionData[FACTION_ARMY][fSalary]  = 2000;
    FactionData[FACTION_ARMY][fRankName][0] = "Private";
    FactionData[FACTION_ARMY][fRankName][1] = "Corporal";
    FactionData[FACTION_ARMY][fRankName][2] = "Sergeant";
    FactionData[FACTION_ARMY][fRankName][3] = "Lieutenant";
    FactionData[FACTION_ARMY][fRankName][4] = "Colonel";
    FactionData[FACTION_ARMY][fRankName][5] = "General";
    FactionData[FACTION_ARMY][fSkin][0] = 287;
    FactionData[FACTION_ARMY][fSkin][1] = 288;
    FactionData[FACTION_ARMY][fSkin][2] = 289;
    FactionData[FACTION_ARMY][fSkin][3] = 290;
    FactionData[FACTION_ARMY][fSkin][4] = 291;

    // GROVE STREET
    FactionData[FACTION_GROVE][fName]    = "Grove Street";
    FactionData[FACTION_GROVE][fColor]   = COLOR_GROVE;
    FactionData[FACTION_GROVE][fType]    = 3; // Gang
    FactionData[FACTION_GROVE][fSalary]  = 0;
    FactionData[FACTION_GROVE][fRankName][0] = "Recruit";
    FactionData[FACTION_GROVE][fRankName][1] = "Soldier";
    FactionData[FACTION_GROVE][fRankName][2] = "OG";
    FactionData[FACTION_GROVE][fRankName][3] = "Shot Caller";
    FactionData[FACTION_GROVE][fRankName][4] = "Underboss";
    FactionData[FACTION_GROVE][fRankName][5] = "Leader";
    FactionData[FACTION_GROVE][fSkin][0] = 105;
    FactionData[FACTION_GROVE][fSkin][1] = 106;
    FactionData[FACTION_GROVE][fSkin][2] = 107;
    FactionData[FACTION_GROVE][fSkin][3] = 108;
    FactionData[FACTION_GROVE][fSkin][4] = 109;

    // BALLAS
    FactionData[FACTION_BALLAS][fName]    = "Ballas";
    FactionData[FACTION_BALLAS][fColor]   = COLOR_BALLAS;
    FactionData[FACTION_BALLAS][fType]    = 3; // Gang
    FactionData[FACTION_BALLAS][fSalary]  = 0;
    FactionData[FACTION_BALLAS][fRankName][0] = "Recruit";
    FactionData[FACTION_BALLAS][fRankName][1] = "Soldier";
    FactionData[FACTION_BALLAS][fRankName][2] = "OG";
    FactionData[FACTION_BALLAS][fRankName][3] = "Shot Caller";
    FactionData[FACTION_BALLAS][fRankName][4] = "Underboss";
    FactionData[FACTION_BALLAS][fRankName][5] = "Leader";
    FactionData[FACTION_BALLAS][fSkin][0] = 102;
    FactionData[FACTION_BALLAS][fSkin][1] = 103;
    FactionData[FACTION_BALLAS][fSkin][2] = 104;
    FactionData[FACTION_BALLAS][fSkin][3] = 110;
    FactionData[FACTION_BALLAS][fSkin][4] = 111;

    // MAFIA
    FactionData[FACTION_MAFIA][fName]    = "Mafia";
    FactionData[FACTION_MAFIA][fColor]   = COLOR_MAFIA;
    FactionData[FACTION_MAFIA][fType]    = 3; // Gang
    FactionData[FACTION_MAFIA][fSalary]  = 0;
    FactionData[FACTION_MAFIA][fRankName][0] = "Associate";
    FactionData[FACTION_MAFIA][fRankName][1] = "Soldier";
    FactionData[FACTION_MAFIA][fRankName][2] = "Capo";
    FactionData[FACTION_MAFIA][fRankName][3] = "Underboss";
    FactionData[FACTION_MAFIA][fRankName][4] = "Consigliere";
    FactionData[FACTION_MAFIA][fRankName][5] = "Don";
    FactionData[FACTION_MAFIA][fSkin][0] = 211;
    FactionData[FACTION_MAFIA][fSkin][1] = 212;
    FactionData[FACTION_MAFIA][fSkin][2] = 213;
    FactionData[FACTION_MAFIA][fSkin][3] = 214;
    FactionData[FACTION_MAFIA][fSkin][4] = 215;

    print("[Factions] All factions initialized.");
}

stock HandleFactionDialog(playerid, listitem)
{
    // Called from DIALOG_FACTION
    // Used for faction-specific sub-menus
}

// --- Faction Commands ---

CMD:setfaction(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_HEADADMIN)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");

    new targetid, factionid, rank;
    if(sscanf(params, "uii", targetid, factionid, rank))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /setfaction [playerid] [factionid] [rank]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    if(factionid < 0 || factionid >= MAX_FACTIONS) return SendClientMessage(playerid, COLOR_RED, "Invalid faction.");
    if(rank < 0 || rank > 5) return SendClientMessage(playerid, COLOR_RED, "Rank must be 0-5.");

    PlayerData[targetid][pFaction]     = factionid;
    PlayerData[targetid][pFactionRank] = rank;
    PlayerData[targetid][pOnDuty]      = 0;

    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));

    if(factionid == FACTION_NONE) {
        format(msg, sizeof(msg), "[Admin] %s removed %s from faction.", name, tname);
        SendClientMessage(targetid, COLOR_RED, "You have been removed from your faction.");
    } else {
        format(msg, sizeof(msg), "[Admin] %s set %s to %s rank %d.", name, tname,
            FactionData[factionid][fName], rank);
        new tmsg[128];
        format(tmsg, sizeof(tmsg), "You have been set to %s - %s.",
            FactionData[factionid][fName], FactionData[factionid][fRankName][rank]);
        SendClientMessage(targetid, COLOR_GREEN, tmsg);
    }
    SendClientMessageToAll(COLOR_SERVER, msg);
    return 1;
}

CMD:setrank(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_ADMIN)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid, rank;
    if(sscanf(params, "ui", targetid, rank))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /setrank [playerid] [rank 0-5]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    if(PlayerData[targetid][pFaction] == FACTION_NONE) return SendClientMessage(playerid, COLOR_RED, "Player has no faction.");
    if(rank < 0 || rank > 5) return SendClientMessage(playerid, COLOR_RED, "Rank must be 0-5.");

    PlayerData[targetid][pFactionRank] = rank;
    new faction = PlayerData[targetid][pFaction];
    new msg[128];
    format(msg, sizeof(msg), "Your rank has been set to: %s", FactionData[faction][fRankName][rank]);
    SendClientMessage(targetid, COLOR_GREEN, msg);
    SendClientMessage(playerid, COLOR_GREEN, "Rank updated.");
    return 1;
}

CMD:members(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pFaction] == FACTION_NONE)
        return SendClientMessage(playerid, COLOR_RED, "You are not in a faction.");

    new faction = PlayerData[playerid][pFaction];
    new str[512];
    format(str, sizeof(str), "Online members of %s:\n\n", FactionData[faction][fName]);

    new count = 0;
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pFaction] == faction) {
            new name[MAX_PLAYER_NAME], line[64];
            GetPlayerName(i, name, sizeof(name));
            format(line, sizeof(line), "%s - %s %s\n", name,
                FactionData[faction][fRankName][PlayerData[i][pFactionRank]],
                PlayerData[i][pOnDuty] ? "(On Duty)" : "(Off Duty)");
            strcat(str, line, sizeof(str));
            count++;
        }
    }
    if(count == 0) strcat(str, "No members online.", sizeof(str));
    ShowPlayerDialog(playerid, -1, DIALOG_STYLE_MSGBOX, "Faction Members", str, "Close", "");
    return 1;
}

CMD:factions(playerid, params[])
{
    new str[512] = "Active Factions:\n\n";
    for(new i = 1; i < MAX_FACTIONS; i++) {
        new count = 0;
        for(new j = 0; j < MAX_PLAYERS; j++) {
            if(IsPlayerConnected(j) && PlayerData[j][pFaction] == i) count++;
        }
        new line[64];
        format(line, sizeof(line), "%s - Online: %d\n", FactionData[i][fName], count);
        strcat(str, line, sizeof(str));
    }
    ShowPlayerDialog(playerid, -1, DIALOG_STYLE_MSGBOX, "Factions", str, "Close", "");
    return 1;
}

// Faction spawn points
stock GetFactionSpawn(faction, &Float:x, &Float:y, &Float:z)
{
    switch(faction) {
        case FACTION_LSPD:  { x = 1553.0; y = -1675.0; z = 16.2; }
        case FACTION_EMS:   { x = 1188.0; y = -1474.0; z = 13.6; }
        case FACTION_ARMY:  { x = -1619.0; y = 2331.0; z = 7.2; }
        case FACTION_GROVE: { x = 2524.0; y = -1679.0; z = 14.0; }
        case FACTION_BALLAS:{ x = 2071.0; y = -1796.0; z = 13.5; }
        case FACTION_MAFIA: { x = -2696.0; y = 213.0; z = 4.9; }
        default:            { x = 1958.3; y = -1040.5; z = 23.5; }
    }
}
