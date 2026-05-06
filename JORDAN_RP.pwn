// =============================================================================
//
//   JORDAN_RP - Full Roleplay Gamemode for SA-MP 0.3.7
//   Copyright (c) 2024 JORDAN_RP Server. All rights reserved.
//   Server Name: JORDAN_RP
//   Version: 1.0.0
//   Author: JORDAN_RP Development Team
//
// =============================================================================

#include <a_samp>
#include <a_mysql>
#include <zcmd>
#include <sscanf2>
#include <streamer>

// =============================================================================
// DEFINES & CONSTANTS
// =============================================================================

#define SERVER_NAME         "JORDAN_RP"
#define SERVER_VERSION      "1.0.0"
#define MAX_PLAYERS_RP      100
#define MYSQL_HOST          "localhost"
#define MYSQL_USER          "root"
#define MYSQL_PASS          "password"
#define MYSQL_DB            "jordan_rp"

// --- Colors ---
#define COLOR_WHITE         0xFFFFFFFF
#define COLOR_RED           0xFF0000FF
#define COLOR_GREEN         0x00FF00FF
#define COLOR_BLUE          0x0000FFFF
#define COLOR_YELLOW        0xFFFF00FF
#define COLOR_ORANGE        0xFF8000FF
#define COLOR_GREY          0xAFAFAFFF
#define COLOR_LIGHTBLUE     0x00CED1FF
#define COLOR_PINK          0xFF69B4FF
#define COLOR_PURPLE        0x800080FF
#define COLOR_GOLD          0xFFD700FF
#define COLOR_LSPD          0x0000FFFF
#define COLOR_EMS           0xFF0000FF
#define COLOR_ARMY          0x006400FF
#define COLOR_GROVE         0x00AA00FF
#define COLOR_BALLAS        0x800080FF
#define COLOR_MAFIA         0x1C1C1CFF
#define COLOR_TAXI          0xFFFF00FF
#define COLOR_HUD           0xFFFFFFAA
#define COLOR_SERVER        0xFFAA00FF

// --- Faction IDs ---
#define FACTION_NONE        0
#define FACTION_LSPD        1
#define FACTION_EMS         2
#define FACTION_ARMY        3
#define FACTION_GROVE       4
#define FACTION_BALLAS      5
#define FACTION_MAFIA       6
#define MAX_FACTIONS        7

// --- Job IDs ---
#define JOB_NONE            0
#define JOB_TAXI            1
#define JOB_MINER           2
#define JOB_FISHER          3
#define JOB_TRUCKER         4
#define JOB_MECHANIC        5
#define MAX_JOBS            6

// --- Admin Levels ---
#define ADMIN_NONE          0
#define ADMIN_HELPER        1
#define ADMIN_MOD           2
#define ADMIN_ADMIN         3
#define ADMIN_HEADADMIN     4
#define ADMIN_OWNER         5

// --- Limits ---
#define MAX_HOUSES          200
#define MAX_BUSINESSES      100
#define MAX_VEHICLES_RP     500
#define HUNGER_MAX          100
#define THIRST_MAX          100

// --- Dialog IDs ---
#define DIALOG_LOGIN        1
#define DIALOG_REGISTER     2
#define DIALOG_SPAWN        3
#define DIALOG_FACTION      4
#define DIALOG_JOB          5
#define DIALOG_SHOP         6
#define DIALOG_INVENTORY    7
#define DIALOG_VEHICLE      8

// --- Timers ---
#define HUNGER_TIMER        60000   // 1 minute
#define THIRST_TIMER        45000   // 45 seconds
#define SAVE_TIMER          300000  // 5 minutes
#define MAPICON_TIMER       10000

// =============================================================================
// ENUMERATORS
// =============================================================================

enum E_PLAYER_DATA {
    pID,
    pName[MAX_PLAYER_NAME],
    pPassword[65],
    pEmail[64],
    pSkin,
    pLevel,
    pExp,
    pMoney,
    pBank,
    pAdminLevel,
    pFaction,
    pFactionRank,
    pJob,
    pHunger,
    pThirst,
    pHealth,
    pArmour,
    Float:pX,
    Float:pY,
    Float:pZ,
    Float:pAngle,
    pInterior,
    pWorld,
    pPlayTime,
    pKills,
    pDeaths,
    pPhoneNumber,
    pJailed,
    pJailTime,
    pWarns,
    pMuted,
    bool:pLogged,
    bool:pRegistered,
    bool:pSpawned,
    pOnDuty,
    pVehicleID,
    pHouseID,
    pBusinessID
}

new PlayerData[MAX_PLAYERS][E_PLAYER_DATA];

enum E_FACTION_DATA {
    fName[32],
    fColor,
    fType,          // 0=law, 1=medical, 2=military, 3=gang
    fSpawnX[3],
    fSpawnY[3],
    fSpawnZ[3],
    fSkin[5],
    fRankName[6][32],
    fSalary
}

new FactionData[MAX_FACTIONS][E_FACTION_DATA];

enum E_JOB_DATA {
    jName[32],
    jPayPerTask,
    Float:jSpawnX,
    Float:jSpawnY,
    Float:jSpawnZ,
    jVehicleModel,
    jUniform
}

new JobData[MAX_JOBS][E_JOB_DATA];

enum E_VEHICLE_DATA {
    vModel,
    Float:vX,
    Float:vY,
    Float:vZ,
    Float:vAngle,
    vColor1,
    vColor2,
    vFaction,
    vOwnerID,
    vEngineOn,
    vLocked,
    vSAMPID
}

new VehicleData[MAX_VEHICLES_RP][E_VEHICLE_DATA];

// =============================================================================
// GLOBAL VARIABLES
// =============================================================================

new MySQL:g_SQL;
new Text:g_HUD[MAX_PLAYERS][10];
new PlayerText:g_PHUD[MAX_PLAYERS][10];
new g_SpawnMenuTimer[MAX_PLAYERS];
new g_HungerTimer;
new g_ThirstTimer;
new g_SaveTimer;
new g_ServerTime;

// Pickup IDs
new g_MinerPickup;
new g_FisherPickup;
new g_TruckerPickup;
new g_TaxiPickup;
new g_MechanicPickup;

// Checkpoint tracking
new bool:g_InMineCheckpoint[MAX_PLAYERS];
new bool:g_InFishCheckpoint[MAX_PLAYERS];
new bool:g_InTruckerCheckpoint[MAX_PLAYERS];
new bool:g_HasMinerLoad[MAX_PLAYERS];
new bool:g_HasTruckerLoad[MAX_PLAYERS];
new g_TruckerPayment[MAX_PLAYERS];

// Spawn locations
new Float:g_SpawnPos[][4] = {
    {1958.3783, -1040.5793, 23.5260, 270.0},  // Los Santos - Spawn 1
    {-2678.3, 218.9, 4.2, 0.0},               // San Fierro
    {1627.7, -1692.8, 22.7, 0.0},             // Airport
    {2230.5, -1714.7, 13.4, 0.0}              // Beach
};

// =============================================================================
// INCLUDES / MODULES
// =============================================================================

