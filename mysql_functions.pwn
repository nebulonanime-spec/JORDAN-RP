// =============================================================================
//  JORDAN_RP - MySQL Functions Module
// =============================================================================

stock CreateMySQLTables()
{
    // Players table
    mysql_tquery(g_SQL,
        "CREATE TABLE IF NOT EXISTS `players` ( \
        `id` INT AUTO_INCREMENT PRIMARY KEY, \
        `name` VARCHAR(24) NOT NULL UNIQUE, \
        `password` VARCHAR(65) NOT NULL, \
        `email` VARCHAR(64) DEFAULT '', \
        `skin` INT DEFAULT 0, \
        `level` INT DEFAULT 1, \
        `exp` INT DEFAULT 0, \
        `money` INT DEFAULT 5000, \
        `bank` INT DEFAULT 0, \
        `admin_level` INT DEFAULT 0, \
        `faction` INT DEFAULT 0, \
        `faction_rank` INT DEFAULT 0, \
        `job` INT DEFAULT 0, \
        `hunger` INT DEFAULT 100, \
        `thirst` INT DEFAULT 100, \
        `health` FLOAT DEFAULT 100.0, \
        `armour` FLOAT DEFAULT 0.0, \
        `pos_x` FLOAT DEFAULT 1958.38, \
        `pos_y` FLOAT DEFAULT -1040.58, \
        `pos_z` FLOAT DEFAULT 23.53, \
        `pos_angle` FLOAT DEFAULT 270.0, \
        `interior` INT DEFAULT 0, \
        `world` INT DEFAULT 0, \
        `playtime` INT DEFAULT 0, \
        `kills` INT DEFAULT 0, \
        `deaths` INT DEFAULT 0, \
        `phone` INT DEFAULT 0, \
        `jailed` INT DEFAULT 0, \
        `jail_time` INT DEFAULT 0, \
        `warns` INT DEFAULT 0, \
        `muted` INT DEFAULT 0, \
        `reg_date` DATETIME DEFAULT CURRENT_TIMESTAMP \
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8",
        "", "OnTableCreated", 0
    );

    // Factions table
    mysql_tquery(g_SQL,
        "CREATE TABLE IF NOT EXISTS `factions` ( \
        `id` INT PRIMARY KEY, \
        `name` VARCHAR(32), \
        `color` INT, \
        `salary` INT DEFAULT 500 \
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8",
        "", "OnTableCreated", 0
    );

    print("[MySQL] Tables created/verified.");
}

forward OnTableCreated();
public OnTableCreated() { return 1; }

// --- Check if player is registered ---
stock CheckPlayerAccount(playerid, const name[])
{
    new query[256];
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT `id`, `password` FROM `players` WHERE `name` = '%e' LIMIT 1", name);
    mysql_tquery(g_SQL, query, "OnAccountCheck", "i", playerid);
}

forward OnAccountCheck(playerid);
public OnAccountCheck(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;

    new rows = cache_num_rows();
    if(rows > 0) {
        PlayerData[playerid][pRegistered] = true;
        cache_get_value_name(0, "id", PlayerData[playerid][pID]);
        cache_get_value_name(0, "password", PlayerData[playerid][pPassword]);
        ShowLoginDialog(playerid);
    } else {
        PlayerData[playerid][pRegistered] = false;
        ShowRegisterDialog(playerid);
    }
    return 1;
}

// --- Register ---
stock RegisterPlayer(playerid, const password[])
{
    new name[MAX_PLAYER_NAME], query[512], hash[65];
    GetPlayerName(playerid, name, sizeof(name));

    // SHA256 hash password
    SHA256_PassHash(password, "JORDAN_RP_SALT_2024", hash, sizeof(hash));

    mysql_format(g_SQL, query, sizeof(query),
        "INSERT INTO `players` (`name`, `password`, `money`) VALUES ('%e', '%e', 5000)", name, hash);
    mysql_tquery(g_SQL, query, "OnPlayerRegistered", "i", playerid);
}

forward OnPlayerRegistered(playerid);
public OnPlayerRegistered(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;

    PlayerData[playerid][pID]         = cache_insert_id();
    PlayerData[playerid][pRegistered] = true;
    PlayerData[playerid][pMoney]      = 5000;

    LoadPlayerData(playerid);

    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));
    new msg[128];
    format(msg, sizeof(msg), "[Server] Welcome %s! Account created. Starting money: $5000", name);
    SendClientMessage(playerid, COLOR_GREEN, msg);
    ShowSpawnMenu(playerid);
    return 1;
}

// --- Login ---
stock AttemptLogin(playerid, const password[])
{
    new hash[65];
    SHA256_PassHash(password, "JORDAN_RP_SALT_2024", hash, sizeof(hash));

    if(strcmp(hash, PlayerData[playerid][pPassword]) == 0) {
        LoadPlayerData(playerid);
    } else {
        ShowLoginDialog(playerid, "Wrong password! Try again.");
    }
}

// --- Load player data ---
stock LoadPlayerData(playerid)
{
    new name[MAX_PLAYER_NAME], query[256];
    GetPlayerName(playerid, name, sizeof(name));
    mysql_format(g_SQL, query, sizeof(query),
        "SELECT * FROM `players` WHERE `name` = '%e' LIMIT 1", name);
    mysql_tquery(g_SQL, query, "OnPlayerDataLoaded", "i", playerid);
}

