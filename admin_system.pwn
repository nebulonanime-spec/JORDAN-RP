// =============================================================================
//  JORDAN_RP - Admin System Module
// =============================================================================

CMD:setadmin(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_OWNER)
        return SendClientMessage(playerid, COLOR_RED, "Only the owner can set admin levels.");
    new targetid, level;
    if(sscanf(params, "ui", targetid, level))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /setadmin [playerid] [level 0-5]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    if(level < 0 || level > 5) return SendClientMessage(playerid, COLOR_RED, "Level must be 0-5.");

    PlayerData[targetid][pAdminLevel] = level;
    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));

    static const levelNames[][] = {"None","Helper","Moderator","Admin","HeadAdmin","Owner"};
    format(msg, sizeof(msg), "[Admin] %s set %s admin level to %s.", name, tname, levelNames[level]);
    SendClientMessageToAll(COLOR_SERVER, msg);
    return 1;
}

CMD:kick(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid, reason[64];
    if(sscanf(params, "us[64]", targetid, reason))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /kick [playerid] [reason]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "[Admin] %s kicked %s. Reason: %s", name, tname, reason);
    SendClientMessageToAll(COLOR_RED, msg);
    SetTimerEx("DelayedKick", 500, false, "i", targetid);
    return 1;
}

forward DelayedKick(targetid);
public DelayedKick(targetid)
{
    if(IsPlayerConnected(targetid)) Kick(targetid);
    return 1;
}

CMD:ban(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_ADMIN)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid, reason[64];
    if(sscanf(params, "us[64]", targetid, reason))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /ban [playerid] [reason]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "[Admin] %s banned %s. Reason: %s", name, tname, reason);
    SendClientMessageToAll(COLOR_RED, msg);
    Ban(targetid);
    return 1;
}

CMD:warn(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_HELPER)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid, reason[64];
    if(sscanf(params, "us[64]", targetid, reason))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /warn [playerid] [reason]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    PlayerData[targetid][pWarns]++;
    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "[Warn] %s warned %s (Warns: %d). Reason: %s",
        name, tname, PlayerData[targetid][pWarns], reason);
    SendClientMessageToAll(COLOR_RED, msg);

    if(PlayerData[targetid][pWarns] >= 3) {
        format(msg, sizeof(msg), "[Auto-Kick] %s reached 3 warns and was kicked.", tname);
        SendClientMessageToAll(COLOR_RED, msg);
        SetTimerEx("DelayedKick", 500, false, "i", targetid);
    }
    return 1;
}

CMD:mute(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_HELPER)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid;
    if(sscanf(params, "u", targetid))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /mute [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    PlayerData[targetid][pMuted] = 1;
    new tname[MAX_PLAYER_NAME], msg[64];
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "[Admin] %s has been muted.", tname);
    SendClientMessageToAll(COLOR_RED, msg);
    return 1;
}

CMD:unmute(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_HELPER)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid;
    if(sscanf(params, "u", targetid))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /unmute [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    PlayerData[targetid][pMuted] = 0;
    new tname[MAX_PLAYER_NAME], msg[64];
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "[Admin] %s has been unmuted.", tname);
    SendClientMessageToAll(COLOR_GREEN, msg);
    return 1;
}

CMD:tp(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid;
    if(sscanf(params, "u", targetid))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /tp [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new Float:x, Float:y, Float:z;
    GetPlayerPos(targetid, x, y, z);
    SetPlayerPos(playerid, x + 1.0, y, z);
    SetPlayerInterior(playerid, GetPlayerInterior(targetid));
    SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(targetid));
    SendClientMessage(playerid, COLOR_GREEN, "Teleported.");
    return 1;
}

