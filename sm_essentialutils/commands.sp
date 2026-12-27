// Shared
public Action Command_SetTeam(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_setteam [target] <team>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char teamName[32];
    
    if (args == 1)
    {
        GetCmdArg(1, teamName, teamName.size);
        GetCmdArgString(targetArg, targetArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, teamName, teamName.size);
    }

    int teamIndex = FindTeamByName(teamName);
    if (teamIndex < 0)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Invalid team: \x04%s", teamName);
        return Plugin_Handled;
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    GetTeamName(teamIndex, teamName, teamName.size);

    TFPlayer target = null;
    if (targetCount > 1)
    {
        for (int i = 0; i < targetCount; i++)
        {
            target = new TFPlayer(targets[i]);
            target.ForceChangeTeam(view_as<TFTeam>(teamIndex));
        }
        CReplyToCommand(client, PLUGIN_PREFIX ... " Changed \x04%d\x01 players to \x04%s", targetCount, teamName);
    }
    else
    {
        for (int i = 0; i < targetCount; i++)
        {
            target = new TFPlayer(targets[i]);
            target.ForceChangeTeam(view_as<TFTeam>(teamIndex));
        }
        CReplyToCommandEx(client, target.index, PLUGIN_PREFIX ... " Changed \x03%N\x01 to \x04%s", target.index, teamName);
    }

    return Plugin_Handled;
}

