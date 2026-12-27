#include <sourcemod>
#include <sdktools>
#include <keyvalues>
#include <ripext>
#include <tf2itemschema>
#include <multicolors>
#include <vscript>

#define MAX_WEAPONS 48

enum
{
	debug_prints,

	MAX_CONVARS
};

ConVar g_Convars[MAX_CONVARS];

char g_GameDir[64];
char g_PathJSON[PLATFORM_MAX_PATH];

StringMap  g_hItems;           // item name -> defindex
StringMap  g_hAttributes;      // attribute name -> defindex
IntMap     g_hItemsByDef;      // defindex -> item name
IntMap     g_hAttributesByDef; // defindex -> attribute name
IntMap     g_hItemClasses;     // defindex -> classname

public Plugin myinfo = 
{
    name = "TF2 Item Schema",
    author = "Heapons",
    description = "API to manage TF2 items and attributes.",
    version = "26w53a",
    url = "https://github.com/Heapons/SM-Utilities"
};

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	RegPluginLibrary("tf2itemschema");

	CreateNative("TFSchema_FindItemByDefIndex",      Native_FindItemByDefIndex);
	CreateNative("TFSchema_FindItemByName",          Native_FindItemByName);
	CreateNative("TFSchema_FindAttributeByName",     Native_FindAttributeByName);
	CreateNative("TFSchema_FindAttributeByDefIndex", Native_FindAttributeByDefIndex);
	CreateNative("TFSchema_GetClassName",            Native_GetClassName);
	CreateNative("TFSchema_GiveNamedItem",           Native_GiveNamedItem);
	CreateNative("TFSchema_RemoveItem",              Native_RemoveItem);
	CreateNative("TFSchema_RemoveAllItems",          Native_RemoveAllItems);
	CreateNative("TFSchema_GetPlayerWeapons",        Native_GetPlayerWeapons);
}

public void OnPluginStart()
{
	g_Convars[debug_prints] = CreateConVar("tf2itemschema_debug_prints", "0", "Enable debug prints for TF2 Item Schema.", FCVAR_PLUGIN, true, 0.0, true, 1.0);

	GetGameFolderName(g_GameDir, g_GameDir.size);
	BuildPath(Path_SM, g_PathJSON, g_PathJSON.size, "data/sm_utilities/items_game.json");

	if (!FileExists(g_PathJSON))
	{
		GenerateSchema();
	}

	LoadSchema();
}

public void OnMapStart()
{
	if (strcmp(g_GameDir, "tf2classified") == 0)
	{
		GenerateSchema();
		LoadSchema();
	}
}

void GenerateSchema()
{
	static dirExists = false;
	if (!dirExists)
	{
		char dir[PLATFORM_MAX_PATH];
		BuildPath(Path_SM, dir, dir.size, "data/sm_utilities");
		if (!DirExists(dir))
		{
			CreateDirectory(dir);
			dirExists = true;
		}
	}

	JSONObject schema = new JSONObject();

	JSONObject prefabs = new JSONObject();
	schema.Set("prefabs", prefabs);

	JSONObject items = new JSONObject();
	schema.Set("items", items);

	JSONObject attributes = new JSONObject();
	schema.Set("attributes", attributes);

	ArrayList files = new ArrayList(PLATFORM_MAX_PATH);
	StringMap seen = new StringMap();

	AddSourceWithBases(files, seen, "scripts/items/items_game.txt");
	if (strcmp(g_GameDir, "tf2classified") == 0)
	{
		AddSourceWithBases(files, seen, "scripts/items/custom_items_game.txt");

		char mapName[96];
		GetCurrentMap(mapName, mapName.size);
		if (mapName[0] != '\0')
		{
			char mapFile[PLATFORM_MAX_PATH];
			FormatEx(mapFile, mapFile.size, "scripts/items/%s_items_game.txt", mapName);
			AddSourceWithBases(files, seen, mapFile);
		}
	}
	else if (strcmp(g_GameDir, "fc_tfsdk") == 0)
	{
		AddSourceWithBases(files, seen, "scripts/items/items_custom.txt");
	}

	char path[PLATFORM_MAX_PATH];
	for (int i = 0; i < files.Length; i++)
	{
		files.GetString(i, path, path.size);

		KeyValues kv = new KeyValues("schema");
		if (kv.ImportFromFile(path))
		{
			MergeSection(kv, prefabs, "prefabs", false);
			MergeSection(kv, items, "items", true);
			MergeSection(kv, attributes, "attributes", true);
		}
		delete kv;
	}

	delete files;
	delete seen;

	File out = OpenFile(g_PathJSON, "w");
	if (out == null)
	{
		LogError("[tf2itemschema] Could not create '%s'.", g_PathJSON);
		delete schema;
		delete prefabs;
		delete items;
		delete attributes;
		return;
	}
	delete out;

	if (!schema.ToFile(g_PathJSON, JSON_INDENT(4)))
	{
		LogError("[tf2itemschema] Failed to write '%s'.", g_PathJSON);
		DeleteFile(g_PathJSON);
	}

	delete schema;
	delete prefabs;
	delete items;
	delete attributes;
}

