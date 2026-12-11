# Two fixes taken from newer SQUID releases, applied to the SQUID v3.0 we run (James, 11 Dec 2026: "let's do 1. and 2."
# from the review of SQUID v3.0 to v3.4.7, thread "Review SQUID bot updates we're missing"; no full update).
#
#  1. No world crash when a character's load fails (SQUID 3.4.2, commit 56e62560). Player::LoadFromDB gives up before
#     the player's update fields exist when the character is banned or belongs to another account; SQUID's
#     OnDestructPlayer then read the GUID of that empty player and crashed the world server (access violation in
#     Object::GetGuidValue). It now leaves at once for a player with no name, which only such a player has.
#  2. One statement per bot timer save (SQUID 3.2.2, commit bdd74ded, upstream's fix for database deadlocks). Each bot's timers (the
#     playerbots_random_bots rows) were saved as a DELETE then an INSERT in one transaction, and hundreds of bots
#     logging in together made those transactions deadlock on the table's indexes (MySQL error 1213). Now one
#     INSERT ... ON DUPLICATE KEY UPDATE, on a table kept to one row per (owner, bot, event).
#     With one playerbots database worker (the default) those transactions already run one at a time, so here the
#     gain is mainly one round trip instead of four per save during the login burst.
#     Upstream ships that key as a bot-database SQL update, which our build does not install. So at start-up, before
#     the world runs (RandomPlayerbotMgr::Init), the server checks for the key and, when it is missing, removes
#     duplicate rows (keeping the newest of each) and adds it, once, waiting at most 10 s for a table lock; the key
#     then stays for good. If adding it fails, saves keep the old DELETE then INSERT, as before. The start-up log
#     line "Playerbots: random bot events written ..." says which.
#     To undo on the database: ALTER TABLE playerbots_random_bots DROP KEY owner_bot_event (the old code works with
#     or without it).
#
# Always on, no setting. Run by the build from the workspace root, after 20-bots.ps1 and A2. Throws if an anchor is
# gone. Listed in CHANGES.md.
$ErrorActionPreference = 'Stop'

function Edit-Squid($file, $anchor, $replacement, $what) {
    $text = (Get-Content $file -Raw) -replace "`r`n", "`n"
    if (([regex]::Matches($text, [regex]::Escape($anchor))).Count -ne 1) {
        throw "SQUID changed: $what was not found exactly once in $file"
    }
    Set-Content $file $text.Replace($anchor, $replacement.Replace("`r`n", "`n")) -NoNewline
}

Write-Host "Patch: SQUID fixes from 3.2.2 and 3.4.2 (no crash on a failed character load, no random bot event deadlocks)"

