#include <sourcemod>
#include <sdktools>
#include <multicolors>
#include <regex>
#include <entitylump>

#include <smutils/clients>
#include <vscript>

#undef REQUIRE_EXTENSIONS
#include <smutils/tf2>
#include <ripext>
#define REQUIRE_EXTENSIONS

#include <smutils/tf2classified>

#undef REQUIRE_PLUGIN
#include <tf2itemschema>

#define PLUGIN_PREFIX "[\x03SM Utilities\x01]"

enum
{
    // Plugins
    tf2itemschema,

    MAX_LIBRARIES
}

static const char libraries[][] =
{
    // Plugins
    "tf2itemschema"
};

bool g_Libraries[MAX_LIBRARIES];

enum
{
    // Plugin
    /* Team Fortress 2 Classified */
    convert_vscript_vip,

    /* Team Fortress 2 */
    truce_active,
    thirdperson_enabled,
    setup_fastbuild,
    
    // Built-In
    /* Team Fortress 2 */
    tf_fastbuild,
    tf_cheapobjects,
    tf_obj_upgrade_per_hit,

    MAX_CONVARS
}

ConVar g_ConVars[MAX_CONVARS];

enum
{
    /* Team Fortress 2 */
    // Attributes
    AddAttribute,
    AddAttributeString, // TF2C Only
    AddCustomAttribute,
    AddCustomAttributeString, // TF2C Only
    RemoveAttribute,
    RemoveAttributeString, // TF2C Only
    RemoveCustomAttribute,
    RemoveCustomAttributeString, // TF2C Only
    GetAttribute,
    GetAttributeString, // TF2C Only
    GetCustomAttribute,
    GetCustomAttributeString, // TF2C Only
    
    // Conditions
    AddCondEx,
    RemoveCond,

    // Misc.
    ForceRespawn,

    MAX_SCRIPT_CALLS
}

ScriptCall g_ScriptCalls[MAX_SCRIPT_CALLS];

char g_CreditsSelection[MAXPLAYERS + 1][256];
char g_GameDir[64];

bool g_KillFeedOnlySelf[MAXPLAYERS + 1];

ArrayList g_ItemsSchema;

// TF2
bool g_TF2SDK;
bool g_ThirdPerson[MAXPLAYERS + 1];

public Plugin myinfo = 
{
    name = "SM Utilities | Essentials",
    author = "Heapons",
    description = "Tools and utilities for Source games",
    version = "26w53a",
    url = "https://github.com/Heapons/SM-Utilities"
};