#include "../modules/mysql_functions.pwn"
#include "../modules/hud_system.pwn"
#include "../modules/faction_system.pwn"
#include "../modules/job_system.pwn"
#include "../modules/hunger_thirst.pwn"
#include "../modules/vehicle_system.pwn"
#include "../modules/admin_system.pwn"
#include "../modules/mapping.pwn"

// =============================================================================
// FORWARD DECLARATIONS
// =============================================================================

forward OnPlayerLogin(playerid);
forward OnPlayerRegister(playerid);
forward HungerTimer();
forward ThirstTimer();
forward AutoSaveTimer();
forward SalaryTimer();
forward OnMySQLQueryFinish(query[], resultid, extraid, connectionHandle);

// =============================================================================
// MAIN - GAMEMODE INIT
// =============================================================================

main() {}

public OnGameModeInit()
{
    print("===========================================");
    print("  JORDAN_RP v1.0 Loading...");
    print("===========================================");

    SetGameModeText("JORDAN_RP | Roleplay");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_STREAMED);
    ShowNameTags(1);
    EnableStuntBonusForAll(0);
    DisableInteriorEnterExits();
    SetWorldTime(12);
    SetWeather(10);
    UsePlayerPedAnims();
    AllowAdminTeleport(0);

    // Connect MySQL
    g_SQL = mysql_connect(MYSQL_HOST, MYSQL_USER, MYSQL_PASS, MYSQL_DB);
    if(mysql_errno(g_SQL) != 0) {
        print("[ERROR] MySQL connection failed!");
        SendRconCommand("exit");
        return 1;
    }
    print("[MySQL] Connected successfully!");

    // Create tables
    CreateMySQLTables();

    // Initialize systems
    InitFactions();
    InitJobs();
    InitVehicles();
    CreateMapObjects();
    CreatePickups();

    // Timers
    g_HungerTimer = SetTimer("HungerTimer", HUNGER_TIMER, true);
    g_ThirstTimer = SetTimer("ThirstTimer", THIRST_TIMER, true);
    g_SaveTimer   = SetTimer("AutoSaveTimer", SAVE_TIMER, true);
    SetTimer("SalaryTimer", 600000, true); // Salary every 10 min

    print("[JORDAN_RP] Gamemode initialized successfully!");
    print("===========================================");
    return 1;
}

public OnGameModeExit()
{
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pLogged]) {
            SavePlayerData(i);
        }
    }
    mysql_close(g_SQL);
    print("[JORDAN_RP] Gamemode exited.");
    return 1;
}

// =============================================================================
// PLAYER CONNECT / DISCONNECT
// =============================================================================

public OnPlayerConnect(playerid)
{
    // Reset player data
    ResetPlayerData(playerid);

    // Welcome message
    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));

    SendClientMessage(playerid, COLOR_GOLD, "================================================");
    SendClientMessage(playerid, COLOR_WHITE, "  Welcome to JORDAN_RP - Roleplay Server");
    SendClientMessage(playerid, COLOR_YELLOW, "  Use /help for commands list");
    SendClientMessage(playerid, COLOR_GOLD, "================================================");

    // Set default skin while loading
    SetPlayerSkin(playerid, 0);
    SetPlayerPos(playerid, 1958.3783, -1040.5793, 23.5260);
    TogglePlayerSpectating(playerid, 1);

    // Check if registered
    CheckPlayerAccount(playerid, name);

    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    if(PlayerData[playerid][pLogged]) {
        SavePlayerData(playerid);
    }

    // Remove vehicle if driving job vehicle
    if(PlayerData[playerid][pJob] != JOB_NONE && PlayerData[playerid][pVehicleID] != -1) {
        DestroyVehicle(PlayerData[playerid][pVehicleID]);
        PlayerData[playerid][pVehicleID] = -1;
    }

    DestroyPlayerHUD(playerid);
    ResetPlayerData(playerid);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(!PlayerData[playerid][pSpawned]) {
        ShowSpawnMenu(playerid);
        return 1;
    }

    SpawnPlayer_RP(playerid);
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    PlayerData[playerid][pDeaths]++;

    if(killerid != INVALID_PLAYER_ID && IsPlayerConnected(killerid)) {
        PlayerData[killerid][pKills]++;
        GivePlayerMoney(killerid, 500);
        SendClientMessage(killerid, COLOR_GREEN, "[+] You earned $500 for the kill.");
    }

    // Respawn timer - show death screen
    SetTimerEx("RespawnPlayer", 5000, false, "i", playerid);

    new msg[128];
    format(msg, sizeof(msg), "[Death] You died. Respawning in 5 seconds...");
    SendClientMessage(playerid, COLOR_RED, msg);

    // Drop weapons
    ResetPlayerWeapons(playerid);
    PlayerData[playerid][pHunger]  = 50;
    PlayerData[playerid][pThirst]  = 50;

    return 1;
}

forward RespawnPlayer(playerid);
public RespawnPlayer(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    SpawnPlayer(playerid);
    SpawnPlayer_RP(playerid);
    return 1;
}

// =============================================================================
// PLAYER DATA FUNCTIONS
// =============================================================================

stock ResetPlayerData(playerid)
{
    PlayerData[playerid][pID]           = -1;
    PlayerData[playerid][pSkin]         = 0;
    PlayerData[playerid][pLevel]        = 1;
    PlayerData[playerid][pExp]          = 0;
    PlayerData[playerid][pMoney]        = 0;
    PlayerData[playerid][pBank]         = 0;
    PlayerData[playerid][pAdminLevel]   = 0;
    PlayerData[playerid][pFaction]      = FACTION_NONE;
    PlayerData[playerid][pFactionRank]  = 0;
    PlayerData[playerid][pJob]          = JOB_NONE;
    PlayerData[playerid][pHunger]       = 100;
    PlayerData[playerid][pThirst]       = 100;
    PlayerData[playerid][pHealth]       = 100.0;
    PlayerData[playerid][pArmour]       = 0.0;
    PlayerData[playerid][pX]            = 1958.3783;
    PlayerData[playerid][pY]            = -1040.5793;
    PlayerData[playerid][pZ]            = 23.5260;
    PlayerData[playerid][pAngle]        = 270.0;
    PlayerData[playerid][pInterior]     = 0;
    PlayerData[playerid][pWorld]        = 0;
    PlayerData[playerid][pPlayTime]     = 0;
    PlayerData[playerid][pKills]        = 0;
    PlayerData[playerid][pDeaths]       = 0;
    PlayerData[playerid][pJailed]       = 0;
    PlayerData[playerid][pJailTime]     = 0;
    PlayerData[playerid][pWarns]        = 0;
    PlayerData[playerid][pMuted]        = 0;
    PlayerData[playerid][pLogged]       = false;
    PlayerData[playerid][pRegistered]   = false;
    PlayerData[playerid][pSpawned]      = false;
    PlayerData[playerid][pOnDuty]       = 0;
    PlayerData[playerid][pVehicleID]    = -1;
    PlayerData[playerid][pHouseID]      = -1;
    PlayerData[playerid][pBusinessID]   = -1;
    g_InMineCheckpoint[playerid]        = false;
    g_InFishCheckpoint[playerid]        = false;
    g_InTruckerCheckpoint[playerid]     = false;
    g_HasMinerLoad[playerid]            = false;
    g_HasTruckerLoad[playerid]          = false;
}

