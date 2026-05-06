// =============================================================================
//  JORDAN_RP - Hunger & Thirst Module (stubs - logic in main file)
// =============================================================================
// Hunger and thirst timers are defined in the main gamemode file.
// This module is reserved for future food shop dialogs and item expansions.

stock HandleShopDialog(playerid, listitem)
{
    switch(listitem) {
        case 0: { // Food
            if(PlayerData[playerid][pMoney] < 50) {
                SendClientMessage(playerid, COLOR_RED, "You need $50.");
                return;
            }
            GivePlayerMoney(playerid, -50);
            PlayerData[playerid][pMoney] -= 50;
            PlayerData[playerid][pHunger] = 100;
            SendClientMessage(playerid, COLOR_GREEN, "Ate food. (-$50)");
            UpdateHUD(playerid);
        }
        case 1: { // Water
            if(PlayerData[playerid][pMoney] < 20) {
                SendClientMessage(playerid, COLOR_RED, "You need $20.");
                return;
            }
            GivePlayerMoney(playerid, -20);
            PlayerData[playerid][pMoney] -= 20;
            PlayerData[playerid][pThirst] = 100;
            SendClientMessage(playerid, COLOR_GREEN, "Drank water. (-$20)");
            UpdateHUD(playerid);
        }
    }
}