// Account for included #base files.
void AddSourceWithBases(ArrayList files, StringMap seen, const char[] path)
{
	if (files == null || seen == null || seen.ContainsKey(path))
		return;
	seen.SetValue(path, true);

	char basePath[PLATFORM_MAX_PATH], relPath[PLATFORM_MAX_PATH];
	ArrayList bases = new ArrayList(PLATFORM_MAX_PATH);
	File file = OpenFile(path, "r", true);
	if (file != null)
	{
		char line[PLATFORM_MAX_PATH];
		while (file.ReadLine(line, line.size))
		{
			TrimString(line);
			if (line[0] == '\0' || line[0] == '/')
				continue;
			
			if (strncmp(line, "#base", 5) != 0)
			{
				break;
			}

			int first = FindCharInString(line, '"');
			int last = FindCharInString(line, '"', true);
			if (first == -1 || last <= first)
				continue;

			strcopy(relPath, relPath.size, line[first + 1]);
			relPath[last - first - 1] = '\0';

			FormatEx(basePath, basePath.size, "scripts/items/%s", relPath);
			bases.PushString(basePath);
		}
		delete file;
	}

	for (int i = 0; i < bases.Length; i++)
	{
		bases.GetString(i, basePath, basePath.size);
		if (strcmp(basePath, "scripts/items/items_game.txt") != 0)
		{
			AddSourceWithBases(files, seen, basePath);
		}
	}
	delete bases;

	files.PushString(path);
}

void MergeSection(KeyValues kv, JSONObject entries, const char[] section, bool byName)
{
	kv.Rewind();
	if (!kv.JumpToKey(section))
		return;

	bool inAttributes = (strcmp(section, "attributes") == 0);

	if (kv.GotoFirstSubKey())
	{
		char entryName[64], jsonKey[64];
		do
		{
			kv.GetSectionName(entryName, entryName.size);

			/* Check if section key is an integer (defindex). */
			int defindex;
			bool hasDefindex = (StringToIntEx(entryName, defindex) == strlen(entryName));

			if (byName)
			{
				kv.GetString("name", jsonKey, jsonKey.size);
				if (jsonKey[0] == '\0')
				{
					IntToString(defindex, jsonKey, jsonKey.size);
				}
			}
			else
			{
				strcopy(jsonKey, jsonKey.size, entryName);
			}

			JSONObject entry = new JSONObject();
			if (hasDefindex)
			{
				entry.SetInt("defindex", defindex);
			}
			if (!KvNodeToObject(kv, entry, inAttributes))
			{
				delete entry;
				continue;
			}

			entries.Set(jsonKey, entry);
			delete entry;
		}
		while (kv.GotoNextKey());
	}
}