stock SpawnPlayer_RP(playerid)
{
    // Unjailed players go to saved position
    if(PlayerData[playerid][pJailed]) {
        SetPlayerPos(playerid, 264.4, 74.3, 1073.1); // Jail interior
        SetPlayerInterior(playerid, 6);
        SetPlayerVirtualWorld(playerid, playerid);
        return;
    }

    SetPlayerSkin(playerid, PlayerData[playerid][pSkin]);
    SetPlayerPos(playerid, PlayerData[playerid][pX], PlayerData[playerid][pY], PlayerData[playerid][pZ]);
    SetPlayerFacingAngle(playerid, PlayerData[playerid][pAngle]);
    SetPlayerInterior(playerid, PlayerData[playerid][pInterior]);
    SetPlayerVirtualWorld(playerid, PlayerData[playerid][pWorld]);
    SetPlayerHealth(playerid, PlayerData[playerid][pHealth]);
    SetPlayerArmour(playerid, PlayerData[playerid][pArmour]);
    GivePlayerMoney(playerid, PlayerData[playerid][pMoney]);
    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, PlayerData[playerid][pMoney]);

    // Faction skin override
    if(PlayerData[playerid][pFaction] != FACTION_NONE && PlayerData[playerid][pOnDuty]) {
        new rank = PlayerData[playerid][pFactionRank];
        new faction = PlayerData[playerid][pFaction];
        SetPlayerSkin(playerid, FactionData[faction][fSkin][rank < 5 ? rank : 4]);
    }

    CreatePlayerHUD(playerid);
    UpdateHUD(playerid);
}

// =============================================================================
// DIALOG HANDLING
// =============================================================================

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    switch(dialogid)
    {
        case DIALOG_LOGIN:
        {
            if(!response) {
                Kick(playerid);
                return 1;
            }
            if(strlen(inputtext) < 4 || strlen(inputtext) > 32) {
                ShowLoginDialog(playerid, "Password must be 4-32 characters!");
                return 1;
            }
            AttemptLogin(playerid, inputtext);
        }

        case DIALOG_REGISTER:
        {
            if(!response) {
                Kick(playerid);
                return 1;
            }
            if(strlen(inputtext) < 4 || strlen(inputtext) > 32) {
                ShowRegisterDialog(playerid, "Password must be 4-32 characters!");
                return 1;
            }
            RegisterPlayer(playerid, inputtext);
        }

        case DIALOG_SPAWN:
        {
            if(!response) return 1;
            PlayerData[playerid][pSpawned] = true;
            PlayerData[playerid][pX]     = g_SpawnPos[listitem][0];
            PlayerData[playerid][pY]     = g_SpawnPos[listitem][1];
            PlayerData[playerid][pZ]     = g_SpawnPos[listitem][2];
            PlayerData[playerid][pAngle] = g_SpawnPos[listitem][3];
            TogglePlayerSpectating(playerid, 0);
            SpawnPlayer(playerid);
        }

        case DIALOG_FACTION:
        {
            if(!response) return 1;
            HandleFactionDialog(playerid, listitem);
        }

        case DIALOG_JOB:
        {
            if(!response) return 1;
            HandleJobDialog(playerid, listitem);
        }

        case DIALOG_SHOP:
        {
            if(!response) return 1;
            HandleShopDialog(playerid, listitem);
        }
    }
    return 1;
}

// =============================================================================
// SHOW DIALOGS
// =============================================================================

stock ShowLoginDialog(playerid, const msg[] = "")
{
    new str[256];
    format(str, sizeof(str),
        "{FFFFFF}Welcome back to {FFD700}JORDAN_RP{FFFFFF}\n\n\
        {AAAAAA}Enter your password to login:\n\
        {FF4444}%s", msg);
    ShowPlayerDialog(playerid, DIALOG_LOGIN, DIALOG_STYLE_PASSWORD,
        "{FFD700}JORDAN_RP {FFFFFF}| Login", str, "Login", "Quit");
}

stock ShowRegisterDialog(playerid, const msg[] = "")
{
    new str[256];
    format(str, sizeof(str),
        "{FFFFFF}Welcome to {FFD700}JORDAN_RP{FFFFFF}\n\n\
        {AAAAAA}Create a password to register:\n\
        {FF4444}%s", msg);
    ShowPlayerDialog(playerid, DIALOG_REGISTER, DIALOG_STYLE_PASSWORD,
        "{FFD700}JORDAN_RP {FFFFFF}| Register", str, "Register", "Quit");
}

stock ShowSpawnMenu(playerid)
{
    new str[512];
    str = "{FFD700}Choose your spawn location:\n\n\
        {FFFFFF}Los Santos - Idlewood\n\
        San Fierro - Downtown\n\
        Los Santos - Airport\n\
        Santa Maria Beach";
    ShowPlayerDialog(playerid, DIALOG_SPAWN, DIALOG_STYLE_LIST,
        "{FFD700}JORDAN_RP {FFFFFF}| Choose Spawn", str, "Spawn", "");
}

// =============================================================================
// CHAT / TEXT PROCESSING
// =============================================================================

public OnPlayerText(playerid, text[])
{
    if(!PlayerData[playerid][pLogged]) return 0;
    if(PlayerData[playerid][pMuted]) {
        SendClientMessage(playerid, COLOR_RED, "[Server] You are muted.");
        return 0;
    }

    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));

    new msg[256];

    // Local IC chat (range 20 units)
    format(msg, sizeof(msg), "%s says: %s", name, text);

    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && IsPlayerInRangeOfPoint(i, 20.0,
            PlayerData[playerid][pX], PlayerData[playerid][pY], PlayerData[playerid][pZ])) {
            SendClientMessage(i, COLOR_WHITE, msg);
        }
    }
    return 0;
}

// =============================================================================
// RP COMMANDS - CHAT
// =============================================================================

CMD:me(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /me [action]");

    new name[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s %s", name, params);

    ProxMessage(20.0, playerid, msg, COLOR_PINK);
    return 1;
}

CMD:do(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /do [action]");

    new name[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "** %s (( %s ))", params, name);

    ProxMessage(20.0, playerid, msg, COLOR_LIGHTBLUE);
    return 1;
}

CMD:ame(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /ame [action]");

    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));

    new msg[256];
    format(msg, sizeof(msg), "* %s %s", name, params);
    SetPlayerChatBubble(playerid, msg, COLOR_PINK, 20.0, 8000);
    ProxMessage(20.0, playerid, msg, COLOR_PINK);
    return 1;
}

CMD:s(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /s [text]");

    new name[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "%s SHOUTS: %s!", name, params);
    ProxMessage(60.0, playerid, msg, COLOR_YELLOW);
    return 1;
}