public void OnPluginStart()
{
    /* Translations */
    LoadTranslations("common.phrases");

    /* Variables */
    GetGameFolderName(g_GameDir, g_GameDir.size);

    EngineVersion engine = GetEngineVersion();
    g_TF2SDK = (engine == Engine_TF2);
    if (!g_TF2SDK)
    {
	    if (engine == Engine_SDK2013 && FileExists("resource/tf.ttf"))
	    {
	    	g_TF2SDK = true;
	    }
	    else
	    {
	    	KeyValues kv = new KeyValues("GameInfo");
	    	if (kv.ImportFromFile("gameinfo.txt"))
	    	{
	    		g_TF2SDK = kv.GetNum("DependsOnAppID") == 440;
	    	}
	    	delete kv;
	    }
    }

    g_ScriptCalls[AddAttribute]                = new ScriptCall("AddAttribute", ScriptField_Bool, ScriptField_String, ScriptField_Float, ScriptField_Float);
    g_ScriptCalls[AddCustomAttribute]          = new ScriptCall("AddCustomAttribute", ScriptField_Bool, ScriptField_String, ScriptField_Float, ScriptField_Float);
    g_ScriptCalls[AddAttributeString]          = new ScriptCall("AddAttributeString", ScriptField_Bool, ScriptField_String, ScriptField_String, ScriptField_Float);
    g_ScriptCalls[AddCustomAttributeString]    = new ScriptCall("AddCustomAttributeString", ScriptField_Bool, ScriptField_String, ScriptField_String, ScriptField_Float);
    g_ScriptCalls[RemoveAttribute]             = new ScriptCall("RemoveAttribute", ScriptField_Bool, ScriptField_String);
    g_ScriptCalls[RemoveAttributeString]       = new ScriptCall("RemoveAttributeString", ScriptField_Bool, ScriptField_String);
    g_ScriptCalls[RemoveCustomAttribute]       = new ScriptCall("RemoveCustomAttribute", ScriptField_Bool, ScriptField_String);
    g_ScriptCalls[RemoveCustomAttributeString] = new ScriptCall("RemoveCustomAttributeString", ScriptField_Bool, ScriptField_String);
    g_ScriptCalls[GetAttribute]                = new ScriptCall("GetAttribute", ScriptField_Float, ScriptField_String, ScriptField_Float);
    g_ScriptCalls[GetAttributeString]          = new ScriptCall("GetAttributeString", ScriptField_Float, ScriptField_String, ScriptField_Float);
    g_ScriptCalls[GetCustomAttribute]          = new ScriptCall("GetCustomAttribute", ScriptField_Float, ScriptField_String, ScriptField_Float);
    g_ScriptCalls[GetCustomAttributeString]    = new ScriptCall("GetCustomAttributeString", ScriptField_Float, ScriptField_String, ScriptField_Float);
    g_ScriptCalls[AddCondEx]                   = new ScriptCall("AddCondEx", ScriptField_Void, ScriptField_Int, ScriptField_Float);
    g_ScriptCalls[RemoveCond]                  = new ScriptCall("RemoveCond", ScriptField_Void, ScriptField_Int);
    g_ScriptCalls[ForceRespawn]                = new ScriptCall("ForceRespawn", ScriptField_Void);

    /* ConVars */
    if (strcmp(g_GameDir, "tf2classified") == 0)
    {
        g_ConVars[convert_vscript_vip] = CreateConVar("sm_convert_vscript_vip", "1", "Convert VScript VIP to TF2C VIP.", _, true, 0.0, true, 1.0);
        AddMultiTargetFilter("@vips", TargetFilter_VIPs, "VIPs", false);
    }
    
    if (FindSendPropInfo("CTFGameRulesProxy", "m_bTruceActive") > 0)
    {
        g_ConVars[truce_active] = CreateConVar("sm_truce_active", "0", "Toggle truce mode.", _, true, 0.0, true, 1.0);
        g_ConVars[truce_active].AddChangeHook(OnConVarChanged);
    }

    if (g_TF2SDK)
    {
        g_ConVars[thirdperson_enabled] = CreateConVar("sm_thirdperson_enabled", "1", "Allow players to use third-person view.", _, true, 0.0, true, 1.0);
    }

    if (FindSendPropInfo("CTFGameRulesProxy", "m_bInSetup") > 0)
    {
        g_ConVars[setup_fastbuild] = CreateConVar("sm_setup_fastbuild", "0", "Enable fast building during setup time.", _, true, 0.0, true, 1.0);
    }

    AutoExecConfig(true, "sm_essentialutils");

    g_ConVars[tf_fastbuild] = FindConVar("tf_fastbuild");
    g_ConVars[tf_cheapobjects] = FindConVar("tf_cheapobjects");
    g_ConVars[tf_obj_upgrade_per_hit] = FindConVar("tf_obj_upgrade_per_hit");

    /* Events */
    HookEvent("player_spawn", Event_PlayerSpawn);
    HookEvent("player_death", Event_PlayerDeath, EventHookMode_Pre);
    if (g_TF2SDK)
    {
        HookEvent("teamplay_round_start", Event_TeamplayRoundStart)
        HookEvent("teamplay_round_active", Event_TeamplayRoundStart);
        HookEvent("teamplay_setup_finished", Event_TeamplaySetupFinished);
    }
    HookEvent("player_disconnect", Event_PlayerDisconnect);

    /* Commands */
    // @admins
    RegAdminCmd("sm_setteam", Command_SetTeam, ADMFLAG_GENERIC);
    RegAdminCmd("sm_team",    Command_SetTeam, ADMFLAG_GENERIC);

    if (FindSendPropInfo("CTFPlayer", "m_iClass") > 0)
    {
        RegAdminCmd("sm_setclass", Command_SetClass, ADMFLAG_GENERIC);
        RegAdminCmd("sm_class",    Command_SetClass, ADMFLAG_GENERIC);
    }

    RegAdminCmd("sm_fireinput", Command_FireInput, ADMFLAG_GENERIC);
    RegAdminCmd("sm_setcollision", Command_SetCollisionGroup, ADMFLAG_GENERIC);

    if (g_TF2SDK)
    {
        RegAdminCmd("sm_respawn", Command_Respawn, ADMFLAG_GENERIC);
    }

    RegAdminCmd("sm_health", Command_Health, ADMFLAG_GENERIC);
    RegAdminCmd("sm_maxhealth", Command_MaxHealth, ADMFLAG_GENERIC);

    RegAdminCmd("sm_armor", Command_Armor, ADMFLAG_GENERIC);
    RegAdminCmd("sm_giveammo", Command_GiveAmmo, ADMFLAG_GENERIC);
    RegAdminCmd("sm_giveclip", Command_GiveClip, ADMFLAG_GENERIC);

    RegAdminCmd("sm_scale", Command_Scale, ADMFLAG_GENERIC);

    if (FindSendPropInfo("CTFPlayer", "m_nCurrency") > 0)
    {
        RegAdminCmd("sm_currency", Command_Currency, ADMFLAG_GENERIC);
        RegAdminCmd("sm_money", Command_Currency, ADMFLAG_GENERIC);
    }

    if (FindSendPropInfo("CTFPlayer", "m_AttributeList") > 0)
    {
        static const char cmdPrefixes[][] =
        {
            "add",
            "remove",
            "get"
        };
        static const char cmdSuffixes[][] =
        {
            "attr",
            "attribute"
        };
        char cmd[64];
        for (int i = 0; i < cmdPrefixes.size; i++)
        {
            for (int j = 0; j < cmdSuffixes.size; j++)
            {
                FormatEx(cmd, cmd.size, "sm_%s%s", cmdPrefixes[i], cmdSuffixes[j]);
                switch (i)
                {
                    case 0: RegAdminCmd(cmd, Command_AddAttribute, ADMFLAG_GENERIC);
                    case 1: RegAdminCmd(cmd, Command_RemoveAttribute, ADMFLAG_GENERIC);
                    case 2: RegAdminCmd(cmd, Command_GetAttribute, ADMFLAG_GENERIC);
                }
            }
        }
    }

	Event instructor = CreateEvent("instructor_server_hint_create", true);
	if (instructor != null)
	{
        RegAdminCmd("sm_hint", Command_HintSay, ADMFLAG_GENERIC);
		instructor.Cancel();
	}

    if (FindSendPropInfo("CTFPlayer", "m_ConditionList") > 0)
    {
        RegAdminCmd("sm_addcond",    Command_AddCondition, ADMFLAG_GENERIC);
        RegAdminCmd("sm_removecond", Command_RemoveCondition, ADMFLAG_GENERIC);
    }

    RegAdminCmd("sm_giveweapon",   Command_GiveWeapon, ADMFLAG_GENERIC);
    RegAdminCmd("sm_removeweapon", Command_RemoveWeapon, ADMFLAG_GENERIC);
    RegAdminCmd("sm_stripweapons", Command_StripWeapons, ADMFLAG_GENERIC);
    RegAdminCmd("sm_getweapons",   Command_GetWeapons, ADMFLAG_GENERIC);

    // @everyone
    if (g_TF2SDK)
    {
        RegConsoleCmd("sm_fp", Command_FirstPerson);
        RegConsoleCmd("sm_firstperson", Command_FirstPerson);
        RegConsoleCmd("sm_tp", Command_ThirdPerson);
        RegConsoleCmd("sm_thirdperson", Command_ThirdPerson);
    }
    RegConsoleCmd("sm_credits", Command_Credits);
    RegConsoleCmd("sm_killfeed", Command_KillFeedShowSelfOnly);
}

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
    MarkNativeAsOptional("JSONObject.FromFile");
    MarkNativeAsOptional("JSONObject.Get");
    MarkNativeAsOptional("JSONObject.GetString");
    MarkNativeAsOptional("JSONObject.Keys");
    MarkNativeAsOptional("JSONObjectKeys.ReadKey");
    MarkNativeAsOptional("JSONArray.Get");
    MarkNativeAsOptional("JSONArray.GetType");
    MarkNativeAsOptional("JSONArray.GetString");
    MarkNativeAsOptional("JSONArray.Length.get");
    return APLRes_Success;
}