bool KvNodeToObject(KeyValues kv, JSONObject obj, bool inAttributes = false)
{
	if (!kv.GotoFirstSubKey(false))
		return false;

	char fieldName[64], name[64], subValue[16], value[1024], namesArr[9][32];
	bool any = false;
	do
	{
		kv.GetSectionName(fieldName, fieldName.size);

		static const char nameListFields[][32] =
		{
			"used_by_classes",
			"tags",
			"capabilities"
		};

		bool isNameList = false;
		for (int i = 0; i < nameListFields.size; i++)
		{
			if (strcmp(fieldName, nameListFields[i]) == 0)
			{
				isNameList = true;
				break;
			}
		}

		if (isNameList)
		{
			JSONArray names = new JSONArray();
			if (kv.GotoFirstSubKey(false))
			{
				do
				{
					kv.GetSectionName(name, name.size);
					kv.GetString(NULL_STRING, subValue, subValue.size);
					if (subValue[0] != '\0' && strcmp(subValue, "0") != 0)
					{
						names.PushString(name);
					}
				}
				while (kv.GotoNextKey(false));
				kv.GoBack();
			}
			else
			{
				kv.GetString(NULL_STRING, value, value.size);
				int count = ExplodeString(value, " ", namesArr, namesArr.size, sizeof(namesArr[]), true);
				for (int i = 0; i < count; i++)
				{
					if (strcmp(namesArr[i], "0") != 0)
					{
						names.PushString(namesArr[i]);
					}
				}
			}
			obj.Set(fieldName, names);
			delete names;
			any = true;
			continue;
		}

		if (kv.GotoFirstSubKey(false))
		{
			kv.GoBack();
			bool indexed = true;
			if (kv.GotoFirstSubKey(false))
			{
				do
				{
					kv.GetSectionName(name, name.size);
					int dummy;
					if (StringToIntEx(name, dummy) != strlen(name))
					{
						indexed = false;
						break;
					}
				}
				while (kv.GotoNextKey(false));
				kv.GoBack();
			}

			if (indexed)
			{
				JSONArray child = new JSONArray();
				KvNodeToArray(kv, child, inAttributes);
				if (child.Length > 0)
				{
					obj.Set(fieldName, child);
					delete child;
					any = true;
				}
				else
				{
					delete child;
				}
			}
			else
			{
				JSONObject child = new JSONObject();
				if (KvNodeToObject(kv, child, inAttributes))
				{
					obj.Set(fieldName, child);
					delete child;
					any = true;
				}
				else
				{
					delete child;
				}
			}
			continue;
		}

        if (strcmp(fieldName, "name") == 0)
            continue;

        kv.GetString(NULL_STRING, value, value.size);
        if (value[0] != '\0')
        {
            if (inAttributes)
            {
                KvDataTypes type = kv.GetDataType(NULL_STRING);
				switch (type)
				{
					case KvData_Int, KvData_Float:
                	{
                	    obj.SetFloat(fieldName, kv.GetFloat(NULL_STRING, 0.0));
                	}
					default:
					{
						obj.SetString(fieldName, value);
					}
				}
            }
            else
            {
                SetFieldValue(kv, obj, fieldName, value, inAttributes);
            }
            any = true;
        }
	}
	while (kv.GotoNextKey(false));

	kv.GoBack();
	return any;
}

void KvNodeToArray(KeyValues kv, JSONArray arr, bool inAttributes)
{
	if (!kv.GotoFirstSubKey(false))
		return;

	char name[64], value[1024];
	do
	{
		if (kv.GotoFirstSubKey(false))
		{
			kv.GoBack();
			bool indexed = true;
			if (kv.GotoFirstSubKey(false))
			{
				do
				{
					kv.GetSectionName(name, name.size);
					int dummy;
					if (StringToIntEx(name, dummy) != strlen(name))
					{
						indexed = false;
						break;
					}
				}
				while (kv.GotoNextKey(false));
				kv.GoBack();
			}

			if (indexed)
			{
				JSONArray child = new JSONArray();
				KvNodeToArray(kv, child, inAttributes);
				arr.Push(child);
				delete child;
			}
			else
			{
				JSONObject child = new JSONObject();
				if (KvNodeToObject(kv, child, inAttributes))
				{
					arr.Push(child);
					delete child;
				}
				else
				{
					delete child;
				}
			}
			continue;
		}

		kv.GetString(NULL_STRING, value, value.size);
		if (value[0] != '\0')
		{
			PushFieldValue(kv, arr, value, inAttributes);
		}
	}
	while (kv.GotoNextKey(false));

	kv.GoBack();
}