CMD:w(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    new targetid, text[128];
    if(sscanf(params, "us[128]", targetid, text)) return SendClientMessage(playerid, COLOR_RED, "Usage: /w [playerid] [text]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));

    format(msg, sizeof(msg), "(( Whisper from %s: %s ))", name, text);
    SendClientMessage(targetid, COLOR_GREY, msg);
    format(msg, sizeof(msg), "(( Whisper to %s: %s ))", tname, text);
    SendClientMessage(playerid, COLOR_GREY, msg);
    return 1;
}

CMD:b(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /b [text]");

    new name[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "(( OOC | %s: %s ))", name, params);
    ProxMessage(20.0, playerid, msg, COLOR_GREY);
    return 1;
}

CMD:ooc(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /ooc [text]");
    if(PlayerData[playerid][pMuted]) return SendClientMessage(playerid, COLOR_RED, "You are muted.");

    new name[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "[OOC] %s: %s", name, params);
    SendClientMessageToAll(COLOR_GREY, msg);
    return 1;
}

CMD:pm(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    new targetid, text[128];
    if(sscanf(params, "us[128]", targetid, text)) return SendClientMessage(playerid, COLOR_RED, "Usage: /pm [playerid] [text]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));

    format(msg, sizeof(msg), "[PM] From %s: %s", name, text);
    SendClientMessage(targetid, COLOR_PURPLE, msg);
    format(msg, sizeof(msg), "[PM] To %s: %s", tname, text);
    SendClientMessage(playerid, COLOR_PURPLE, msg);
    return 1;
}

// =============================================================================
// GENERAL COMMANDS
// =============================================================================

CMD:help(playerid, params[])
{
    SendClientMessage(playerid, COLOR_GOLD, "===== JORDAN_RP Commands =====");
    SendClientMessage(playerid, COLOR_WHITE, "Chat: /me /do /s /w /b /ooc /pm");
    SendClientMessage(playerid, COLOR_WHITE, "Player: /stats /inventory /eat /drink /heal");
    SendClientMessage(playerid, COLOR_WHITE, "Jobs: /job /startjob /stopjob /deliver");
    SendClientMessage(playerid, COLOR_WHITE, "Faction: /faction /duty /fradio /arrest /cuff");
    SendClientMessage(playerid, COLOR_WHITE, "Vehicle: /getveh /lock /engine /park");
    SendClientMessage(playerid, COLOR_WHITE, "Other: /report /rules /skin /changename");
    return 1;
}

CMD:stats(playerid, params[])
{
    new targetid = playerid;
    if(!isnull(params)) sscanf(params, "u", targetid);
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new name[MAX_PLAYER_NAME], str[512];
    GetPlayerName(targetid, name, sizeof(name));

    format(str, sizeof(str),
        "=== Stats: %s ===\n\
        Level: %d | XP: %d\n\
        Money: $%d | Bank: $%d\n\
        Job: %s | Faction: %s\n\
        Kills: %d | Deaths: %d\n\
        Hunger: %d%% | Thirst: %d%%\n\
        Playtime: %d hours\n\
        Warns: %d",
        name,
        PlayerData[targetid][pLevel], PlayerData[targetid][pExp],
        PlayerData[targetid][pMoney], PlayerData[targetid][pBank],
        PlayerData[targetid][pJob] != JOB_NONE ? JobData[PlayerData[targetid][pJob]][jName] : "Unemployed",
        PlayerData[targetid][pFaction] != FACTION_NONE ? FactionData[PlayerData[targetid][pFaction]][fName] : "Civilian",
        PlayerData[targetid][pKills], PlayerData[targetid][pDeaths],
        PlayerData[targetid][pHunger], PlayerData[targetid][pThirst],
        PlayerData[targetid][pPlayTime] / 60,
        PlayerData[targetid][pWarns]
    );
    ShowPlayerDialog(playerid, -1, DIALOG_STYLE_MSGBOX, "Player Stats", str, "Close", "");
    return 1;
}

CMD:rules(playerid, params[])
{
    new str[] = "{FFD700}JORDAN_RP Rules:\n\n\
        {FFFFFF}1. No deathmatching (DM)\n\
        2. No vehicle deathmatch (VDM)\n\
        3. No metagaming (MG)\n\
        4. No powergaming (PG)\n\
        5. No OOC insults\n\
        6. Respect all players and admins\n\
        7. No hacking or cheating\n\
        8. Roleplay at all times\n\
        9. No advertising other servers\n\
        10. Follow admin instructions";
    ShowPlayerDialog(playerid, -1, DIALOG_STYLE_MSGBOX, "Server Rules", str, "I Agree", "");
    return 1;
}

CMD:skin(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    new skinid;
    if(sscanf(params, "i", skinid)) return SendClientMessage(playerid, COLOR_RED, "Usage: /skin [skinid]");
    if(skinid < 0 || skinid > 311) return SendClientMessage(playerid, COLOR_RED, "Invalid skin ID (0-311).");
    PlayerData[playerid][pSkin] = skinid;
    SetPlayerSkin(playerid, skinid);
    SendClientMessage(playerid, COLOR_GREEN, "Skin changed.");
    return 1;
}

CMD:setskin(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD) return SendClientMessage(playerid, COLOR_RED, "You are not authorized.");
    new targetid, skinid;
    if(sscanf(params, "ui", targetid, skinid)) return SendClientMessage(playerid, COLOR_RED, "Usage: /setskin [playerid] [skinid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    PlayerData[targetid][pSkin] = skinid;
    SetPlayerSkin(targetid, skinid);
    SendClientMessage(playerid, COLOR_GREEN, "Skin set.");
    return 1;
}

CMD:changename(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /changename [newname]");
    if(strlen(params) < 3 || strlen(params) > 24) return SendClientMessage(playerid, COLOR_RED, "Name must be 3-24 chars.");

    new result = SetPlayerName(playerid, params);
    if(result == 1) {
        SendClientMessage(playerid, COLOR_GREEN, "Name changed. Reconnect to save.");
    } else {
        SendClientMessage(playerid, COLOR_RED, "Name change failed (already taken or invalid).");
    }
    return 1;
}

CMD:report(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /report [text]");

    new name[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "[Report] %s: %s", name, params);

    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pAdminLevel] >= ADMIN_HELPER) {
            SendClientMessage(i, COLOR_RED, msg);
        }
    }
    SendClientMessage(playerid, COLOR_GREEN, "Report sent to online admins.");
    return 1;
}

CMD:eat(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pMoney] < 50) return SendClientMessage(playerid, COLOR_RED, "You need $50 to eat.");
    if(PlayerData[playerid][pHunger] >= 100) return SendClientMessage(playerid, COLOR_YELLOW, "You are not hungry.");

    GivePlayerMoney(playerid, -50);
    PlayerData[playerid][pMoney] -= 50;
    PlayerData[playerid][pHunger] = 100;
    SendClientMessage(playerid, COLOR_GREEN, "You ate some food. (-$50)");
    UpdateHUD(playerid);
    return 1;
}

