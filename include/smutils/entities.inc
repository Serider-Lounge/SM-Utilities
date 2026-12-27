#include <sdktools>

/**
 * https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/public/const.h
 */
enum
{
	COLLISION_GROUP_NONE,
	COLLISION_GROUP_DEBRIS,			// Collides with nothing but world and static stuff
	COLLISION_GROUP_DEBRIS_TRIGGER, // Same as debris, but hits triggers
	COLLISION_GROUP_INTERACTIVE_DEBRIS,	// Collides with everything except other interactive debris or debris
	COLLISION_GROUP_INTERACTIVE,	// Collides with everything except interactive debris or debris
	COLLISION_GROUP_PLAYER,
	COLLISION_GROUP_BREAKABLE_GLASS,
	COLLISION_GROUP_VEHICLE,
	COLLISION_GROUP_PLAYER_MOVEMENT,  // For HL2, same as COLLISION_GROUP_PLAYER; for TF2, this filters out other players and CBaseObjects
	COLLISION_GROUP_NPC,			// Generic NPC group
	COLLISION_GROUP_IN_VEHICLE,		// for any entity inside a vehicle
	COLLISION_GROUP_WEAPON,			// for any weapons that need collision detection
	COLLISION_GROUP_VEHICLE_CLIP,	// vehicle clip brush to restrict vehicle movement
	COLLISION_GROUP_PROJECTILE,		// Projectiles!
	COLLISION_GROUP_DOOR_BLOCKER,	// Blocks entities not permitted to get near moving doors
	COLLISION_GROUP_PASSABLE_DOOR,	// Doors that the player shouldn't collide with
	COLLISION_GROUP_DISSOLVING,		// Things that are dissolving are in this group
	COLLISION_GROUP_PUSHAWAY,		// Nonsolid on client and server, pushaway in player code

	COLLISION_GROUP_NPC_ACTOR,		// Used so NPCs in scripts ignore the player.
	COLLISION_GROUP_NPC_SCRIPTED,	// USed for NPCs in scripts that should not collide with each other

    // Team Fortress 2
    TFCOLLISION_GROUP_GRENADES,
    TFCOLLISION_GROUP_OBJECT,
    TFCOLLISION_GROUP_OBJECT_SOLIDTOPLAYERMOVEMENT,
    TFCOLLISION_GROUP_COMBATOBJECT,
    TFCOLLISION_GROUP_ROCKETS,
    TFCOLLISION_GROUP_RESPAWNROOMS,
    TFCOLLISION_GROUP_PUMPKIN_BOMB,
    TFCOLLISION_GROUP_ROCKET_BUT_NOT_WITH_OTHER_ROCKETS
}

enum
{
	SOLID_NONE			= 0,	// no solid model
	SOLID_BSP			= 1,	// a BSP tree
	SOLID_BBOX			= 2,	// an AABB
	SOLID_OBB			= 3,	// an OBB (not implemented yet)
	SOLID_OBB_YAW		= 4,	// an OBB, constrained so that it can only yaw
	SOLID_CUSTOM		= 5,	// Always call into the entity for tests
	SOLID_VPHYSICS		= 6,	// solid vphysics object, get vcollide from the model and collide with that
	SOLID_LAST
}

enum
{
	FSOLID_CUSTOMRAYTEST		= 0x0001,	// Ignore solid type + always call into the entity for ray tests
	FSOLID_CUSTOMBOXTEST		= 0x0002,	// Ignore solid type + always call into the entity for swept box tests
	FSOLID_NOT_SOLID			= 0x0004,	// Are we currently not solid?
	FSOLID_TRIGGER				= 0x0008,	// This is something may be collideable but fires touch functions
											// even when it's not collideable (when the FSOLID_NOT_SOLID flag is set)
	FSOLID_NOT_STANDABLE		= 0x0010,	// You can't stand on this
	FSOLID_VOLUME_CONTENTS		= 0x0020,	// Contains volumetric contents (like water)
	FSOLID_FORCE_WORLD_ALIGNED	= 0x0040,	// Forces the collision rep to be world-aligned even if it's SOLID_BSP or SOLID_VPHYSICS
	FSOLID_USE_TRIGGER_BOUNDS	= 0x0080,	// Uses a special trigger bounds separate from the normal OBB
	FSOLID_ROOT_PARENT_ALIGNED	= 0x0100,	// Collisions are defined in root parent's local coordinate space
	FSOLID_TRIGGER_TOUCH_DEBRIS	= 0x0200,	// This trigger will touch debris objects

	FSOLID_MAX_BITS	= 10
}