void SetFieldValue(KeyValues kv, JSONObject obj, const char[] key, const char[] value, bool inAttributes)
{
    KvDataTypes type = kv.GetDataType(NULL_STRING);
    if (inAttributes)
    {
        switch (type)
        {
            case KvData_Int, KvData_Float:
            {
                obj.SetFloat(key, kv.GetFloat(NULL_STRING, 0.0));
            }
        }
    }
    else if (!inAttributes)
    {
        switch (type)
        {
            case KvData_Int:
            {
                obj.SetInt(key, kv.GetNum(NULL_STRING, 0));
            }
            case KvData_Float:
            {
                obj.SetFloat(key, kv.GetFloat(NULL_STRING, 0.0));
            }
            default:
            {
                obj.SetString(key, value);
            }
        }
    }
    else
    {
		obj.SetString(key, value);
	}
}

void PushFieldValue(KeyValues kv, JSONArray arr, const char[] value, bool inAttributes)
{
	KvDataTypes type = kv.GetDataType(NULL_STRING);
	if (inAttributes && (type == KvData_Int || type == KvData_Float))
	{
		arr.PushFloat(kv.GetFloat(NULL_STRING, 0.0));
	}
	else if (!inAttributes && type == KvData_Int)
	{
		arr.PushInt(kv.GetNum(NULL_STRING, 0));
	}
	else if (!inAttributes && type == KvData_Float)
	{
		arr.PushFloat(kv.GetFloat(NULL_STRING, 0.0));
	}
	else
	{
		arr.PushString(value);
	}
}

void LoadSchema()
{
	ClearSchema();

	JSONObject root = JSONObject.FromFile(g_PathJSON);
	if (root == null)
		return;

	g_hItems = new StringMap();
	g_hAttributes = new StringMap();
	g_hItemsByDef = new IntMap();
	g_hAttributesByDef = new IntMap();
	g_hItemClasses = new IntMap();

	BuildSchemaMap(root, "items", g_hItems, g_hItemsByDef, g_hItemClasses, true);
	BuildSchemaMap(root, "attributes", g_hAttributes, g_hAttributesByDef, null, false);

	delete root;
}

void BuildSchemaMap(JSONObject root, const char[] section, StringMap map, IntMap mapByDef, IntMap classes, bool isItems)
{
	if (!root.HasKey(section))
		return;

	JSONObject obj = view_as<JSONObject>(root.Get(section));
	if (obj == null)
		return;

	JSONObjectKeys keys = obj.Keys();
	char key[64], classname[64];

	while (keys.ReadKey(key, key.size))
	{
		if (!obj.HasKey(key))
			continue;

		JSONObject entry = view_as<JSONObject>(obj.Get(key));
		if (entry == null)
			continue;

		if (!entry.HasKey("defindex"))
		{
			delete entry;
			continue;
		}

		int defindex = entry.GetInt("defindex");

		/* Plain value/string cells - no nested handle ownership to manage. */
		map.SetValue(key, defindex);
		mapByDef.SetString(defindex, key);

		if (isItems)
		{
			if (ResolveClassName(root, key, classname, classname.size))
			{
				classes.SetString(defindex, classname);
			}
		}

		delete entry;
	}

	delete keys;
	delete obj;
}

void ClearSchema()
{
	delete g_hItems;
	delete g_hAttributes;
	delete g_hItemsByDef;
	delete g_hAttributesByDef;
	delete g_hItemClasses;

	g_hItems = null;
	g_hAttributes = null;
	g_hItemsByDef = null;
	g_hAttributesByDef = null;
	g_hItemClasses = null;
}