CMD:drink(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pMoney] < 20) return SendClientMessage(playerid, COLOR_RED, "You need $20 to drink.");
    if(PlayerData[playerid][pThirst] >= 100) return SendClientMessage(playerid, COLOR_YELLOW, "You are not thirsty.");

    GivePlayerMoney(playerid, -20);
    PlayerData[playerid][pMoney] -= 20;
    PlayerData[playerid][pThirst] = 100;
    SendClientMessage(playerid, COLOR_GREEN, "You drank some water. (-$20)");
    UpdateHUD(playerid);
    return 1;
}

CMD:heal(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pFaction] != FACTION_EMS) {
        if(PlayerData[playerid][pMoney] < 500) return SendClientMessage(playerid, COLOR_RED, "You need $500 to heal.");
        GivePlayerMoney(playerid, -500);
        PlayerData[playerid][pMoney] -= 500;
    }
    SetPlayerHealth(playerid, 100.0);
    SendClientMessage(playerid, COLOR_GREEN, "You have been healed.");
    return 1;
}

CMD:bank(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(!IsPlayerInRangeOfPoint(playerid, 5.0, 2316.8, -14.9, 26.8)) // Bank location
        return SendClientMessage(playerid, COLOR_RED, "You must be at the bank.");

    new str[256];
    format(str, sizeof(str), "Account Balance: $%d\n\nDeposit:\nWithdraw:", PlayerData[playerid][pBank]);
    ShowPlayerDialog(playerid, DIALOG_SHOP, DIALOG_STYLE_MSGBOX, "Bank", str, "Close", "");
    return 1;
}

CMD:deposit(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(!IsPlayerInRangeOfPoint(playerid, 5.0, 2316.8, -14.9, 26.8))
        return SendClientMessage(playerid, COLOR_RED, "You must be at the bank.");
    new amount;
    if(sscanf(params, "i", amount) || amount <= 0) return SendClientMessage(playerid, COLOR_RED, "Usage: /deposit [amount]");
    if(PlayerData[playerid][pMoney] < amount) return SendClientMessage(playerid, COLOR_RED, "Not enough cash.");

    PlayerData[playerid][pMoney] -= amount;
    PlayerData[playerid][pBank] += amount;
    GivePlayerMoney(playerid, -amount);
    new msg[64];
    format(msg, sizeof(msg), "Deposited $%d. Bank: $%d", amount, PlayerData[playerid][pBank]);
    SendClientMessage(playerid, COLOR_GREEN, msg);
    return 1;
}

CMD:withdraw(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(!IsPlayerInRangeOfPoint(playerid, 5.0, 2316.8, -14.9, 26.8))
        return SendClientMessage(playerid, COLOR_RED, "You must be at the bank.");
    new amount;
    if(sscanf(params, "i", amount) || amount <= 0) return SendClientMessage(playerid, COLOR_RED, "Usage: /withdraw [amount]");
    if(PlayerData[playerid][pBank] < amount) return SendClientMessage(playerid, COLOR_RED, "Not enough in bank.");

    PlayerData[playerid][pBank] -= amount;
    PlayerData[playerid][pMoney] += amount;
    GivePlayerMoney(playerid, amount);
    new msg[64];
    format(msg, sizeof(msg), "Withdrew $%d. Bank: $%d", amount, PlayerData[playerid][pBank]);
    SendClientMessage(playerid, COLOR_GREEN, msg);
    return 1;
}

// =============================================================================
// VEHICLE COMMANDS
// =============================================================================

CMD:getveh(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_ADMIN) return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new model;
    if(sscanf(params, "i", model)) return SendClientMessage(playerid, COLOR_RED, "Usage: /getveh [model]");
    if(model < 400 || model > 611) return SendClientMessage(playerid, COLOR_RED, "Invalid vehicle model.");

    new Float:x, Float:y, Float:z, Float:angle;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, angle);
    new vid = CreateVehicle(model, x + 3.0, y, z, angle, -1, -1, -1);
    PutPlayerInVehicle(playerid, vid, 0);
    return 1;
}

CMD:lock(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    new vid = GetPlayerVehicleID(playerid);
    if(vid == 0) return SendClientMessage(playerid, COLOR_RED, "You are not in a vehicle.");

    new str[64];
    if(IsVehicleStreamedIn(vid, playerid)) {
        format(str, sizeof(str), "Vehicle %s.", GetVehicleLocked(vid) ? "unlocked" : "locked");
        // Toggle lock via model
        SendClientMessage(playerid, COLOR_GREEN, str);
        GameTextForPlayer(playerid, GetVehicleLocked(vid) ? "~g~Unlocked" : "~r~Locked", 2000, 3);
    }
    return 1;
}

CMD:engine(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    new vid = GetPlayerVehicleID(playerid);
    if(vid == 0) return SendClientMessage(playerid, COLOR_RED, "You are not in a vehicle.");
    if(GetPlayerVehicleSeat(playerid) != 0) return SendClientMessage(playerid, COLOR_RED, "You must be the driver.");

    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(vid, engine, lights, alarm, doors, bonnet, boot, objective);
    engine = !engine;
    SetVehicleParamsEx(vid, engine, lights, alarm, doors, bonnet, boot, objective);
    GameTextForPlayer(playerid, engine ? "~g~Engine ON" : "~r~Engine OFF", 2000, 3);
    return 1;
}

CMD:park(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD) return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new vid = GetPlayerVehicleID(playerid);
    if(vid == 0) return SendClientMessage(playerid, COLOR_RED, "You are not in a vehicle.");

    new Float:x, Float:y, Float:z, Float:angle;
    GetVehiclePos(vid, x, y, z);
    GetVehicleZAngle(vid, angle);
    SetVehiclePos(vid, x, y, z);
    SendClientMessage(playerid, COLOR_GREEN, "Vehicle parked.");
    return 1;
}

// =============================================================================
// FACTION COMMANDS
// =============================================================================

CMD:duty(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pFaction] == FACTION_NONE)
        return SendClientMessage(playerid, COLOR_RED, "You are not in a faction.");

    PlayerData[playerid][pOnDuty] = !PlayerData[playerid][pOnDuty];
    new faction = PlayerData[playerid][pFaction];
    new rank = PlayerData[playerid][pFactionRank];

    if(PlayerData[playerid][pOnDuty]) {
        SetPlayerSkin(playerid, FactionData[faction][fSkin][rank < 5 ? rank : 4]);
        SendClientMessage(playerid, COLOR_GREEN, "You are now ON duty.");
        GivePlayerWeapon(playerid, 24, 100); // Desert Eagle on duty
    } else {
        SetPlayerSkin(playerid, PlayerData[playerid][pSkin]);
        ResetPlayerWeapons(playerid);
        SendClientMessage(playerid, COLOR_RED, "You are now OFF duty.");
    }
    return 1;
}

CMD:fradio(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pFaction] == FACTION_NONE)
        return SendClientMessage(playerid, COLOR_RED, "You are not in a faction.");
    if(isnull(params)) return SendClientMessage(playerid, COLOR_RED, "Usage: /fradio [text]");

    new name[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    new faction = PlayerData[playerid][pFaction];
    format(msg, sizeof(msg), "[%s Radio] %s: %s", FactionData[faction][fName], name, params);

    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pFaction] == faction) {
            SendClientMessage(i, FactionData[faction][fColor], msg);
        }
    }
    return 1;
}