CMD:tphere(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid;
    if(sscanf(params, "u", targetid))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /tphere [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    SetPlayerPos(targetid, x + 1.0, y, z);
    SetPlayerInterior(targetid, GetPlayerInterior(playerid));
    SetPlayerVirtualWorld(targetid, GetPlayerVirtualWorld(playerid));
    SendClientMessage(playerid, COLOR_GREEN, "Player teleported to you.");
    SendClientMessage(targetid, COLOR_YELLOW, "An admin teleported you.");
    return 1;
}

CMD:goto(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new Float:x, Float:y, Float:z;
    if(sscanf(params, "fff", x, y, z))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /goto [x] [y] [z]");
    SetPlayerPos(playerid, x, y, z);
    SendClientMessage(playerid, COLOR_GREEN, "Teleported to coordinates.");
    return 1;
}

CMD:givemoney(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_ADMIN)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid, amount;
    if(sscanf(params, "ui", targetid, amount))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /givemoney [playerid] [amount]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    GivePlayerMoney(targetid, amount);
    PlayerData[targetid][pMoney] += amount;
    new msg[64];
    format(msg, sizeof(msg), "[Admin] You gave %s $%d.", "player", amount);
    SendClientMessage(playerid, COLOR_GREEN, msg);
    format(msg, sizeof(msg), "[Admin] You received $%d.", amount);
    SendClientMessage(targetid, COLOR_GREEN, msg);
    return 1;
}

CMD:setlevel(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_HEADADMIN)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid, level;
    if(sscanf(params, "ui", targetid, level))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /setlevel [playerid] [level]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    if(level < 1 || level > 100) return SendClientMessage(playerid, COLOR_RED, "Level must be 1-100.");

    PlayerData[targetid][pLevel] = level;
    UpdateHUD(targetid);
    SendClientMessage(playerid, COLOR_GREEN, "Level set.");
    new msg[64];
    format(msg, sizeof(msg), "[Admin] Your level was set to %d.", level);
    SendClientMessage(targetid, COLOR_GREEN, msg);
    return 1;
}

CMD:heal_target(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid;
    if(sscanf(params, "u", targetid))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /healp [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    SetPlayerHealth(targetid, 100.0);
    SetPlayerArmour(targetid, 100.0);
    SendClientMessage(playerid, COLOR_GREEN, "Player healed.");
    SendClientMessage(targetid, COLOR_GREEN, "[Admin] You have been healed by an admin.");
    return 1;
}

CMD:announce(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_ADMIN)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /announce [text]");

    new msg[256];
    format(msg, sizeof(msg), "[Announcement] %s", params);
    SendClientMessageToAll(COLOR_GOLD, msg);
    GameTextForAll(params, 5000, 3);
    return 1;
}

CMD:spectate(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid;
    if(sscanf(params, "u", targetid))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /spectate [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    TogglePlayerSpectating(playerid, 1);
    PlayerSpectatePlayer(playerid, targetid);
    SendClientMessage(playerid, COLOR_YELLOW, "Spectating. Type /stopspectate to stop.");
    return 1;
}

CMD:stopspectate(playerid, params[])
{
    TogglePlayerSpectating(playerid, 0);
    SpawnPlayer(playerid);
    return 1;
}

CMD:adminlist(playerid, params[])
{
    static const levelNames[][] = {"None","Helper","Moderator","Admin","HeadAdmin","Owner"};
    new str[512] = "Online Admins:\n\n";
    new count = 0;
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pAdminLevel] >= ADMIN_HELPER) {
            new name[MAX_PLAYER_NAME], line[64];
            GetPlayerName(i, name, sizeof(name));
            format(line, sizeof(line), "%s - %s\n", name, levelNames[PlayerData[i][pAdminLevel]]);
            strcat(str, line, sizeof(str));
            count++;
        }
    }
    if(count == 0) strcat(str, "No admins online.", sizeof(str));
    ShowPlayerDialog(playerid, -1, DIALOG_STYLE_MSGBOX, "Admin List", str, "Close", "");
    return 1;
}

CMD:noclip(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_HEADADMIN)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    static bool:flying[MAX_PLAYERS];
    flying[playerid] = !flying[playerid];
    if(flying[playerid]) {
        SetPlayerPos(playerid, 0.0, 0.0, 200.0);
        SendClientMessage(playerid, COLOR_GREEN, "Fly mode ON (not true noclip - use admin tools).");
    } else {
        SendClientMessage(playerid, COLOR_YELLOW, "Fly mode OFF.");
    }
    return 1;
}