bool ReadClassName(JSONObject obj, char[] buffer, int maxlen)
{
	static const char keys[][32] =
	{
		"item_class",
		"base_item_name",
		"name"
	};
	for (int i = 0; i < keys.size; i++)
	{
		if (obj.GetString(keys[i], buffer, maxlen) && buffer[0] != '\0')
		{
			if (i > 0) // base_item_name and name need lowercasing
			{
				for (int j = 0; buffer[j] != '\0'; j++)
				{
					buffer[j] = CharToLower(buffer[j]);
				}
			}
			return true;
		}
	}
	return false;
}

/**
 * Resolves a spawnable classname for the given item name.
 * Priority:
 *   1. Item's own item_class field
 *   2. Item's JSON key lowercased (e.g. "TF_WEAPON_SHOTGUN_PRIMARY" -> "tf_weapon_shotgun_primary")
 *   3. Prefab's item_class field
 *   4. Item's base_item_name or name
 *   5. Prefab's base_item_name or name
 */
bool ResolveClassName(JSONObject root, const char[] itemName, char[] buffer, int maxlen)
{
	if (root == null || !root.HasKey("items"))
		return false;

	JSONObject items = view_as<JSONObject>(root.Get("items"));
	JSONObject item = null;

	if (items != null && items.HasKey(itemName))
	{
		item = view_as<JSONObject>(items.Get(itemName));
	}

	bool found = false;

	if (item != null && item.GetString("item_class", buffer, maxlen) && buffer[0] != '\0')
	{
		found = true;
	}

	if (!found && item != null && item.HasKey("prefab"))
	{
		strcopy(buffer, maxlen, itemName);
		for (int i = 0; buffer[i] != '\0'; i++)
		{
			buffer[i] = CharToLower(buffer[i]);
		}
		found = true;
	}

	char prefab[64];
	if (!found && item != null && item.GetString("prefab", prefab, prefab.size))
	{
		int space = FindCharInString(prefab, ' ');
		if (space != -1)
		{
			prefab[space] = '\0';
		}

		if (prefab[0] != '\0' && root.HasKey("prefabs"))
		{
			JSONObject prefabs = view_as<JSONObject>(root.Get("prefabs"));
			if (prefabs != null && prefabs.HasKey(prefab))
			{
				JSONObject prefabObject = view_as<JSONObject>(prefabs.Get(prefab));
				if (prefabObject.GetString("item_class", buffer, maxlen) && buffer[0] != '\0')
				{
					found = true;
				}
				delete prefabObject;
			}
			delete prefabs;
		}
	}

	if (!found && item != null && ReadClassName(item, buffer, maxlen))
	{
		found = true;
	}

	if (!found && item != null && item.GetString("prefab", prefab, prefab.size))
	{
		int space = FindCharInString(prefab, ' ');
		if (space != -1)
		{
			prefab[space] = '\0';
		}

		if (prefab[0] != '\0' && root.HasKey("prefabs"))
		{
			JSONObject prefabs = view_as<JSONObject>(root.Get("prefabs"));
			if (prefabs != null && prefabs.HasKey(prefab))
			{
				JSONObject prefabObject = view_as<JSONObject>(prefabs.Get(prefab));
				found = ReadClassName(prefabObject, buffer, maxlen);
				delete prefabObject;
			}
			delete prefabs;
		}
	}

	if (!found)
	{
		strcopy(buffer, maxlen, itemName);
		for (int i = 0; buffer[i] != '\0'; i++)
		{
			buffer[i] = CharToLower(buffer[i]);
		}
		found = true;
	}

	delete item;
	delete items;
	return found;
}

void RemoveWeaponFromPlayer(int client, int weapon)
{
	if (!IsValidEntity(weapon))
		return;

	int extraWearable = GetEntPropEnt(weapon, Prop_Send, "m_hExtraWearable");
	if (extraWearable != -1 && IsValidEntity(extraWearable))
	{
		RemoveEntity(extraWearable);
	}

	extraWearable = GetEntPropEnt(weapon, Prop_Send, "m_hExtraWearableViewModel");
	if (extraWearable != -1 && IsValidEntity(extraWearable))
	{
		RemoveEntity(extraWearable);
	}

	RemoveEntity(weapon);
}