CMD:arrest(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pFaction] != FACTION_LSPD)
        return SendClientMessage(playerid, COLOR_RED, "Only LSPD can arrest.");
    if(!PlayerData[playerid][pOnDuty])
        return SendClientMessage(playerid, COLOR_RED, "You must be on duty.");

    new targetid, jailtime;
    if(sscanf(params, "ui", targetid, jailtime))
        return SendClientMessage(playerid, COLOR_RED, "Usage: /arrest [playerid] [minutes]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    if(!IsPlayerInRangeOfPoint(playerid, 5.0,
        GetPlayerPos(targetid, 0, 0, 0), GetPlayerPos(targetid, 0, 1, 0), GetPlayerPos(targetid, 0, 2, 0)))
        return SendClientMessage(playerid, COLOR_RED, "Player is too far away.");

    jailtime = clamp(jailtime, 1, 60);
    PlayerData[targetid][pJailed]   = 1;
    PlayerData[targetid][pJailTime] = jailtime * 60;
    ResetPlayerWeapons(targetid);
    SetPlayerPos(targetid, 264.4, 74.3, 1073.1);
    SetPlayerInterior(targetid, 6);
    SetPlayerVirtualWorld(targetid, targetid);

    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[256];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "[LSPD] %s arrested %s for %d minutes.", name, tname, jailtime);
    SendClientMessageToAll(COLOR_LSPD, msg);
    return 1;
}

CMD:unjail(playerid, params[])
{
    if(PlayerData[playerid][pAdminLevel] < ADMIN_MOD && PlayerData[playerid][pFaction] != FACTION_LSPD)
        return SendClientMessage(playerid, COLOR_RED, "Not authorized.");
    new targetid;
    if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, COLOR_RED, "Usage: /unjail [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    PlayerData[targetid][pJailed]   = 0;
    PlayerData[targetid][pJailTime] = 0;
    SetPlayerInterior(targetid, 0);
    SetPlayerVirtualWorld(targetid, 0);
    SetPlayerPos(targetid, 1550.0, -1675.0, 13.5);
    SendClientMessage(targetid, COLOR_GREEN, "You have been released from jail.");
    SendClientMessage(playerid, COLOR_GREEN, "Player released.");
    return 1;
}

CMD:cuff(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pFaction] != FACTION_LSPD)
        return SendClientMessage(playerid, COLOR_RED, "Only LSPD can cuff.");
    new targetid;
    if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, COLOR_RED, "Usage: /cuff [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    TogglePlayerControllable(targetid, 0);
    ApplyAnimation(targetid, "ped", "turn_180", 4.1, 0, 1, 1, 1, 1);
    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "* %s handcuffs %s.", name, tname);
    ProxMessage(20.0, playerid, msg, COLOR_PINK);
    SetTimerEx("UncuffPlayer", 30000, false, "i", targetid);
    return 1;
}

forward UncuffPlayer(targetid);
public UncuffPlayer(targetid)
{
    if(IsPlayerConnected(targetid)) {
        TogglePlayerControllable(targetid, 1);
        SendClientMessage(targetid, COLOR_YELLOW, "Handcuffs removed.");
    }
    return 1;
}

CMD:medic(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pFaction] != FACTION_EMS)
        return SendClientMessage(playerid, COLOR_RED, "Only EMS can use this.");
    new targetid;
    if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, COLOR_RED, "Usage: /medic [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    if(!IsPlayerInRangeOfPoint(playerid, 10.0,
        GetPlayerPos(targetid, 0, 0, 0), GetPlayerPos(targetid, 0, 1, 0), GetPlayerPos(targetid, 0, 2, 0)))
        return SendClientMessage(playerid, COLOR_RED, "Too far away.");

    SetPlayerHealth(targetid, 100.0);
    ApplyAnimation(playerid, "MEDIC", "CPR", 4.1, 0, 1, 1, 0, 0);
    new name[MAX_PLAYER_NAME], tname[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerName(targetid, tname, sizeof(tname));
    format(msg, sizeof(msg), "* %s revives %s.", name, tname);
    ProxMessage(20.0, playerid, msg, COLOR_EMS);
    SendClientMessage(targetid, COLOR_GREEN, "You have been revived by EMS.");
    return 1;
}

// =============================================================================
// JOB COMMANDS
// =============================================================================

CMD:job(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    new str[512];
    str = "{FFD700}Available Jobs:\n\n\
        {FFFFFF}Taxi Driver - Transport players for cash\n\
        Miner - Mine resources and sell them\n\
        Fisher - Catch fish and sell them\n\
        Trucker - Transport goods between cities\n\
        Mechanic - Repair vehicles for players";
    ShowPlayerDialog(playerid, DIALOG_JOB, DIALOG_STYLE_LIST, "Job Center", str, "Select", "Cancel");
    return 1;
}

CMD:startjob(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pJob] == JOB_NONE)
        return SendClientMessage(playerid, COLOR_RED, "You don't have a job. Use /job to get one.");

    switch(PlayerData[playerid][pJob]) {
        case JOB_TAXI:    StartTaxiJob(playerid);
        case JOB_MINER:   StartMinerJob(playerid);
        case JOB_FISHER:  StartFisherJob(playerid);
        case JOB_TRUCKER: StartTruckerJob(playerid);
        case JOB_MECHANIC: SendClientMessage(playerid, COLOR_GREEN, "Use /fixcar near a vehicle to repair it.");
    }
    return 1;
}

CMD:stopjob(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pJob] == JOB_NONE)
        return SendClientMessage(playerid, COLOR_RED, "You don't have a job.");

    PlayerData[playerid][pJob] = JOB_NONE;
    g_HasMinerLoad[playerid]   = false;
    g_HasTruckerLoad[playerid] = false;
    if(PlayerData[playerid][pVehicleID] != -1) {
        DestroyVehicle(PlayerData[playerid][pVehicleID]);
        PlayerData[playerid][pVehicleID] = -1;
    }
    ResetPlayerWeapons(playerid);
    SendClientMessage(playerid, COLOR_YELLOW, "You quit your job.");
    return 1;
}

CMD:fixcar(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pJob] != JOB_MECHANIC)
        return SendClientMessage(playerid, COLOR_RED, "You must be a mechanic.");
    new targetid;
    if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, COLOR_RED, "Usage: /fixcar [playerid]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");

    new vid = GetPlayerVehicleID(targetid);
    if(vid == 0) return SendClientMessage(playerid, COLOR_RED, "Target is not in a vehicle.");
    if(!IsPlayerInRangeOfPoint(playerid, 10.0,
        GetPlayerPos(targetid, 0, 0, 0), GetPlayerPos(targetid, 0, 1, 0), GetPlayerPos(targetid, 0, 2, 0)))
        return SendClientMessage(playerid, COLOR_RED, "Too far away.");

    RepairVehicle(vid);
    GivePlayerMoney(playerid, 300);
    PlayerData[playerid][pMoney] += 300;
    new name[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s repairs the vehicle.", name);
    ProxMessage(15.0, playerid, msg, COLOR_YELLOW);
    SendClientMessage(playerid, COLOR_GREEN, "Vehicle repaired! (+$300)");
    return 1;
}

