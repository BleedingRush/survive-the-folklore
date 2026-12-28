--!strict
export type PlayerData = {
	Coins: number,
	XP: number,
	Level: number,
	OwnedSkins: { string },
	OwnedMonsters: { string },
	Stats: {
		MonsterWins: number,
		SurvivorWins: number,
		TotalSurvivalSeconds: number,
	},
}

local Defaults: PlayerData = table.freeze({
	Coins = 0,
	XP = 0,
	Level = 1,
	OwnedSkins = table.freeze({}),
	OwnedMonsters = table.freeze({}),
	Stats = table.freeze({
		MonsterWins = 0,
		SurvivorWins = 0,
		TotalSurvivalSeconds = 0,
	}),
})

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end

	local result = {}
	for key, child in pairs(value) do
		result[key] = copy(child)
	end
	return result
end

local function fillDefaults(record: { [any]: any }, defaults: { [any]: any })
	for key, default in pairs(defaults) do
		local value = record[key]
		if type(value) ~= type(default) then
			record[key] = copy(default)
		elseif type(default) == "table" then
			fillDefaults(value, default)
		end
	end
end

local PlayerDataSchema = { Defaults = Defaults }

function PlayerDataSchema.New(): PlayerData
	return copy(Defaults)
end

function PlayerDataSchema.Reconcile(stored: any): PlayerData
	local record = if type(stored) == "table" then copy(stored) else {}
	fillDefaults(record, Defaults)
	return record
end

return table.freeze(PlayerDataSchema)