bool LookupNameByDef(IntMap mapByDef, int defindex, char[] buffer, int maxlen)
{
	if (mapByDef == null)
		return false;

	return mapByDef.GetString(defindex, buffer, maxlen);
}

int LookupDefByName(StringMap map, const char[] name)
{
	if (map == null)
		return -1;

	int defindex;
	if (map.GetValue(name, defindex))
		return defindex;

	return -1;
}

/* Natives */
int Native_FindItemByDefIndex(Handle plugin, int numParams)
{
	char name[64];
	if (LookupNameByDef(g_hItemsByDef, GetNativeCell(1), name, name.size))
	{
		SetNativeString(2, name, GetNativeCell(3));
		return true;
	}

	SetNativeString(2, "", GetNativeCell(3));
	return false;
}

int Native_FindAttributeByDefIndex(Handle plugin, int numParams)
{
	char name[64];
	if (LookupNameByDef(g_hAttributesByDef, GetNativeCell(1), name, name.size))
	{
		SetNativeString(2, name, GetNativeCell(3));
		return true;
	}

	SetNativeString(2, "", GetNativeCell(3));
	return false;
}

int Native_FindItemByName(Handle plugin, int numParams)
{
	char name[64];
	GetNativeString(1, name, name.size);
	return LookupDefByName(g_hItems, name);
}

int Native_FindAttributeByName(Handle plugin, int numParams)
{
	char name[64];
	GetNativeString(1, name, name.size);
	return LookupDefByName(g_hAttributes, name);
}

int Native_GetClassName(Handle plugin, int numParams)
{
	int defindex = GetNativeCell(1);
	int maxlen = GetNativeCell(3);

	char classname[64];
	if (g_hItemClasses != null && g_hItemClasses.GetString(defindex, classname, classname.size))
	{
		SetNativeString(2, classname, maxlen);
		return true;
	}

	SetNativeString(2, "", maxlen);
	return false;
}