public void OnAllPluginsLoaded()
{
    /* Variables */
    for (int i = 0; i < MAX_LIBRARIES; i++)
    {
        if (strncmp(libraries[i][strlen(libraries[i]) - 4], ".ext", 4) == 0)
            g_Libraries[i] = GetExtensionFileStatus(libraries[i]) > 0;
        else
            g_Libraries[i] = LibraryExists(libraries[i]);
    }
}

public void OnLibraryAdded(const char[] name)
{
    if (strcmp(name, "tf2itemschema") == 0)
    {
        g_Libraries[tf2itemschema] = true;
    }
}

public void OnLibraryRemoved(const char[] name)
{
    if (strcmp(name, "tf2itemschema") == 0)
    {
        g_Libraries[tf2itemschema] = false;
    }
}

// ConVars
public void OnConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    for (int i = 0; i < MAX_CONVARS; i++)
    {
        if (g_ConVars[i] == null)
            continue;

        if (convar == g_ConVars[i])
        {
            switch (i)
            {
                case truce_active:
                {
                    GameRules_SetProp("m_bTruceActive", g_ConVars[truce_active].BoolValue);
                }
            }
            break;
        }
    }
}

// Forwards
public void OnMapInit()
{
    int lumpLength = EntityLump.Length();
    EntityLumpEntry entry;
    char classname[64];
    int pos;

    // VIP VScript
    if (g_ConVars[convert_vscript_vip] != null &&
        g_ConVars[convert_vscript_vip].BoolValue)
    {
        lumpLength = EntityLump.Length();
        bool isVScriptVIP = false;
        char buffer[256];
        for (int i = lumpLength - 1; i >= 0; i--)
        {
            entry = EntityLump.Get(i);
            if (entry.GetNextKey("classname", classname, classname.size, -1) != -1 && strcmp(classname, "logic_script", false) == 0)
            {
                if (entry.GetNextKey("vscripts", buffer, buffer.size, -1) != -1 && StrContains(buffer, "vip.nut", false) != -1)
                {
                    isVScriptVIP = true;
                    EntityLump.Erase(i);
                    delete entry;
                    continue;
                }
            }
            pos = -1;
            while ((pos = entry.GetNextKey("OnMapSpawn", buffer, buffer.size, pos)) != -1)
            {
                if (StrContains(buffer, "cane", false) != -1)
                {
                    EntityLump.Erase(i);
                    break;
                }
            }
            delete entry;
        }
        if (isVScriptVIP)
        {
            int index = EntityLump.Append();
            entry = EntityLump.Get(index);
            entry.Append("classname", "tf2c_logic_vip");
            entry.Append("blue_escort", "1");
            entry.Append("show_escort_progress", "1");
            entry.Append("hud_type", "1");
            entry.Append("vehicle_type", "2");
            delete entry;
        }
    }
}

public void OnMapStart()
{    
    /* Target Filters */
    char teamName[32], targetFilter[64];

    static int teamCount;
    if (teamCount == 0)
    {
        teamCount = GetTeamCount();
    }

    for (int i = 0; i < teamCount; i++)
    {
        GetTeamName(i, teamName, teamName.size);
        strcopy(targetFilter, targetFilter.size, teamName);
        targetFilter[0] = CharToLower(targetFilter[0]);
        Format(targetFilter, targetFilter.size, "@%s", targetFilter);
        AddMultiTargetFilter(targetFilter, TargetFilter_Team, teamName, false);
    }
}

#include "sm_essentialutils/clients.sp"
#include "sm_essentialutils/commands.sp"
#include "sm_essentialutils/events.sp"
#include "sm_essentialutils/menus.sp"
#include "sm_essentialutils/stocks.sp"
#include "sm_essentialutils/targets.sp"