public Action Command_Health(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_health [target] <amount>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char valueArg[16];

    if (args == 1)
    {
        GetCmdArg(1, valueArg, valueArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, valueArg, valueArg.size);
    }

    int value = StringToInt(valueArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    Player target = null;
    for (int i = 0; i < targetCount; i++)
    {
        target = new Player(targets[i]);
        target.health = value;
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Set health to \x05%d\x01 for \x04%d\x01 players", value, targetCount);
    }
    else
    {
        target = new Player(targets[0]);
        CReplyToCommandEx(client, target.index, PLUGIN_PREFIX ... " Set health to \x05%d\x01 for \x03%N", value, target.index);
    }

    return Plugin_Handled;
}

public Action Command_MaxHealth(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_maxhealth [target] <amount>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char valueArg[16];

    if (args == 1)
    {
        GetCmdArg(1, valueArg, valueArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, valueArg, valueArg.size);
    }

    int value = StringToInt(valueArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    Player target = null;
    for (int i = 0; i < targetCount; i++)
    {
        target = new Player(targets[i]);
        target.max_health = value;
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Set max health to \x05%d\x01 for \x04%d\x01 players", value, targetCount);
    }
    else
    {
        target = new Player(targets[0]);
        CReplyToCommandEx(client, target.index, PLUGIN_PREFIX ... " Set max health to \x05%d\x01 for \x03%N", value, target.index);
    }

    return Plugin_Handled;
}

public Action Command_Armor(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_armor [target] <amount>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char valueArg[16];

    if (args == 1)
    {
        GetCmdArg(1, valueArg, valueArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, valueArg, valueArg.size);
    }

    int value = StringToInt(valueArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    Player target = null;
    for (int i = 0; i < targetCount; i++)
    {
        target = new Player(targets[i]);
        target.armor = value;
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Set armor to \x05%d\x01 for \x04%d\x01 players", value, targetCount);
    }
    else
    {
        target = new Player(targets[0]);
        CReplyToCommandEx(client, target.index, PLUGIN_PREFIX ... " Set armor to \x05%d\x01 for \x03%N", value, target.index);
    }

    return Plugin_Handled;
}

public Action Command_GiveAmmo(int client, int args)
{
    if (args < 3)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_giveammo <target> <ammo_type> <amount>\nAmmo types: \x040\x01 = \x05dummy\x01, \x041\x01 = primary, \x042\x01 = secondary, \x043\x01 = metal, \x044\x01/\x045\x01/\x046\x01 = \x05grenades\x01.");
        return Plugin_Handled;
    }

    char targetArg[64];
    char ammoTypeArg[16];
    char amountArg[16];

    GetCmdArg(1, targetArg, targetArg.size);
    GetCmdArg(2, ammoTypeArg, ammoTypeArg.size);
    GetCmdArg(3, amountArg, amountArg.size);

    int ammoType = StringToInt(ammoTypeArg);
    int amount = StringToInt(amountArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        int currentAmmo = GetEntProp(targets[i], Prop_Send, "m_iAmmo", _, ammoType);
        SetEntProp(targets[i], Prop_Send, "m_iAmmo", currentAmmo + amount, _, ammoType);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Added \x05%d\x01 ammo (type \x04%d\x01) to \x04%d\x01 players", amount, ammoType, targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Added \x05%d\x01 ammo (type \x04%d\x01) to \x03%N", amount, ammoType, targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_GiveClip(int client, int args)
{
    if (args < 2)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_giveclip <target> <amount>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char amountArg[16];

    GetCmdArg(1, targetArg, targetArg.size);
    GetCmdArg(2, amountArg, amountArg.size);

    int amount = StringToInt(amountArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        if (!IsClientInGame(targets[i]) || !IsPlayerAlive(targets[i]))
            continue;

        int activeWeapon = GetEntPropEnt(targets[i], Prop_Send, "m_hActiveWeapon");
        if (activeWeapon != -1 && IsValidEntity(activeWeapon))
        {
            int currentClip = GetEntProp(activeWeapon, Prop_Send, "m_iClip1");
            SetEntProp(activeWeapon, Prop_Send, "m_iClip1", currentClip + amount);
        }
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Added \x05%d\x01 clip ammo to \x04%d\x01 players", amount, targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Added \x05%d\x01 clip ammo to \x03%N", amount, targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_FireInput(int client, int args)
{
    if (args < 3)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_fireinput <target> <input> <value>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char entityInput[64];
    char entityValue[64];

    GetCmdArg(1, targetArg, targetArg.size);
    GetCmdArg(2, entityInput, entityInput.size);
    GetCmdArg(3, entityValue, entityValue.size);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    Player target = null;
    for (int i = 0; i < targetCount; i++)
    {
        target = new Player(targets[i]);
        int intValue;
        if (entityValue[0] != '\0' && StringToIntEx(entityValue, intValue) > 0)
        {
            SetVariantInt(intValue);
        }
        else
        {
            SetVariantString(entityValue);
        }
        AcceptEntityInput(target.index, entityInput);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Fired \x05%s\x01 on \x04%d\x01 players", entityInput, targetCount);
    }
    else
    {
        target = new Player(targets[0]);
        CReplyToCommandEx(client, target.index, PLUGIN_PREFIX ... " Fired \x05%s\x01 on \x03%N", entityInput, target.index);
    }

    return Plugin_Handled;
}

public Action Command_Respawn(int client, int args)
{
    char targetArg[64];
    if (args == 0)
    {
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        ScriptHandle scope = VScript_EntityToHScript(targets[i]);
        if (!scope)
            continue;

        g_ScriptCalls[ForceRespawn].ExecuteInScope(scope);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Respawned \x04%d\x01 players", targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Respawned \x03%N", targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_Credits(int client, int args)
{
    if (!client || !IsClientInGame(client))
        return Plugin_Handled;

    ShowCreditsMenu(client);
    return Plugin_Handled;
}

public Action Command_KillFeedShowSelfOnly(int client, int args)
{
    if (!client || !IsClientInGame(client))
        return Plugin_Handled;

    g_KillFeedOnlySelf[client] = !g_KillFeedOnlySelf[client];
    CReplyToCommand(client, PLUGIN_PREFIX ... " Display kill feed from other players: \x05%t\x01", g_KillFeedOnlySelf[client] ? "No" : "Yes");
    return Plugin_Handled;
}

public Action Command_HintSay(int client, int args)
{
    if (args < 3)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_hint <target> <message> <duration> [icon]");
        return Plugin_Handled;
    }

    char targetArg[64];
    GetCmdArg(1, targetArg, targetArg.size);

    char message[256];
    GetCmdArg(2, message, message.size);
    
    if (message[0] == '\0')
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_hint <target> <message> <duration> [icon]");
        return Plugin_Handled;
    }

    char durationArg[32];
    GetCmdArg(3, durationArg, durationArg.size);
    int duration = StringToInt(durationArg);
    if (duration <= 0)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_hint <target> <message> <duration> [icon]");
        return Plugin_Handled;
    }

    char icon[64];
    if (args >= 4)
    {
        GetCmdArg(4, icon, icon.size);
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    char hintName[64];
    Player target = null;
    for (int i = 0; i < targetCount; i++)
    {
        target = new Player(targets[i]);
        if (!IsClientInGame(target.index))
            continue;

        Event event = CreateEvent("instructor_server_hint_create", true);
        if (event == null)
            continue;

        FormatEx(hintName, hintName.size, "sm_hint_%N", target.index);
        event.SetString("hint_name", hintName);
        event.SetString("hint_replace_key", "sm_hint");
        event.SetInt("hint_activator_userid", GetClientUserId(target.index));
        event.SetInt("hint_timeout", duration);
        event.SetString("hint_activator_caption", message);
        if (icon[0] != '\0')
        {
            event.SetString("hint_icon_onscreen", icon);
            event.SetString("hint_icon_offscreen", icon);
        }
        event.SetBool("hint_local_player_only", true);
        event.FireToClient(target.index);
    }
    return Plugin_Handled;
}

public Action Command_SetCollisionGroup(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_setcollision [target] <collisiongroup>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char groupArg[16];

    if (args == 1)
    {
        GetCmdArg(1, groupArg, groupArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, groupArg, groupArg.size);
    }

    int group = StringToInt(groupArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        SetEntProp(targets[i], Prop_Data, "m_CollisionGroup", group);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Set collision group to \x05%d\x01 for \x04%d\x01 players", group, targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Set collision group to \x05%d\x01 for \x03%N", group, targets[0]);
    }

    return Plugin_Handled;
}

// Team Fortress 2
public Action Command_AddAttribute(int client, int args)
{
    if (args < 2)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_addattr <target> <attribute> [value] [duration]");
        return Plugin_Handled;
    }

    char targetArg[64];
    char attrName[64];
    char valueArg[32] = "1.0";
    char durationArg[32] = "-1.0";

    GetCmdArg(1, targetArg, targetArg.size);
    GetCmdArg(2, attrName, attrName.size);
    if (args >= 3)
        GetCmdArg(3, valueArg, valueArg.size);
    if (args >= 4)
        GetCmdArg(4, durationArg, durationArg.size);

    bool isStringValue = true;
    float floatValue;
    if (StringToFloatEx(valueArg, floatValue) > 0)
    {
        isStringValue = false;
    }
    float duration = StringToFloat(durationArg);

    int attrDef = -1;
    if (StringToIntEx(attrName, attrDef) > 0)
    {
        if (!g_Libraries[tf2itemschema] || !TFSchema_FindAttributeByDefIndex(attrDef, attrName, attrName.size))
        {
            CReplyToCommand(client, PLUGIN_PREFIX ... " Unknown attribute defindex: \x04%d", attrDef);
            return Plugin_Handled;
        }
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    if (strncmp(valueArg, "models/", 7) == 0)
    {
        PrecacheModel(valueArg, true);
    }

    for (int i = 0; i < targetCount; i++)
    {
        ScriptHandle scope = VScript_EntityToHScript(targets[i]);
        if (!scope)
            continue;

        bool isPlayer = (0 < entity && entity <= MaxClients);
        int function;
        if (isStringValue)
        {
            function = isPlayer ? AddCustomAttributeString : AddAttributeString;
        }
        else
        {
            function = isPlayer ? AddCustomAttribute : AddAttribute;
        }

        if (isStringValue)
        {
            g_ScriptCalls[function].ExecuteInScope(scope, attrName, valueArg, duration);
        }
        else
        {
            g_ScriptCalls[function].ExecuteInScope(scope, attrName, floatValue, duration);
        }
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Applied \x05%s\x01 to \x04%d\x01 targets", attrName, targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Applied \x05%s\x01 to \x03%N", attrName, targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_RemoveAttribute(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_removeattr [target] <attribute>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char attrName[64];

    if (args == 1)
    {
        GetCmdArg(1, attrName, attrName.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, attrName, attrName.size);
    }

    bool isStringName = true;
    int attrDef = -1;
    if (StringToIntEx(attrName, attrDef) > 0)
    {
        isStringName = false;
        if (!g_Libraries[tf2itemschema] || !TFSchema_FindAttributeByDefIndex(attrDef, attrName, attrName.size))
        {
            CReplyToCommand(client, PLUGIN_PREFIX ... " Unknown attribute defindex: \x04%d", attrDef);
            return Plugin_Handled;
        }
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        ScriptHandle scope = VScript_EntityToHScript(targets[i]);
        if (!scope)
            continue;

        bool isPlayer = (0 < entity && entity <= MaxClients);
        int function;
        if (isStringName)
        {
            function = isPlayer ? RemoveCustomAttributeString : RemoveAttributeString;
        }
        else
        {
            function = isPlayer ? RemoveCustomAttribute : RemoveAttribute;
        }

        g_ScriptCalls[function].ExecuteInScope(scope, attrName);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Removed \x05%s\x01 from \x04%d\x01 targets", attrName, targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Removed \x05%s\x01 from \x03%N", attrName, targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_GetAttribute(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_getattr [target] <attribute> <default_value>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char attrName[64];
    float defaultValue;

    if (args == 2)
    {
        strcopy(targetArg, targetArg.size, "@me");
        GetCmdArg(1, attrName, attrName.size);
        defaultValue = GetCmdArgFloat(2);
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, attrName, attrName.size);
        defaultValue = GetCmdArgFloat(3);
    }

    bool isStringName = true;
    int attrDef = -1;
    if (StringToIntEx(attrName, attrDef) > 0)
    {
        isStringName = false;
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        ScriptHandle scope = VScript_EntityToHScript(targets[i]);
        if (!scope)
            continue;

        bool isPlayer = (0 < entity && entity <= MaxClients);
        int function;
        if (isStringName)
        {
            function = isPlayer ? GetCustomAttributeString : GetAttributeString;
        }
        else
        {
            function = isPlayer ? GetCustomAttribute : GetAttribute;
        }

        g_ScriptCalls[function].ExecuteInScope(scope, attrName, defaultValue);
        
        float value = g_ScriptCalls[function].GetReturnFloat();
        
        CReplyToCommandEx(client, entity, PLUGIN_PREFIX ... " Attribute \x05%s\x01 for \x03%N: \x04%.3f", attrName, entity, value);
    }

    return Plugin_Handled;
}

public Action Command_AddCondition(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_addcond [target] <condition> [duration]");
        return Plugin_Handled;
    }

    char targetArg[64];
    char condArg[16];
    char durationArg[32] = "-1.0";

    switch (args)
    {
        case 1:
        {
            GetCmdArg(1, condArg, condArg.size);
            strcopy(targetArg, targetArg.size, "@me");
        }
        case 2:
        {
            GetCmdArg(1, targetArg, targetArg.size);
            GetCmdArg(2, condArg, condArg.size);
        }
        default:
        {
            GetCmdArg(1, targetArg, targetArg.size);
            GetCmdArg(2, condArg, condArg.size);
            GetCmdArg(3, durationArg, durationArg.size);
        }
    }

    int condition = StringToInt(condArg);
    float duration = StringToFloat(durationArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        ScriptHandle scope = VScript_EntityToHScript(targets[i]);
        if (!scope)
            continue;

        g_ScriptCalls[AddCondEx].ExecuteInScope(scope, condition, duration, ScriptField_HScript, null);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Added condition \x05%d\x01 to \x04%d\x01 players", condition, targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Added condition \x05%d\x01 to \x03%N", condition, targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_RemoveCondition(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_removecond [target] <condition>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char condArg[16];

    if (args == 1)
    {
        GetCmdArg(1, condArg, condArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, condArg, condArg.size);
    }

    int condition = StringToInt(condArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        ScriptHandle scope = VScript_EntityToHScript(targets[i]);
        if (!scope)
            continue;

        g_ScriptCalls[RemoveCond].ExecuteInScope(scope, condition);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Removed condition \x05%d\x01 from \x04%d\x01 players", condition, targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Removed condition \x05%d\x01 from \x03%N", condition, targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_Currency(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_currency [target] <amount>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char valueArg[16];

    if (args == 1)
    {
        GetCmdArg(1, valueArg, valueArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, valueArg, valueArg.size);
    }

    int value = StringToInt(valueArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    TFPlayer target = null;
    for (int i = 0; i < targetCount; i++)
    {
        target = new TFPlayer(targets[i]);
        target.currency = value;
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Set currency to \x05%d\x01 for \x04%d\x01 players", value, targetCount);
    }
    else
    {
        target = new TFPlayer(targets[0]);
        CReplyToCommandEx(client, target.index, PLUGIN_PREFIX ... " Set currency to \x05%d\x01 for \x03%N", value, target.index);
    }

    return Plugin_Handled;
}

public Action Command_Scale(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_scale [target] <amount>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char valueArg[16];

    if (args == 1)
    {
        GetCmdArg(1, valueArg, valueArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, valueArg, valueArg.size);
    }

    float value = StringToFloat(valueArg);

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    TFPlayer target = null;
    for (int i = 0; i < targetCount; i++)
    {
        target = new TFPlayer(targets[i]);
        target.scale = value;
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Set scale to \x05%.2f\x01 for \x04%d\x01 players", value, targetCount);
    }
    else
    {
        target = new TFPlayer(targets[0]);
        CReplyToCommandEx(client, target.index, PLUGIN_PREFIX ... " Set scale to \x05%.2f\x01 for \x03%N", value, target.index);
    }

    return Plugin_Handled;
}

public Action Command_SetClass(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_setclass [target] <class>");
        return Plugin_Handled;
    }

    char targetArg[64] = "@me";
    char className[32];

    if (args == 1)
    {
        GetCmdArg(1, className, className.size);
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, className, className.size);
    }

    TFClassType classType = TFClass_Unknown;
    int classId;
    
    if (StringToIntEx(className, classId) >= 0)
    {
        classType = view_as<TFClassType>(classId);
    }
    else
    {
        if (StrContains(className, "sc", false) == 0)
        {
            classType = TFClass_Scout;
        }
        else if (StrContains(className, "sn", false) == 0)
        {
            classType = TFClass_Sniper;
        }
        else if (StrContains(className, "so", false) == 0)
        {
            classType = TFClass_Soldier;
        }
        else if (className[0] == 'd' || className[0] == 'D')
        {
            classType = TFClass_DemoMan;
        }
        else if (className[0] == 'm' || className[0] == 'M')
        {
            classType = TFClass_Medic;
        }
        else if (className[0] == 'h' || className[0] == 'H')
        {
            classType = TFClass_Heavy;
        }
        else if (className[0] == 'p' || className[0] == 'P')
        {
            classType = TFClass_Pyro;
        }
        else if (StrContains(className, "sp", false) == 0)
        {
            classType = TFClass_Spy;
        }
        else if (className[0] == 'e' || className[0] == 'E')
        {
            classType = TFClass_Engineer;
        }
        else if (className[0] == 'c' || className[0] == 'C')
        {
            classType = TFClass_Civilian;
        }
        else
        {
            CReplyToCommand(client, PLUGIN_PREFIX ... " Unknown class: \x05%s", className);
            return Plugin_Handled;
        }
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        TF2_SetPlayerClass(targets[i], classType);
        
        ScriptHandle scope = VScript_EntityToHScript(targets[i]);
        if (!scope)
            continue;

        g_ScriptCalls[ForceRespawn].ExecuteInScope(scope);
    }

    if (targetCount > 1)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Changed the class of \x04%d\x01 players", targetCount);
    }
    else
    {
        CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Changed \x03%N\x01's class", targets[0]);
    }

    return Plugin_Handled;
}

public Action Command_FirstPerson(int client, int args)
{
    if (!client || !IsClientInGame(client))
        return Plugin_Handled;
        
    g_ThirdPerson[client] = false;
    let player = new TFPlayer(client);
    player.SetForcedTauntCam(g_ThirdPerson[client]);
    
    CReplyToCommand(client, PLUGIN_PREFIX ... " Set view to \x04First-Person");
    return Plugin_Handled;
}

public Action Command_ThirdPerson(int client, int args)
{
    if (!client || !IsClientInGame(client))
        return Plugin_Handled;

    if (!g_ConVars[thirdperson_enabled].BoolValue)
        return Plugin_Handled;
        
    g_ThirdPerson[client] = true;
    let player = new TFPlayer(client);
    player.SetForcedTauntCam(g_ThirdPerson[client]);
    
    CReplyToCommand(client, PLUGIN_PREFIX ... " Set view to \x04Third-Person");
    return Plugin_Handled;
}

public Action Command_GiveWeapon(int client, int args)
{
    if (!g_Libraries[tf2itemschema])
        return Plugin_Handled;

    if (args < 2)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_giveweapon <target> <item> [classname] [defindex]");
        return Plugin_Handled;
    }

    char targetArg[64];
    char itemArg[64];
    char classArg[64];
    int overrideDef = -1;

    GetCmdArg(1, targetArg, targetArg.size);
    GetCmdArg(2, itemArg, itemArg.size);

    /* Optional classname and defindex overrides (in no particular order). */
    for (int i = 3; i <= args; i++)
    {
        char overrideArg[64];
        GetCmdArg(i, overrideArg, overrideArg.size);

        int overrideIndex;
        if (StringToIntEx(overrideArg, overrideIndex) > 0)
        {
            overrideDef = overrideIndex;
        }
        else
        {
            strcopy(classArg, classArg.size, overrideArg);
        }
    }

    char itemName[64];
    strcopy(itemName, itemName.size, itemArg);

    if (TFSchema_FindItemByName(itemName) < 0)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Unknown item: \x04%s", itemName);
        return Plugin_Handled;
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;

    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    int given = 0;
    for (int i = 0; i < targetCount; i++)
    {
        if (!IsClientInGame(targets[i]) || !IsPlayerAlive(targets[i]))
            continue;

        if (TFSchema_GiveNamedItem(targets[i], itemName, classArg, overrideDef) != -1)
            given++;
    }

    switch (given)
    {
        case 0:  CReplyToCommand(client, PLUGIN_PREFIX ... " Failed to give weapon to target.");
        case 1:  CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Gave weapon \x05%s\x01 to \x03%N", itemName, targets[0]);
        default: CReplyToCommand(client, PLUGIN_PREFIX ... " Gave weapon \x05%s\x01 to \x04%d\x01 players", itemName, given);
    }

    return Plugin_Handled;
}

public Action Command_RemoveWeapon(int client, int args)
{
    if (!g_Libraries[tf2itemschema])
        return Plugin_Handled;

    if (args < 1)
    {
        ReplyToCommand(client, PLUGIN_PREFIX ... " Usage: sm_removeweapon [target] <item>");
        return Plugin_Handled;
    }

    char targetArg[64];
    char itemArg[64];

    if (args == 1)
    {
        GetCmdArg(1, itemArg, itemArg.size);
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
        GetCmdArg(2, itemArg, itemArg.size);
    }

    char itemName[64];
    strcopy(itemName, itemName.size, itemArg);

    if (TFSchema_FindItemByName(itemName) < 0)
    {
        CReplyToCommand(client, PLUGIN_PREFIX ... " Unknown item: \x04%s", itemName);
        return Plugin_Handled;
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;
    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    int removed = 0;
    for (int i = 0; i < targetCount; i++)
    {
        if (!IsClientInGame(targets[i]) || !IsPlayerAlive(targets[i]))
            continue;

        if (TFSchema_RemoveItem(targets[i], itemName))
            removed++;
    }

    switch (removed)
    {
        case 0:  CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Failed to remove \x05%s\x01 from targets", itemName);
        case 1:  CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Removed \x05%s\x01 from \x03%N", itemName, targets[0]);
        default: CReplyToCommand(client, PLUGIN_PREFIX ... " Removed \x05%s\x01 from \x04%d\x01 players", itemName, removed);
    }
    
    return Plugin_Handled;
}

public Action Command_StripWeapons(int client, int args)
{
    if (!g_Libraries[tf2itemschema])
        return Plugin_Handled;

    char targetArg[64];
    if (args == 0)
    {
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;
    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_ALIVE, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    int stripped = 0;
    for (int i = 0; i < targetCount; i++)
    {
        if (!IsClientInGame(targets[i]) || !IsPlayerAlive(targets[i]))
            continue;

        if (TFSchema_RemoveAllItems(targets[i]))
            stripped++;
    }

    switch (stripped)
    {
        case 0:
            CReplyToCommand(client, PLUGIN_PREFIX ... " Failed to strip weapons.");
        case 1:
            CReplyToCommandEx(client, targets[0], PLUGIN_PREFIX ... " Stripped weapons from \x03%N", targets[0]);
        default:
            CReplyToCommand(client, PLUGIN_PREFIX ... " Stripped weapons from \x04%d\x01 players", stripped);
    }
    
    return Plugin_Handled;
}

public Action Command_GetWeapons(int client, int args)
{
    if (!g_Libraries[tf2itemschema])
        return Plugin_Handled;

    char targetArg[64];
    if (args == 0)
    {
        strcopy(targetArg, targetArg.size, "@me");
    }
    else
    {
        GetCmdArg(1, targetArg, targetArg.size);
    }

    int[] targets = new int[MaxClients + 1];
    int targetCount;
    char targetName[MAX_TARGET_LENGTH];
    bool tn_is_ml;
    targetCount = ProcessTargetString(targetArg, client, targets, targets.size, COMMAND_FILTER_CONNECTED, targetName, targetName.size, tn_is_ml);

    if (targetCount <= 0)
    {
        ReplyToTargetError(client, targetCount);
        return Plugin_Handled;
    }

    for (int i = 0; i < targetCount; i++)
    {
        if (!IsClientInGame(targets[i]))
            continue;

        ArrayList weapons = TFSchema_GetPlayerWeapons(targets[i], true);
        if (weapons == null || weapons.Length == 0)
        {
            CReplyToCommandEx(client, targets[i], PLUGIN_PREFIX ... " \x03%N\x01 has no weapons.", targets[i]);
            if (weapons != null)
                delete weapons;

            continue;
        }

        char weaponList[256];
        char weaponName[64];
        for (int j = 0; j < weapons.Length; j++)
        {
            weapons.GetString(j, weaponName, weaponName.size);
            Format(weaponName, weaponName.size, "\x05%s\x01", weaponName);
            if (j > 0)
            {
                StrCat(weaponList, weaponList.size, ", ");
            }
            StrCat(weaponList, weaponList.size, weaponName);
        }

        CReplyToCommandEx(client, targets[i], PLUGIN_PREFIX ... " \x03%N\x01's Weapons: %s", targets[i], weaponList);
        delete weapons;
    }

    return Plugin_Handled;
}