# 1. OnDestructPlayer leaves a player whose load from the database failed.
Edit-Squid 'core/modules/mod-playerbots/src/Script/Playerbots.cpp' @'
    void OnDestructPlayer(Player* player) override
    {
        PlayerbotAI* botAI = PlayerbotsMgr::instance().GetPlayerbotAI(player);
'@ @'
    void OnDestructPlayer(Player* player) override
    {
        // Wildcard (patch A9, SQUID 3.4.2): a player whose load from the database failed has no update fields and
        // no name, and never got a botAI or a PlayerbotMgr; reading its GUID crashed the world server.
        if (!player || player->GetName().empty())
            return;

        PlayerbotAI* botAI = PlayerbotsMgr::instance().GetPlayerbotAI(player);
'@ 'the start of OnDestructPlayer'

# 2a. At start-up, before the world runs: the unique key owner_bot_event, added once if missing.
Edit-Squid 'core/modules/mod-playerbots/src/Bot/RandomPlayerbotMgr.cpp' @'
void RandomPlayerbotMgr::Init()
{
'@ @'
static bool wcEventKey = false;

static void WildcardEnsureRandomBotEventKey()
{
    static bool tried = false;
    if (tried)
        return;
    tried = true;
    auto hasKey = []()
    {
        return PlayerbotsDatabase.Query(
                   "SELECT 1 FROM information_schema.statistics WHERE table_schema = DATABASE() AND "
                   "table_name = 'playerbots_random_bots' AND index_name = 'owner_bot_event'") != nullptr;
    };
    wcEventKey = hasKey();
    if (!wcEventKey)
    {
        PlayerbotsDatabase.DirectExecute("SET SESSION lock_wait_timeout = 10");
        PlayerbotsDatabase.DirectExecute(
            "DELETE r1 FROM playerbots_random_bots r1 JOIN playerbots_random_bots r2 ON r1.owner = r2.owner AND "
            "r1.bot = r2.bot AND r1.event <=> r2.event AND r1.id < r2.id");
        PlayerbotsDatabase.DirectExecute(
            "ALTER TABLE playerbots_random_bots ADD UNIQUE KEY owner_bot_event (owner, bot, event)");
        PlayerbotsDatabase.DirectExecute("SET SESSION lock_wait_timeout = DEFAULT");
        wcEventKey = hasKey();
    }
    LOG_INFO("server.loading", "Playerbots: random bot events written {}", wcEventKey ?
             "in one statement (unique key owner_bot_event)" :
             "by DELETE then INSERT (the unique key owner_bot_event could not be added)");
}

void RandomPlayerbotMgr::Init()
{
'@ 'the start of RandomPlayerbotMgr::Init'

Edit-Squid 'core/modules/mod-playerbots/src/Bot/RandomPlayerbotMgr.cpp' @'
    PlayerbotsDatabase.Execute("DELETE FROM playerbots_random_bots WHERE event = 'add'");
'@ @'
    WildcardEnsureRandomBotEventKey();  // Wildcard (patch A9)
    PlayerbotsDatabase.Execute("DELETE FROM playerbots_random_bots WHERE event = 'add'");
'@ 'the add-event clean-up in RandomPlayerbotMgr::Init'

# 2b. SetEventValue writes one statement once the table has its (owner, bot, event) key.
Edit-Squid 'core/modules/mod-playerbots/src/Bot/RandomPlayerbotMgr.cpp' @'
                                         std::string const& data)
{
    PlayerbotsDatabaseTransaction trans = PlayerbotsDatabase.BeginTransaction();

    PlayerbotsDatabasePreparedStatement* stmt =
        PlayerbotsDatabase.GetPreparedStatement(PLAYERBOTS_DEL_RANDOM_BOTS_BY_OWNER_AND_EVENT);
    stmt->SetData(0, 0);
    stmt->SetData(1, bot);
    stmt->SetData(2, event.c_str());
    trans->Append(stmt);

    if (value)
    {
        stmt = PlayerbotsDatabase.GetPreparedStatement(PLAYERBOTS_INS_RANDOM_BOTS);
        stmt->SetData(0, 0);
        stmt->SetData(1, bot);
        stmt->SetData(2, NowSeconds());
        stmt->SetData(3, validIn);
        stmt->SetData(4, event.c_str());
        stmt->SetData(5, value);

        if (!data.empty())
            stmt->SetData(6, data.c_str());
        else
            stmt->SetData(6);  // NULL

        trans->Append(stmt);
    }

    PlayerbotsDatabase.CommitTransaction(trans);
'@ @'
                                         std::string const& data)
{
    // Wildcard (patch A9, SQUID 3.2.2): one statement instead of a DELETE then an INSERT once the table has the unique
    // key owner_bot_event (WildcardEnsureRandomBotEventKey, at start-up).
    if (!wcEventKey)
    {
        PlayerbotsDatabaseTransaction trans = PlayerbotsDatabase.BeginTransaction();
        PlayerbotsDatabasePreparedStatement* stmt =
            PlayerbotsDatabase.GetPreparedStatement(PLAYERBOTS_DEL_RANDOM_BOTS_BY_OWNER_AND_EVENT);
        stmt->SetData(0, 0);
        stmt->SetData(1, bot);
        stmt->SetData(2, event.c_str());
        trans->Append(stmt);
        if (value)
        {
            stmt = PlayerbotsDatabase.GetPreparedStatement(PLAYERBOTS_INS_RANDOM_BOTS);
            stmt->SetData(0, 0);
            stmt->SetData(1, bot);
            stmt->SetData(2, NowSeconds());
            stmt->SetData(3, validIn);
            stmt->SetData(4, event.c_str());
            stmt->SetData(5, value);
            if (!data.empty())
                stmt->SetData(6, data.c_str());
            else
                stmt->SetData(6);  // NULL
            trans->Append(stmt);
        }
        PlayerbotsDatabase.CommitTransaction(trans);
    }
    else if (!value)
    {
        PlayerbotsDatabasePreparedStatement* stmt =
            PlayerbotsDatabase.GetPreparedStatement(PLAYERBOTS_DEL_RANDOM_BOTS_BY_OWNER_AND_EVENT);
        stmt->SetData(0, 0);
        stmt->SetData(1, bot);
        stmt->SetData(2, event.c_str());
        PlayerbotsDatabase.Execute(stmt);
    }
    else
    {
        std::string safeEvent = event;
        PlayerbotsDatabase.EscapeString(safeEvent);
        std::string safeData = data;
        if (!safeData.empty())
            PlayerbotsDatabase.EscapeString(safeData);
        PlayerbotsDatabase.Execute(Acore::StringFormat(
            "INSERT INTO playerbots_random_bots (owner, bot, time, validIn, event, value, data) "
            "VALUES (0, {}, {}, {}, '{}', {}, {}) ON DUPLICATE KEY UPDATE time = VALUES(time), "
            "validIn = VALUES(validIn), value = VALUES(value), data = VALUES(data)",
            bot, NowSeconds(), validIn, safeEvent, value, safeData.empty() ? std::string("NULL") : "'" + safeData + "'"));
    }
'@ 'the transaction in RandomPlayerbotMgr::SetEventValue'