int Native_GiveNamedItem(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);

	char itemName[64];
	GetNativeString(2, itemName, itemName.size);

	char itemClass[64];
	if (numParams >= 3)
	{
		GetNativeString(3, itemClass, itemClass.size);
	}

	int defindex = -1;
	if (numParams >= 4)
	{
		defindex = GetNativeCell(4);
	}

	if (client <= 0 || client > MaxClients || !IsClientInGame(client))
		return -1;

	if (itemName[0] == '\0')
		return -1;

	/* Resolve the item's defindex. */
	if (defindex < 0)
	{
		defindex = LookupDefByName(g_hItems, itemName);
		if (g_Convars[debug_prints].BoolValue)
		{
			CPrintToChat(client, "[\x03tf2itemschema\x01 | \x05%s\x01] defindex: \x04%d", itemName, defindex);
		}
		if (defindex < 0)
			return -1;
	}

	char classname[64];
	if (itemClass[0] != '\0')
	{
		strcopy(classname, classname.size, itemClass);
	}
	else if (g_hItemClasses == null || !g_hItemClasses.GetString(defindex, classname, classname.size))
	{
		strcopy(classname, classname.size, itemName);
		for (int i = 0; classname[i] != '\0'; i++)
		{
			classname[i] = CharToLower(classname[i]);
		}
	}

	int class = GetEntProp(client, Prop_Send, "m_iClass");
	if (StrEqual(classname, "saxxy"))
	{
		switch (class)
		{
			case 1: strcopy(classname, classname.size, "tf_weapon_bat");
			case 3: strcopy(classname, classname.size, "tf_weapon_shovel");
			//case 7: strcopy(classname, classname.size, "tf_weapon_fireaxe");
			case 4: strcopy(classname, classname.size, "tf_weapon_bottle");
			//case 6: strcopy(classname, classname.size, "tf_weapon_fireaxe");
			case 9: strcopy(classname, classname.size, "tf_weapon_wrench");
			case 5: strcopy(classname, classname.size, "tf_weapon_bonesaw");
			case 2: strcopy(classname, classname.size, "tf_weapon_club");
			case 8: strcopy(classname, classname.size, "tf_weapon_knife");
			case 10:
			{
				if (strcmp(g_GameDir, "tf2classified") == 0)
				{
					strcopy(classname, classname.size, "tf2c_weapon_umbrella");
				}
				else
				{
					strcopy(classname, classname.size, "tf_weapon_fireaxe");
				}
			}
			default: strcopy(classname, classname.size, "tf_weapon_fireaxe");
		}
	}
	else if (StrEqual(classname, "tf_weapon_shotgun"))
	{
		switch (class)
		{
			case 3: strcopy(classname, classname.size, "tf_weapon_shotgun_soldier");
			case 7: strcopy(classname, classname.size, "tf_weapon_shotgun_pyro");
			case 6: strcopy(classname, classname.size, "tf_weapon_shotgun_hwg");
			default: strcopy(classname, classname.size, "tf_weapon_shotgun_primary");
		}
	}

	if (g_Convars[debug_prints].BoolValue)
		CPrintToChat(client, "[\x03tf2itemschema\x01 | \x05%s\x01] classname: \x04%s", itemName, classname);

	ArrayList loadout = new ArrayList();
	for (int i = 0; i < MAX_WEAPONS; i++)
	{
		int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i);
		if (weapon == -1 || !IsValidEntity(weapon))
			continue;

		loadout.Push(weapon);
	}

	int entity = CreateEntityByName(classname);
	if (entity == -1)
	{
		if (g_Convars[debug_prints].BoolValue)
			CPrintToChat(client, "[\x03tf2itemschema\x01 | \x05%s\x01] Failed to create '\x04%s\x01' entity.", itemName, classname);
		
		delete loadout;
		return -1;
	}

	SetEntProp(entity, Prop_Send, "m_iItemDefinitionIndex", defindex);
	SetEntProp(entity, Prop_Send, "m_iEntityLevel", 0);
	SetEntProp(entity, Prop_Send, "m_bInitialized", 1);
	SetEntProp(entity, Prop_Send, "m_bValidatedAttachedEntity", 1);
	SetEntPropEnt(entity, Prop_Data, "m_hOwner", client);
	
	if (g_Convars[debug_prints].BoolValue)
		CPrintToChat(client, "[\x03tf2itemschema\x01 | \x05%s\x01] Created entity \x04%d\x01 with: defindex \x04%d\x01, classname \x04%s\x01, level \x04%d\x01, initialized \x04%d\x01, validated \x04%d\x01, owner \x04%N", itemName, entity, GetEntProp(entity, Prop_Send, "m_iItemDefinitionIndex"), classname, GetEntProp(entity, Prop_Send, "m_iEntityLevel"), GetEntProp(entity, Prop_Send, "m_bInitialized"), GetEntProp(entity, Prop_Send, "m_bValidatedAttachedEntity"), GetEntPropEnt(entity, Prop_Data, "m_hOwner"));

	char scriptFile[PLATFORM_MAX_PATH];
	FormatEx(scriptFile, scriptFile.size, "scripts/%s.txt", classname);
	
	if (g_Convars[debug_prints].BoolValue)
		CPrintToChat(client, "[\x03tf2itemschema\x01 | \x05%s\x01] Looking for script file: \x04%s\x01", itemName, scriptFile);

	KeyValues kv = new KeyValues("WeaponData");
	if (kv.ImportFromFile(scriptFile))
	{
		int clipSize = kv.GetNum("clip_size", -1);
		if (clipSize == -1)
		{
			clipSize = kv.GetNum("default_clip", -1);
		}

		if (clipSize != -1)
		{
			SetEntProp(entity, Prop_Send, "m_iClip1", clipSize);
		}

		int maxAmmo = kv.GetNum("MaxAmmo", -1);

		char primaryAmmo[32], secondaryAmmo[32];
		kv.GetString("primary_ammo", primaryAmmo, primaryAmmo.size, "None");
		kv.GetString("secondary_ammo", secondaryAmmo, secondaryAmmo.size, "None");

		if (maxAmmo != -1)
		{
			if (strcmp(primaryAmmo, "None") != 0)
			{
				if (strcmp(primaryAmmo, "TF_AMMO_PRIMARY") == 0)
				{
					SetEntProp(client, Prop_Data, "m_iAmmo", maxAmmo, 4, TF_AMMO_PRIMARY);
				}
			}
			if (strcmp(secondaryAmmo, "None") != 0)
			{
				if (strcmp(secondaryAmmo, "TF_AMMO_SECONDARY") == 0)
				{
					SetEntProp(client, Prop_Data, "m_iAmmo", maxAmmo, 4, TF_AMMO_SECONDARY);
				}
			}
		}
	}
	delete kv;

	DispatchSpawn(entity);

	EquipPlayerWeapon(client, entity);

	if (g_Convars[debug_prints].BoolValue)
		CPrintToChat(client, "[\x03tf2itemschema\x01] Gave item: \x05%s\x01", itemName);

	for (int i = 0; i < loadout.Length; i++)
	{
		int oldWeapon = loadout.Get(i);

		bool equipped = false;
		for (int j = 0; j < 48 && !equipped; j++)
		{
			if (GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", j) == oldWeapon)
			{
				equipped = true;
			}
		}

		if (!equipped && IsValidEntity(oldWeapon))
		{
			int extraWearable = GetEntPropEnt(oldWeapon, Prop_Send, "m_hExtraWearable");
			if (extraWearable != -1 && IsValidEntity(extraWearable))
			{
				RemoveEntity(extraWearable);
			}

			extraWearable = GetEntPropEnt(oldWeapon, Prop_Send, "m_hExtraWearableViewModel");
			if (extraWearable != -1 && IsValidEntity(extraWearable))
			{
				RemoveEntity(extraWearable);
			}

			RemoveEntity(oldWeapon);
			
			if (g_Convars[debug_prints].BoolValue)
				CPrintToChat(client, "[\x03tf2itemschema\x01] Removed old weapon: \x05%s\x01", itemName);
		}
	}

	delete loadout;
	return entity;
}