// =============================================================================
// TAXI JOB
// =============================================================================

stock StartTaxiJob(playerid)
{
    new Float:x, Float:y, Float:z, Float:angle;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, angle);
    new vid = CreateVehicle(420, x + 3.0, y, z, angle, 6, 1, 60000); // Taxi
    PlayerData[playerid][pVehicleID] = vid;
    PutPlayerInVehicle(playerid, vid, 0);
    SetPlayerColor(playerid, COLOR_TAXI);
    SendClientMessage(playerid, COLOR_TAXI, "[Taxi] You are now a taxi driver! Use /pickuptaxi to pick up passengers.");
    SendClientMessage(playerid, COLOR_YELLOW, "[Taxi] Passengers will request rides via /calltaxi");
}

CMD:calltaxi(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    new name[MAX_PLAYER_NAME], msg[128];
    GetPlayerName(playerid, name, sizeof(name));
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    format(msg, sizeof(msg), "[Taxi] %s needs a ride at %.0f, %.0f, %.0f", name, x, y, z);

    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pJob] == JOB_TAXI) {
            SendClientMessage(i, COLOR_TAXI, msg);
        }
    }
    SendClientMessage(playerid, COLOR_GREEN, "Taxi request sent!");
    return 1;
}

CMD:taxipay(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pJob] != JOB_TAXI) return SendClientMessage(playerid, COLOR_RED, "You are not a taxi driver.");
    new targetid, amount;
    if(sscanf(params, "ui", targetid, amount)) return SendClientMessage(playerid, COLOR_RED, "Usage: /taxipay [playerid] [amount]");
    if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_RED, "Player not found.");
    if(amount < 50 || amount > 5000) return SendClientMessage(playerid, COLOR_RED, "Amount must be $50-$5000.");
    if(PlayerData[targetid][pMoney] < amount) return SendClientMessage(playerid, COLOR_RED, "Passenger has no money.");

    GivePlayerMoney(targetid, -amount);
    GivePlayerMoney(playerid, amount);
    PlayerData[targetid][pMoney] -= amount;
    PlayerData[playerid][pMoney] += amount;
    GivePlayerExp(playerid, 10);
    new msg[128];
    format(msg, sizeof(msg), "Passenger paid $%d for the ride.", amount);
    SendClientMessage(playerid, COLOR_GREEN, msg);
    format(msg, sizeof(msg), "You paid $%d for the taxi ride.", amount);
    SendClientMessage(targetid, COLOR_YELLOW, msg);
    return 1;
}

// =============================================================================
// MINER JOB
// =============================================================================

stock StartMinerJob(playerid)
{
    new Float:x, Float:y, Float:z, Float:angle;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, angle);
    new vid = CreateVehicle(455, x + 3.0, y, z, angle, 1, 1, 60000); // Dumper
    PlayerData[playerid][pVehicleID] = vid;
    PutPlayerInVehicle(playerid, vid, 0);
    GivePlayerWeapon(playerid, 9, 1); // Shovel
    SetPlayerCheckpoint(playerid, 1677.9, 419.6, 7.7, 5.0); // Mine zone
    SendClientMessage(playerid, COLOR_YELLOW, "[Miner] Drive to the yellow checkpoint to mine!");
}

// =============================================================================
// FISHER JOB
// =============================================================================

stock StartFisherJob(playerid)
{
    SetPlayerCheckpoint(playerid, -2232.0, -214.6, 35.3, 5.0); // Fishing spot
    GivePlayerWeapon(playerid, 6, 1); // Shovel as fishing rod
    SendClientMessage(playerid, COLOR_LIGHTBLUE, "[Fisher] Go to the checkpoint to start fishing!");
}

// =============================================================================
// TRUCKER JOB
// =============================================================================

stock StartTruckerJob(playerid)
{
    new Float:x, Float:y, Float:z, Float:angle;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, angle);
    new vid = CreateVehicle(403, x + 3.0, y, z, angle, 1, 1, 60000); // Linerunner
    PlayerData[playerid][pVehicleID] = vid;
    PutPlayerInVehicle(playerid, vid, 0);
    SetPlayerCheckpoint(playerid, -1980.0, 143.0, 28.6, 10.0); // Pickup
    g_TruckerPayment[playerid] = 2000 + random(1000);
    SendClientMessage(playerid, COLOR_ORANGE, "[Trucker] Pick up cargo at the checkpoint!");
}

// =============================================================================
// CHECKPOINT HANDLING
// =============================================================================

public OnPlayerEnterCheckpoint(playerid)
{
    if(!PlayerData[playerid][pLogged]) return 1;

    switch(PlayerData[playerid][pJob]) {
        case JOB_MINER: {
            if(!g_HasMinerLoad[playerid]) {
                g_HasMinerLoad[playerid] = true;
                SetPlayerCheckpoint(playerid, 1109.0, -1709.0, 23.9, 5.0); // Sell point
                ApplyAnimation(playerid, "DIGGING", "DIGGING_IDLE", 4.0, 1, 0, 0, 0, 3000);
                SendClientMessage(playerid, COLOR_YELLOW, "[Miner] Mining... Go sell your ore!");
                GivePlayerExp(playerid, 5);
            } else {
                new pay = 500 + (PlayerData[playerid][pLevel] * 50);
                GivePlayerMoney(playerid, pay);
                PlayerData[playerid][pMoney] += pay;
                g_HasMinerLoad[playerid] = false;
                SetPlayerCheckpoint(playerid, 1677.9, 419.6, 7.7, 5.0);
                new msg[64];
                format(msg, sizeof(msg), "[Miner] Ore sold! +$%d", pay);
                SendClientMessage(playerid, COLOR_GREEN, msg);
                GivePlayerExp(playerid, 15);
            }
        }
        case JOB_FISHER: {
            new pay = 300 + random(200) + (PlayerData[playerid][pLevel] * 20);
            GivePlayerMoney(playerid, pay);
            PlayerData[playerid][pMoney] += pay;
            ApplyAnimation(playerid, "SWORD", "swim_wading", 4.0, 1, 0, 0, 0, 3000);
            new msg[64];
            format(msg, sizeof(msg), "[Fisher] You caught a fish! +$%d", pay);
            SendClientMessage(playerid, COLOR_LIGHTBLUE, msg);
            GivePlayerExp(playerid, 10);
        }
        case JOB_TRUCKER: {
            if(!g_HasTruckerLoad[playerid]) {
                g_HasTruckerLoad[playerid] = true;
                SetPlayerCheckpoint(playerid, 1627.7, -1692.8, 22.7, 10.0); // Delivery
                SendClientMessage(playerid, COLOR_ORANGE, "[Trucker] Cargo loaded! Deliver to marked location.");
            } else {
                GivePlayerMoney(playerid, g_TruckerPayment[playerid]);
                PlayerData[playerid][pMoney] += g_TruckerPayment[playerid];
                g_HasTruckerLoad[playerid] = false;
                new msg[64];
                format(msg, sizeof(msg), "[Trucker] Delivered! +$%d", g_TruckerPayment[playerid]);
                SendClientMessage(playerid, COLOR_GREEN, msg);
                GivePlayerExp(playerid, 20);
                // New run
                SetPlayerCheckpoint(playerid, -1980.0, 143.0, 28.6, 10.0);
                g_TruckerPayment[playerid] = 2000 + random(1000);
            }
        }
    }
    DisablePlayerCheckpoint(playerid);
    return 1;
}

