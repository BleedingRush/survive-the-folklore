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

local Defaults = table.freeze({
	Coins = 0,
	XP = 0,
	Level = 1,
	OwnedSkins = table.freeze({} :: { string }),
	OwnedMonsters = table.freeze({} :: { string }),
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

local function fillDefaults(record: { [any]: any }, defaults: { [any]: any }, path: string)
	for key, default in pairs(defaults) do
		local value = record[key]
		local field = path .. key
		if value == nil then
			record[key] = copy(default)
		else
			assert(type(value) == type(default), field .. " must be a " .. type(default))
			if type(default) == "table" then
				fillDefaults(value, default, field .. ".")
			elseif type(value) == "number" then
				assert(value > -math.huge and value < math.huge, field .. " must be finite")
			end
		end
	end
end

local function validateOwnedList(list: { [any]: any }, field: string)
	local count = 0
	for index, id in pairs(list) do
		assert(type(index) == "number" and index % 1 == 0 and index >= 1 and index <= #list and type(id) == "string",
			field .. " must be an array of strings")
		count += 1
	end
	assert(count == #list, field .. " must be an array of strings")
end

local PlayerDataSchema = { Defaults = Defaults }

function PlayerDataSchema.New(): PlayerData
	return copy(Defaults)
end

function PlayerDataSchema.Reconcile(stored: any): PlayerData
	assert(stored == nil or type(stored) == "table", "Player data must be a table")
	local record = if stored == nil then {} else copy(stored)
	fillDefaults(record, Defaults :: any, "")
	validateOwnedList(record.OwnedSkins, "OwnedSkins")
	validateOwnedList(record.OwnedMonsters, "OwnedMonsters")
	return record
end

return table.freeze(PlayerDataSchema)