enum
{
	EF_BONEMERGE			= 0x001,	// Performs bone merge on client side
	EF_BRIGHTLIGHT 			= 0x002,	// DLIGHT centered at entity origin
	EF_DIMLIGHT 			= 0x004,	// player flashlight
	EF_NOINTERP				= 0x008,	// don't interpolate the next frame
	EF_NOSHADOW				= 0x010,	// Don't cast no shadow
	EF_NODRAW				= 0x020,	// don't draw entity
	EF_NORECEIVESHADOW		= 0x040,	// Don't receive no shadow
	EF_BONEMERGE_FASTCULL	= 0x080,	// For use with EF_BONEMERGE. If this is set, then it places this ent's origin at its
										// parent and uses the parent's bbox + the max extents of the aiment.
										// Otherwise, it sets up the parent's bones every frame to figure out where to place
										// the aiment, which is inefficient because it'll setup the parent's bones even if
										// the parent is not in the PVS.
	EF_ITEM_BLINK			= 0x100,	// blink an item so that the user notices it.
	EF_PARENT_ANIMATES		= 0x200,	// always assume that the parent entity is animating
	EF_MAX_BITS = 10
}

enum
{
    LIFE_ALIVE, // alive
    LIFE_DYING, // playing death animation or still falling off of a ledge waiting to hit ground
    LIFE_DEAD,  // dead. lying still.
    LIFE_RESPAWNABLE,
    LIFE_DISCARDBODY
}

class Entity
{
    private int index_;

    Entity(int index)
    {
        this.index_ = index;
    }

    property int index
    {
        get()
        {
            return this.index_;
        }
    }

    property int ref
    {
        get()
        {
            return EntIndexToEntRef(this.index_);
        }
    }
    property int owner
    {
        get()
        {
            static const char sendProps[][] =
            {
                "m_hOwnerEntity",
                "m_hBuilder",
                "m_hLauncher"
            };

            static const char dataProps[][] =
            {
                "m_hOwner",
                "m_hThrower"
            };

            int owner = this.index_;
            bool changed = true;

            while (changed)
            {
                changed = false;

                for (let i = 0; i < sendProps.size; i++)
                {
                    if (HasEntProp(owner, Prop_Send, sendProps[i]))
                    {
                        let parent = GetEntPropEnt(owner, Prop_Send, sendProps[i]);
                        if (parent != -1 && parent != owner)
                        {
                            owner = parent;
                            changed = true;
                            break;
                        }
                    }
                }

                if (changed)
                    continue;

                for (let i = 0; i < dataProps.size; i++)
                {
                    if (HasEntProp(owner, Prop_Data, dataProps[i]))
                    {
                        let parent = GetEntPropEnt(owner, Prop_Data, dataProps[i]);
                        if (parent != -1 && parent != owner)
                        {
                            owner = parent;
                            changed = true;
                            break;
                        }
                    }
                }
            }

            return owner;
        }
    }