// =============================================================================
// EXP / LEVEL SYSTEM
// =============================================================================

stock GivePlayerExp(playerid, amount)
{
    PlayerData[playerid][pExp] += amount;
    new needed = PlayerData[playerid][pLevel] * 500;
    if(PlayerData[playerid][pExp] >= needed) {
        PlayerData[playerid][pExp] -= needed;
        PlayerData[playerid][pLevel]++;
        new msg[128];
        format(msg, sizeof(msg), "~g~Level Up! ~w~Level %d", PlayerData[playerid][pLevel]);
        GameTextForPlayer(playerid, msg, 4000, 3);
        GivePlayerMoney(playerid, 1000);
        PlayerData[playerid][pMoney] += 1000;
        SendClientMessage(playerid, COLOR_GOLD, "[Level Up] Congratulations! You leveled up! +$1000 bonus.");
    }
    UpdateHUD(playerid);
}

// =============================================================================
// PROXIMITY MESSAGE
// =============================================================================

stock ProxMessage(Float:range, playerid, const msg[], color)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && IsPlayerInRangeOfPoint(i, range, x, y, z)) {
            SendClientMessage(i, color, msg);
        }
    }
}

// =============================================================================
// HUNGER & THIRST TIMERS
// =============================================================================

public HungerTimer()
{
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(!IsPlayerConnected(i) || !PlayerData[i][pLogged]) continue;
        if(PlayerData[i][pHunger] > 0) {
            PlayerData[i][pHunger] -= 2;
            if(PlayerData[i][pHunger] <= 0) {
                PlayerData[i][pHunger] = 0;
                SendClientMessage(i, COLOR_RED, "[Warning] You are starving! Use /eat to buy food.");
                new Float:hp;
                GetPlayerHealth(i, hp);
                if(hp > 5.0) SetPlayerHealth(i, hp - 5.0);
            }
        }
        UpdateHUD(i);
    }
    return 1;
}

public ThirstTimer()
{
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(!IsPlayerConnected(i) || !PlayerData[i][pLogged]) continue;
        if(PlayerData[i][pThirst] > 0) {
            PlayerData[i][pThirst] -= 3;
            if(PlayerData[i][pThirst] <= 0) {
                PlayerData[i][pThirst] = 0;
                SendClientMessage(i, COLOR_BLUE, "[Warning] You are dehydrated! Use /drink.");
                new Float:hp;
                GetPlayerHealth(i, hp);
                if(hp > 5.0) SetPlayerHealth(i, hp - 3.0);
            }
        }
    }
    return 1;
}

public AutoSaveTimer()
{
    new saved = 0;
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pLogged]) {
            GetPlayerPos(i, PlayerData[i][pX], PlayerData[i][pY], PlayerData[i][pZ]);
            GetPlayerFacingAngle(i, PlayerData[i][pAngle]);
            GetPlayerHealth(i, PlayerData[i][pHealth]);
            GetPlayerArmour(i, PlayerData[i][pArmour]);
            PlayerData[i][pMoney] = GetPlayerMoney(i);
            PlayerData[i][pPlayTime]++;
            SavePlayerData(i);
            saved++;
        }
    }
    new msg[64];
    format(msg, sizeof(msg), "[AutoSave] Saved %d players.", saved);
    print(msg);
    return 1;
}

public SalaryTimer()
{
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(!IsPlayerConnected(i) || !PlayerData[i][pLogged]) continue;
        new salary = 0;
        if(PlayerData[i][pFaction] != FACTION_NONE && PlayerData[i][pOnDuty]) {
            salary = FactionData[PlayerData[i][pFaction]][fSalary];
        }
        if(salary > 0) {
            GivePlayerMoney(i, salary);
            PlayerData[i][pMoney] += salary;
            new msg[64];
            format(msg, sizeof(msg), "[Salary] You received your salary: $%d", salary);
            SendClientMessage(i, COLOR_GOLD, msg);
        }
    }
    return 1;
}

// =============================================================================
// HELPER
// =============================================================================

stock GetVehicleLocked(vehicleid)
{
    new engine, lights, alarm, doors, bonnet, boot, objective;
    GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
    return doors;
}

stock bool:GetPlayerPos(playerid, Float:x, Float:y, Float:z)
{
    return GetPlayerPos(playerid, x, y, z);
}

// =============================================================================
// KEY PRESS (SPRINT / DUCK for RP)
// =============================================================================

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if(!PlayerData[playerid][pLogged]) return 1;

    // Toggle phone (NUM9)
    if(newkeys & KEY_SECONDARY_ATTACK) {
        // Handle secondary action
    }
    return 1;
}

// =============================================================================
// STREAMER CALLBACKS
// =============================================================================

public OnPlayerPickUpPickup(playerid, pickupid)
{
    if(!PlayerData[playerid][pLogged]) return 1;

    if(pickupid == g_MinerPickup) {
        SendClientMessage(playerid, COLOR_YELLOW, "[Miner] Type /job to become a miner!");
    } else if(pickupid == g_FisherPickup) {
        SendClientMessage(playerid, COLOR_LIGHTBLUE, "[Fisher] Type /job to become a fisher!");
    } else if(pickupid == g_TruckerPickup) {
        SendClientMessage(playerid, COLOR_ORANGE, "[Trucker] Type /job to become a trucker!");
    } else if(pickupid == g_TaxiPickup) {
        SendClientMessage(playerid, COLOR_TAXI, "[Taxi] Type /job to become a taxi driver!");
    } else if(pickupid == g_MechanicPickup) {
        SendClientMessage(playerid, COLOR_GREY, "[Mechanic] Type /job to become a mechanic!");
    }
    return 1;
}

// =============================================================================
// VEHICLE DAMAGE
// =============================================================================

public OnVehicleDeath(vehicleid, killerid)
{
    for(new i = 0; i < MAX_PLAYERS; i++) {
        if(IsPlayerConnected(i) && PlayerData[i][pVehicleID] == vehicleid) {
            PlayerData[i][pVehicleID] = -1;
            SendClientMessage(i, COLOR_RED, "[Job] Your work vehicle was destroyed.");
        }
    }
    return 1;
}

public OnVehicleMod(playerid, vehicleid, componentid) { return 1; }
public OnVehiclePaintjob(playerid, vehicleid, paintjobid) { return 1; }
public OnVehicleRespray(playerid, vehicleid, color1, color2) { return 1; }
