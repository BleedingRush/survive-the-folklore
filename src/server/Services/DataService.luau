--!strict
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataSchema = require(ReplicatedStorage.Shared.PlayerDataSchema)
type PlayerData = PlayerDataSchema.PlayerData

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
		return DataStoreService:GetDataStore(STORE_NAME):GetAsync(key)
	end)
	if not ok then
		return nil, tostring(result)
	end
	if result ~= nil and type(result) ~= "table" then
		return nil, "Stored player data is not a table"
	end
	return PlayerDataSchema.Reconcile(result), nil
end

-- The transform may be replayed by Roblox. It must not yield or have side effects.
-- Return nil from the transform to cancel the update.
function DataService.Update(userId: number, transform: (PlayerData) -> PlayerData?): (PlayerData?, string?)
	local key = playerKey(userId)
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME):UpdateAsync(key, function(current, keyInfo)
			assert(current == nil or type(current) == "table", "Stored player data is not a table")
			local updated = transform(PlayerDataSchema.Reconcile(current))
			if updated == nil then
				return nil
			end
			local metadata = if keyInfo then keyInfo:GetMetadata() else {}
			local userIds = if keyInfo then keyInfo:GetUserIds() else {}
			if not table.find(userIds, userId) then
				table.insert(userIds, userId)
			end
			return PlayerDataSchema.Reconcile(updated), userIds, metadata
		end)
	end)
	if not ok then
		return nil, tostring(result)
	end
	return result, nil
end

return table.freeze(DataService)
