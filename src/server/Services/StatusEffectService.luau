--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StatusEffectTypes = require(ReplicatedStorage.Shared.StatusEffectTypes)

local StatusEffectService = {}

function StatusEffectService.GetSpec(id: StatusEffectTypes.StatusEffectId): StatusEffectTypes.EffectSpec
	return StatusEffectTypes.StatusEffectSpec[id]
end

return table.freeze(StatusEffectService)
