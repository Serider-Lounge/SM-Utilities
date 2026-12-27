#include <sourcemod>
#include <multicolors>

#define PLUGIN_PREFIX "[\x03SM Utilities\x01]"

public Plugin myinfo = 
{
    name = "SM Utilities | Friendly-Fire Manager",
    author = "Heapons",
    description = "Tools and utilities for Team Fortress 2 Classified",
    version = "26w53a",
    url = "https://github.com/Heapons/SM-Utilities"
};

enum
{
    mp_friendlyfire,

    endround,

    MAX_CONVARS
}

ConVar g_ConVars[MAX_CONVARS];
bool g_FriendlyFire;

public void OnPluginStart()
{
    LoadTranslations("basetriggers.phrases");

    g_ConVars[mp_friendlyfire] = FindConVar("mp_friendlyfire");
    g_ConVars[mp_friendlyfire].AddChangeHook(OnConVarChanged);

    g_ConVars[endround] = CreateConVar("sm_friendlyfire_endround", "1", "Enable friendly-fire at the end of rounds.", _, true, 0.0, true, 1.0);

    AutoExecConfig(true, "friendlyfire_manager");

    if (HookEventEx("teamplay_round_start", Event_RoundStart))
    {
        HookEvent("teamplay_round_win", Event_RoundEnd);
        HookEvent("arena_win_panel", Event_RoundEnd);
    }
    else
    {
        HookEvent("round_start", Event_RoundStart);
        HookEvent("round_end", Event_RoundEnd);
    }
}

public void OnConfigsExecuted()
{
    if (g_ConVars[endround].BoolValue)
        g_FriendlyFire = g_ConVars[mp_friendlyfire].BoolValue;
}

public void OnConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    CPrintToChatAll("\x04%t", g_ConVars[mp_friendlyfire].BoolValue ? "Friendly Fire On" : "Friendly Fire Off");
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    if (g_ConVars[endround].BoolValue)
        g_ConVars[mp_friendlyfire].SetBool(g_FriendlyFire);
}

public void Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    if (g_ConVars[endround].BoolValue)
        g_ConVars[mp_friendlyfire].SetBool(true);
}