    property int team
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Data, "m_iTeamNum");
        }
        set(int value)
        {
            SetEntProp(this.index_, Prop_Data, "m_iTeamNum", value);
        }
    }

    property int skin
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Send, "m_nSkin");
        }
        set(int value)
        {
            SetEntProp(this.index_, Prop_Send, "m_bForcedSkin", 1);
            SetEntProp(this.index_, Prop_Send, "m_nForcedSkin", value);
        }
    }

    property float gravity
    {
        get()
        {
            return GetEntPropFloat(this.index_, Prop_Send, "m_flGravity");
        }
        set(float value)
        {
            SetEntPropFloat(this.index_, Prop_Send, "m_flGravity", value);
        }
    }

    property float scale
    {
        get()
        {
            return GetEntPropFloat(this.index_, Prop_Send, "m_flModelScale");
        }
        set(float value)
        {
            SetEntPropFloat(this.index_, Prop_Send, "m_flModelScale", value);
        }
    }

    property int render_color
    {
        get()
        {
            int red, green, blue, alpha;
            GetEntityRenderColor(this.index_, red, green, blue, alpha);
            return (red << 16) | (green << 8) | blue;
        }
        set(int color)
        {
            int red = (color >> 16) & 0xFF;
            int green = (color >> 8) & 0xFF;
            int blue = color & 0xFF;
            SetEntityRenderColor(this.index_, red, green, blue, 255);
        }
    }

    property int health
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Send, "m_iHealth");
        }
        set(int value)
        {
            SetEntProp(this.index_, Prop_Send, "m_iHealth", value);
        }
    }

    property int max_health
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Data, "m_iMaxHealth");
        }
        set(int value)
        {
            SetEntProp(this.index_, Prop_Data, "m_iMaxHealth", value);
        }
    }

    property int armor
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Data, "m_ArmorValue");
        }
        set(int value)
        {
            SetEntProp(this.index_, Prop_Data, "m_ArmorValue", value);
        }
    }

    property int max_armor
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Data, "m_iMaxArmor");
        }
        set(int value)
        {
            SetEntProp(this.index_, Prop_Data, "m_iMaxArmor", value);
        }
    }

    property int hidehud
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Send, "m_iHideHUD");
        }
        set(int value)
        {
            SetEntProp(this.index_, Prop_Send, "m_iHideHUD", value);
        }
    }

    property int collision_group
    {
        get()
        {
            return GetEntProp(this.index_, Prop_Data, "m_CollisionGroup");
        }
        set(int value)
        {
            SetEntityCollisionGroup(this.index_, value);
        }
    }

    bool IsValid()
    {
        return IsValidEntity(this.index_);
    }

    bool AcceptInput(const char[] input)
    {
        return AcceptEntityInput(this.index_, input);
    }

    char[] GetClassname()
    {
        char buffer[128];
        GetEntityClassname(this.index_, buffer, sizeof(buffer));

        int size = strlen(buffer) + 1;
        char[] classname = new char[size];
        strcopy(classname, classname.size, buffer);
        return classname;
    }

    void SetModel(const char[] model_name)
    {
        SetEntityModel(this.index_, model_name);
    }

    bool GetModelName(char[] buffer, int maxlen)
    {
        return GetEntPropString(this.index_, Prop_Data, "m_ModelName", buffer, maxlen);
    }

    bool Spawn()
    {
        return DispatchSpawn(this.index_);
    }

    void Activate()
    {
        ActivateEntity(this.index_);
    }

    void Remove()
    {
        RemoveEntity(this.index_);
    }

    void Teleport(const float origin[3] = NULL_VECTOR, const float angles[3] = NULL_VECTOR, const float velocity[3] = NULL_VECTOR)
    {
        TeleportEntity(this.index_, origin, angles, velocity);
    }

    void GetOrigin(float vec[3])
    {
        GetEntPropVector(this.index_, Prop_Send, "m_vecOrigin", vec);
    }

    void SetOrigin(const float vec[3])
    {
        SetEntPropVector(this.index_, Prop_Send, "m_vecOrigin", vec);
    }

    bool AcceptInputInt(const char[] input, int value)
    {
        SetVariantInt(value);
        return AcceptEntityInput(this.index_, input);
    }

    bool AcceptInputString(const char[] input, const char[] value)
    {
        SetVariantString(value);
        return AcceptEntityInput(this.index_, input);
    }

    int GetProp(PropType type, const char[] prop, int size = 4, int element = 0)
    {
        return GetEntProp(this.index_, type, prop, size, element);
    }

    void SetProp(PropType type, const char[] prop, any value, int size = 4, int element = 0)
    {
        SetEntProp(this.index_, type, prop, value, size, element);
    }

    float GetPropFloat(PropType type, const char[] prop, int element = 0)
    {
        return GetEntPropFloat(this.index_, type, prop, element);
    }

    void SetPropFloat(PropType type, const char[] prop, float value, int element = 0)
    {
        SetEntPropFloat(this.index_, type, prop, value, element);
    }

    int GetPropEnt(PropType type, const char[] prop, int element = 0)
    {
        return GetEntPropEnt(this.index_, type, prop, element);
    }

    void GetPropVector(PropType type, const char[] prop, float vec[3], int element = 0)
    {
        GetEntPropVector(this.index_, type, prop, vec, element);
    }

    void SetPropVector(PropType type, const char[] prop, const float vec[3], int element = 0)
    {
        SetEntPropVector(this.index_, type, prop, vec, element);
    }

    int GetPropString(PropType type, const char[] prop, char[] buffer, int maxlen, int element = 0)
    {
        return GetEntPropString(this.index_, type, prop, buffer, maxlen, element);
    }

    int SetPropString(PropType type, const char[] prop, const char[] buffer, int element = 0)
    {
        return SetEntPropString(this.index_, type, prop, buffer, element);
    }
}

/**
 * Checks if a team is active.
 * @note This function should not be called before OnMapStart.
 * 
 * @param team  Team index.
 * @return      True if the team is active, false otherwise.
 */
stock bool IsTeamActive(int team)
{
    static bool supported = false;

    if (!supported)
    {
        supported = FindSendPropInfo("CTFGameRulesProxy", "m_iTeamsActive") > 0;
    }

    if (supported)
    {
        return view_as<bool>(GameRules_GetProp("m_iTeamsActive") & (1 << (team - 2)));
    }

    static int teamCount = 0;
    
    if (teamCount == 0)
    {
        teamCount = GetTeamCount();
    }

    return team > 1 && team < teamCount;
}

/**
 * Returns the total number of active teams in a game.
 * @note This function should not be called before OnMapStart.
 *
 * @return  Total number of active teams.
 */