forward OnPlayerDataLoaded(playerid);
public OnPlayerDataLoaded(playerid)
{
    if(!IsPlayerConnected(playerid)) return 1;
    if(cache_num_rows() == 0) return 1;

    cache_get_value_name_int(0,   "id",           PlayerData[playerid][pID]);
    cache_get_value_name_int(0,   "skin",         PlayerData[playerid][pSkin]);
    cache_get_value_name_int(0,   "level",        PlayerData[playerid][pLevel]);
    cache_get_value_name_int(0,   "exp",          PlayerData[playerid][pExp]);
    cache_get_value_name_int(0,   "money",        PlayerData[playerid][pMoney]);
    cache_get_value_name_int(0,   "bank",         PlayerData[playerid][pBank]);
    cache_get_value_name_int(0,   "admin_level",  PlayerData[playerid][pAdminLevel]);
    cache_get_value_name_int(0,   "faction",      PlayerData[playerid][pFaction]);
    cache_get_value_name_int(0,   "faction_rank", PlayerData[playerid][pFactionRank]);
    cache_get_value_name_int(0,   "job",          PlayerData[playerid][pJob]);
    cache_get_value_name_int(0,   "hunger",       PlayerData[playerid][pHunger]);
    cache_get_value_name_int(0,   "thirst",       PlayerData[playerid][pThirst]);
    cache_get_value_name_float(0, "health",       PlayerData[playerid][pHealth]);
    cache_get_value_name_float(0, "armour",       PlayerData[playerid][pArmour]);
    cache_get_value_name_float(0, "pos_x",        PlayerData[playerid][pX]);
    cache_get_value_name_float(0, "pos_y",        PlayerData[playerid][pY]);
    cache_get_value_name_float(0, "pos_z",        PlayerData[playerid][pZ]);
    cache_get_value_name_float(0, "pos_angle",    PlayerData[playerid][pAngle]);
    cache_get_value_name_int(0,   "interior",     PlayerData[playerid][pInterior]);
    cache_get_value_name_int(0,   "world",        PlayerData[playerid][pWorld]);
    cache_get_value_name_int(0,   "playtime",     PlayerData[playerid][pPlayTime]);
    cache_get_value_name_int(0,   "kills",        PlayerData[playerid][pKills]);
    cache_get_value_name_int(0,   "deaths",       PlayerData[playerid][pDeaths]);
    cache_get_value_name_int(0,   "jailed",       PlayerData[playerid][pJailed]);
    cache_get_value_name_int(0,   "jail_time",    PlayerData[playerid][pJailTime]);
    cache_get_value_name_int(0,   "warns",        PlayerData[playerid][pWarns]);
    cache_get_value_name_int(0,   "muted",        PlayerData[playerid][pMuted]);

    PlayerData[playerid][pLogged] = true;
    TogglePlayerSpectating(playerid, 0);

    if(!PlayerData[playerid][pSpawned]) {
        ShowSpawnMenu(playerid);
    } else {
        SpawnPlayer(playerid);
    }

    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));
    new msg[128];
    format(msg, sizeof(msg), "[Server] Welcome back, %s! You are level %d.",
        name, PlayerData[playerid][pLevel]);
    SendClientMessage(playerid, COLOR_GREEN, msg);
    return 1;
}

// --- Save player data ---
stock SavePlayerData(playerid)
{
    if(!PlayerData[playerid][pLogged]) return;

    new name[MAX_PLAYER_NAME], query[1024];
    GetPlayerName(playerid, name, sizeof(name));

    GetPlayerPos(playerid, PlayerData[playerid][pX], PlayerData[playerid][pY], PlayerData[playerid][pZ]);
    GetPlayerFacingAngle(playerid, PlayerData[playerid][pAngle]);
    GetPlayerHealth(playerid, PlayerData[playerid][pHealth]);
    GetPlayerArmour(playerid, PlayerData[playerid][pArmour]);
    PlayerData[playerid][pMoney] = GetPlayerMoney(playerid);

    mysql_format(g_SQL, query, sizeof(query),
        "UPDATE `players` SET \
        `skin`=%d, `level`=%d, `exp`=%d, `money`=%d, `bank`=%d, \
        `admin_level`=%d, `faction`=%d, `faction_rank`=%d, `job`=%d, \
        `hunger`=%d, `thirst`=%d, `health`=%f, `armour`=%f, \
        `pos_x`=%f, `pos_y`=%f, `pos_z`=%f, `pos_angle`=%f, \
        `interior`=%d, `world`=%d, `playtime`=%d, `kills`=%d, `deaths`=%d, \
        `jailed`=%d, `jail_time`=%d, `warns`=%d, `muted`=%d \
        WHERE `name`='%e'",
        PlayerData[playerid][pSkin], PlayerData[playerid][pLevel], PlayerData[playerid][pExp],
        PlayerData[playerid][pMoney], PlayerData[playerid][pBank],
        PlayerData[playerid][pAdminLevel], PlayerData[playerid][pFaction],
        PlayerData[playerid][pFactionRank], PlayerData[playerid][pJob],
        PlayerData[playerid][pHunger], PlayerData[playerid][pThirst],
        PlayerData[playerid][pHealth], PlayerData[playerid][pArmour],
        PlayerData[playerid][pX], PlayerData[playerid][pY],
        PlayerData[playerid][pZ], PlayerData[playerid][pAngle],
        PlayerData[playerid][pInterior], PlayerData[playerid][pWorld],
        PlayerData[playerid][pPlayTime], PlayerData[playerid][pKills],
        PlayerData[playerid][pDeaths], PlayerData[playerid][pJailed],
        PlayerData[playerid][pJailTime], PlayerData[playerid][pWarns],
        PlayerData[playerid][pMuted], name
    );
    mysql_tquery(g_SQL, query, "", "");
}