int Native_RemoveItem(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);

	char itemName[64];
	GetNativeString(2, itemName, itemName.size);

	if (client <= 0 || client > MaxClients || !IsClientInGame(client))
		return false;

	int defindex = LookupDefByName(g_hItems, itemName);
	if (defindex < 0)
		return false;

	for (int i = 0; i < 48; i++)
	{
		int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i);
		if (weapon == -1 || !IsValidEntity(weapon))
			continue;

		if (GetEntProp(weapon, Prop_Send, "m_iItemDefinitionIndex") != defindex)
			continue;

		RemoveWeaponFromPlayer(client, weapon);
		return true;
	}

	return false;
}

int Native_RemoveAllItems(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);

	if (client <= 0 || client > MaxClients || !IsClientInGame(client))
		return false;

	bool removed = false;
	for (int i = 0; i < 48; i++)
	{
		int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i);
		if (weapon == -1 || !IsValidEntity(weapon))
			continue;

		RemoveWeaponFromPlayer(client, weapon);
		removed = true;
	}

	return removed;
}

int Native_GetPlayerWeapons(Handle plugin, int numParams)
{
	int client = GetNativeCell(1);

	if (client <= 0 || client > MaxClients || !IsClientInGame(client))
	{
		ThrowNativeError(SP_ERROR_NATIVE, "Invalid client (%d)", client);
	}

	bool useNames = GetNativeCell(2);

	ArrayList weapons = new ArrayList(useNames ? 64 : 1);

	char name[64];
	for (int i = 0; i < 48; i++)
	{
		int weapon = GetEntPropEnt(client, Prop_Send, "m_hMyWeapons", i);
		if (weapon == -1 || !IsValidEntity(weapon))
			continue;

		int defindex = GetEntProp(weapon, Prop_Send, "m_iItemDefinitionIndex");

		if (useNames)
		{
			if (defindex < 0 || !LookupNameByDef(g_hItemsByDef, defindex, name, name.size))
			{
				IntToString(defindex, name, name.size);
			}

			weapons.PushString(name);
		}
		else
		{
			weapons.Push(defindex);
		}
	}

	return weapons;
}