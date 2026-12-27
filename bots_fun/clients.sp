public void OnClientPutInServer(int client)
{
    if (IsFakeClient(client))
    {
        SDKHook(client, SDKHook_CanBeAutobalanced, CanBeAutoBalanced);
        MaintainBotQuota();
    }
}

public void OnClientDisconnect(int client)
{
    if (IsFakeClient(client))
        MaintainBotQuota();
}