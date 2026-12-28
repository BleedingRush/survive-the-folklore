--!strict
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataSchema = require(ReplicatedStorage.Shared.PlayerDataSchema)
type PlayerData = PlayerDataSchema.PlayerData

type PlayerDataPatch = {
	read Coins: number?,
	read XP: number?,
	read Level: number?,
	read OwnedSkins: { read string }?,
	read OwnedMonsters: { read string }?,
	read Stats: {
		read MonsterWins: number?,
		read SurvivorWins: number?,
		read TotalSurvivalSeconds: number?,
	}?,
}

local STORE_NAME = "PlayerData_v1"
local DataService = {}

local function playerKey(userId: number): string
	assert(type(userId) == "number" and userId > 0 and userId < math.huge and userId % 1 == 0, "Expected a positive integer UserId")
	return "User_" .. userId
end

-- A missing record gets defaults. A failed request returns nil and an error.
function DataService.Load(userId: number): (PlayerData?, string?)
	local key = playerKey(userId)
	local ok, result = pcall(function()
		local stored = DataStoreService:GetDataStore(STORE_NAME):GetAsync(key)
		return PlayerDataSchema.Reconcile(stored)
	end)
	if not ok then
		return nil, tostring(result)
	end
	return result, nil
end

-- The transform may be replayed by Roblox. It must not yield or have side effects.
-- A returned patch preserves omitted fields, including individual Stats fields.
-- Supplied ownership arrays replace that field. Nil cancels the update.
function DataService.Update(userId: number, transform: (PlayerData) -> PlayerDataPatch?): (PlayerData?, string?)
	local key = playerKey(userId)
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(key, function(current, keyInfo)
			local baseline = PlayerDataSchema.Reconcile(current)
			local updated = transform(PlayerDataSchema.Reconcile(baseline))
			if updated == nil then
				return nil
			end
			assert(type(updated) == "table", "Player data transform must return a table or nil")
			local merged: { [any]: any } = baseline :: any
			for field, value in pairs(updated :: any) do
				if field == "Stats" then
					assert(type(value) == "table", "Stats must be a table")
					for stat, statValue in pairs(value) do
						merged.Stats[stat] = statValue
					end
				else
					merged[field] = value
				end
			end
			local reconciled = PlayerDataSchema.Reconcile(merged)
			local metadata = if keyInfo then keyInfo:GetMetadata() else {}
			local userIds: { number } = if keyInfo then keyInfo:GetUserIds() else {}
			if not table.find(userIds, userId) then
				table.insert(userIds, userId)
			end
			return reconciled, userIds, metadata
		end)
	end)
	if not ok then
		return nil, tostring(result)
	end
	return result, nil
end

return table.freeze(DataService)
