// =============================================================================
//  JORDAN_RP - Job System Module
// =============================================================================

stock InitJobs()
{
    // JOB_NONE (0) - skip

    JobData[JOB_TAXI][jName]        = "Taxi Driver";
    JobData[JOB_TAXI][jPayPerTask]  = 200;
    JobData[JOB_TAXI][jSpawnX]      = 1958.3;
    JobData[JOB_TAXI][jSpawnY]      = -1040.5;
    JobData[JOB_TAXI][jSpawnZ]      = 23.5;
    JobData[JOB_TAXI][jVehicleModel]= 420;
    JobData[JOB_TAXI][jUniform]     = 50;

    JobData[JOB_MINER][jName]        = "Miner";
    JobData[JOB_MINER][jPayPerTask]  = 500;
    JobData[JOB_MINER][jSpawnX]      = 1677.9;
    JobData[JOB_MINER][jSpawnY]      = 419.6;
    JobData[JOB_MINER][jSpawnZ]      = 7.7;
    JobData[JOB_MINER][jVehicleModel]= 455;
    JobData[JOB_MINER][jUniform]     = 163;

    JobData[JOB_FISHER][jName]        = "Fisher";
    JobData[JOB_FISHER][jPayPerTask]  = 350;
    JobData[JOB_FISHER][jSpawnX]      = -2232.0;
    JobData[JOB_FISHER][jSpawnY]      = -214.6;
    JobData[JOB_FISHER][jSpawnZ]      = 35.3;
    JobData[JOB_FISHER][jVehicleModel]= 0;
    JobData[JOB_FISHER][jUniform]     = 80;

    JobData[JOB_TRUCKER][jName]        = "Trucker";
    JobData[JOB_TRUCKER][jPayPerTask]  = 2500;
    JobData[JOB_TRUCKER][jSpawnX]      = -1980.0;
    JobData[JOB_TRUCKER][jSpawnY]      = 143.0;
    JobData[JOB_TRUCKER][jSpawnZ]      = 28.6;
    JobData[JOB_TRUCKER][jVehicleModel]= 403;
    JobData[JOB_TRUCKER][jUniform]     = 258;

    JobData[JOB_MECHANIC][jName]        = "Mechanic";
    JobData[JOB_MECHANIC][jPayPerTask]  = 300;
    JobData[JOB_MECHANIC][jSpawnX]      = -1984.0;
    JobData[JOB_MECHANIC][jSpawnY]      = -57.0;
    JobData[JOB_MECHANIC][jSpawnZ]      = 45.4;
    JobData[JOB_MECHANIC][jVehicleModel]= 0;
    JobData[JOB_MECHANIC][jUniform]     = 167;

    print("[Jobs] All jobs initialized.");
}

stock HandleJobDialog(playerid, listitem)
{
    if(PlayerData[playerid][pJob] != JOB_NONE) {
        SendClientMessage(playerid, COLOR_RED, "Quit your current job first with /stopjob.");
        return;
    }

    new jobid = listitem + 1; // listitem 0 = JOB_TAXI
    if(jobid <= JOB_NONE || jobid >= MAX_JOBS) return;

    PlayerData[playerid][pJob] = jobid;
    SetPlayerSkin(playerid, JobData[jobid][jUniform]);

    new msg[128];
    format(msg, sizeof(msg), "[Job] You are now a %s! Use /startjob to begin.", JobData[jobid][jName]);
    SendClientMessage(playerid, COLOR_GREEN, msg);
    UpdateHUD(playerid);
}

// --- Deliver command for trucker ---
CMD:deliver(playerid, params[])
{
    if(!PlayerData[playerid][pLogged]) return 1;
    if(PlayerData[playerid][pJob] != JOB_TRUCKER)
        return SendClientMessage(playerid, COLOR_RED, "You are not a trucker.");
    if(!g_HasTruckerLoad[playerid])
        return SendClientMessage(playerid, COLOR_RED, "You have no cargo. Go to the pickup checkpoint.");
    SendClientMessage(playerid, COLOR_ORANGE, "[Trucker] Drive to the delivery checkpoint.");
    return 1;
}
