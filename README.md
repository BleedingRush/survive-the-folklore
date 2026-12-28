# Survive the Folklore

Stage 0 establishes the shared architecture for the single-place Roblox game. It adds the service, controller, and monster-kit modules, the shared config and status effect definitions, the player data schema and DataStore wrapper, and the runtime remote registry. Asset folders and runtime containers start empty.

## Studio setup

From the repository root, use `rojo build default.project.json -o Survive-the-Folklore-Stage-0.rbxlx` to generate the place file, then open it in Roblox Studio as a test copy. The build applies the placement in `default.project.json`. No parts, models, RemoteEvents, or settings need to be added for the Stage 0 checks.

- `src/shared` → `ReplicatedStorage.Shared`
- `src/server/Services` → `ServerScriptService.Services`
- `src/server/MonsterKits` → `ServerScriptService.MonsterKits`
- `src/client/Controllers` → `StarterPlayer.StarterPlayerScripts.Client.Controllers`
- The project mapping declares the empty `ReplicatedStorage.Remotes` folder, the asset folders in `ServerStorage`, and the four runtime folders in `Workspace`.

## Stage 0 acceptance checks

1. In Edit mode, compare Explorer against `default.project.json` and the source files. Confirm all 11 services, 11 kits (and matching rig folders), seven controllers, nine shared modules, three map folders, the Items folder, and the four Workspace folders. Check that assets, remotes, and runtime containers are initially empty.
2. Start a Play test. Run the following in the **server** Command Bar. Then run the same block in the **client** Command Bar. It should print `Stage 0 shared checks passed` on both.

```lua
local storage = game:GetService("ReplicatedStorage")
local shared = storage:WaitForChild("Shared")
local net = require(shared.Net)
local tags = require(shared.Tags)
local effects = require(shared.StatusEffectTypes)
local schema = require(shared.PlayerDataSchema)
local event = net.Event("Test")
assert(event == net.Event("Test"))
assert(event == storage.Remotes.RE_Test and event:IsA("RemoteEvent"))
local fn = net.Function("SubmitVote")
assert(fn == net.Function("SubmitVote"))
assert(fn == storage.Remotes.RF_SubmitVote and fn:IsA("RemoteFunction"))

assert(tags.Water_Freshwater == "Water_Freshwater" and tags.MapRoot == "MapRoot")
local effectCount = 0
for name, id in pairs(effects.StatusEffectIds) do
    local spec = effects.StatusEffectSpec[id]
    assert(name == id and spec.Id == id and spec.Duration > 0)
    assert(spec.Stacks == 1 and type(spec.Dispellable) == "boolean")
    assert(table.isfrozen(spec) and table.isfrozen(spec.Modifiers) and table.isfrozen(spec.Tags))
    effectCount += 1
end
assert(effectCount == 10)
assert(effects.StatusEffectSpec.Slow.Modifiers.WalkSpeed == -0.4)

assert(table.isfrozen(schema.Defaults))
assert(table.isfrozen(schema.Defaults.Stats))
assert(table.isfrozen(schema.Defaults.OwnedSkins))
assert(table.isfrozen(schema.Defaults.OwnedMonsters))
local a, b = schema.New(), schema.New()
table.insert(a.OwnedSkins, "TestSkin")
a.Stats.MonsterWins = 1
assert(#b.OwnedSkins == 0 and b.Stats.MonsterWins == 0)
local old = { Coins = 5, Stats = { MonsterWins = 2 } }
local reconciled = schema.Reconcile(old)
assert(reconciled.Coins == 5 and reconciled.Level == 1)
assert(reconciled.Stats.MonsterWins == 2 and reconciled.Stats.SurvivorWins == 0)
assert(old.Stats.SurvivorWins == nil)
print("Stage 0 shared checks passed")
```

3. To verify that both sides see the same replicated event, set `event:SetAttribute("Stage0Probe", "from-server")` using `require(game.ReplicatedStorage.Shared.Net).Event("Test")` on the server. On the client, verify the same lookup sees `event:GetAttribute("Stage0Probe") == "from-server"`. After stopping Play, the two test remotes disappear.
4. Require `ServerScriptService.Services.DataService` and `StatusEffectService` on the server. Confirm the former exposes `Load` and `Update`, and that `StatusEffectService.GetSpec("Slow")` returns the shared spec. Record live DataStore persistence as **not tested** in the local place. A persistence check requires a separate published test experience with Studio API access enabled.

## Interfaces for the next stage

- The server registers an endpoint with `Net.Event("RoundStateChanged")` or `Net.Function("SubmitVote")` before clients need it. Clients resolve existing replicated instances with the same calls. Handlers belong to the stage that implements the endpoint.
- `StatusEffectTypes` exposes `StatusEffectIds` and `StatusEffectSpec`. Durations and modifiers are provisional. Stage 0 defines effects for consumers to look up.
- `DataService.Load(userId)` uses defaults for missing fields and returns `nil, error` for invalid stored values or backend failures. `DataService.Update(userId, transform)` updates the latest stored record atomically and also returns `nil, error` on failure. Return a full record or a partial table. Omitted fields, including individual `Stats` fields, are preserved. A supplied ownership list replaces the whole list. Return `nil` to cancel. The transform can run more than once, so keep it free of side effects and yields.