stock int GetActiveTeamCount()
{
    static bool supported = false;

    if (!supported)
    {
        supported = FindSendPropInfo("CTFGameRulesProxy", "m_iTeamsActive") > 0;
    }

    static int teamCount = 0;

    if (teamCount == 0)
    {
        teamCount = GetTeamCount();
    }

    if (supported)
    {
        int count = 0;
        for (let i = 2; i < teamCount; i++)
        {
            if (IsTeamActive(i))
                count++;
        }
        return count;
    }

    return teamCount - 2;
}

/**
 * Checks if an entity is stuck.
 * 
 * @param entity    Entity index.
 * @return          True if the entity is stuck, false otherwise.
 */
stock bool IsEntityStuck(int entity)
{
	float origin[3], mins[3], maxs[3];

    let ent = new Entity(entity);
    ent.GetPropVector(Prop_Send, "m_vecOrigin", origin);
    ent.GetPropVector(Prop_Send, "m_vecMins", mins);
    ent.GetPropVector(Prop_Send, "m_vecMaxs", maxs);

    TR_TraceHullFilter(origin, origin, mins, maxs, MASK_SOLID, TR_FilterSelf, entity);
	return TR_DidHit();
}

static bool TR_FilterSelf(int entity, int contentsMask, int other)
{
	return entity != other;
}

/**
 * Displays a text message above an entity using a point_worldtext.
 *
 * @param entity    Entity index to display text above.
 * @param color     Text color as an array of 4 integers (RGBA).
 * @param message   Text message to display.
 * @param font      Font to use for the text.
 * @param offset    Offset from the entity's origin to display the text at.
 * @param size      Text size.
 * @param parent    Parent attachment for the text.
 * @return          Entity index of the created point_worldtext, or -1 on failure.
 */
stock int DisplayText(int entity, int color[4] = {255, 255, 255, 255}, const char[] message = "", int font = 0, float offset[3] = {0.0, 0.0, 0.0}, int size = 8, const char[] parent = "head")
{
    let ent = new Entity(entity);
    if (!ent.IsValid())
        return -1;

    ent = new Entity(CreateEntityByName("point_worldtext"));
    if (ent.index == -1)
        return -1;

    char colorString[32];
    Format(colorString, colorString.size, "%d %d %d %d", color[0], color[1], color[2], color[3]);

    DispatchKeyValue(ent.index, "message", message);

    char fontString[16];
    IntToString(font, fontString, fontString.size);
    DispatchKeyValue(ent.index, "font", fontString);

    char textsize[16];
    IntToString(size, textsize, textsize.size);
    DispatchKeyValue(ent.index, "textsize", textsize);
    DispatchKeyValue(ent.index, "orientation", "1");

    float origin[3];
    ent.GetOrigin(origin);
    origin[0] += offset[0];
    origin[1] += offset[1];
    origin[2] += offset[2];
    ent.Teleport(origin);

    ent.Spawn();
    ent.Activate();

    ent.AcceptInputString("SetColor", colorString);

    SetVariantString("!activator");
    AcceptEntityInput(ent.index, "SetParent", entity);

    if (entity > 0 && entity <= MaxClients)
    {
        SetVariantString(parent);
        AcceptEntityInput(ent.index, "SetParentAttachmentMaintainOffset");
    }

    return ent.index;
}

/**
 * Attaches a 'env_entity_glow' entity to a parent entity with an arbitrary color.
 *
 * @param entity    Parent entity index.
 * @param color     Glow color as an array of 4 integers (RGBA).
 * @param mode      Glow mode (0 = Always, 1 = When occluded, 2 = When visible).
 * @param style     Glow style (0 = Outline, 1 = Halo).
 * @return          env_entity_glow entity index.
 */
stock int Glow(int entity, int color[4] = {255, 255, 255, 255}, int mode = 0, int style = 0)
{
    let parent = new Entity(entity);

    char targetname_old[64];
    parent.GetPropString(Prop_Data, "m_iName", targetname_old, targetname_old.size);

    char classname[128];
    GetEntityClassname(parent.index, classname, sizeof(classname));
    
    char targetname[128];
    Format(targetname, targetname.size, "%s%i", classname, entity);
    DispatchKeyValue(entity, "targetname", targetname);

    let env_entity_glow = new Entity(CreateEntityByName("env_entity_glow"));
    DispatchKeyValue(env_entity_glow.index, "target", targetname);
    env_entity_glow.Spawn();

    SetVariantString("!activator");
    AcceptEntityInput(env_entity_glow.index, "SetParent", entity, env_entity_glow.index);

    SetVariantColor(color);
    env_entity_glow.AcceptInput("SetGlowColor");
    env_entity_glow.AcceptInputInt("Mode", mode);
    env_entity_glow.AcceptInputInt("SetGlowStyle", style);
    env_entity_glow.AcceptInput("Enable");

    parent.SetPropString(Prop_Data, "m_iName", targetname_old);

    return env_entity_glow.index;
}