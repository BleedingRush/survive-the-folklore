--!strict
local StatusEffectIds = table.freeze({
	Slow = "Slow",
	Stun = "Stun",
	Blind = "Blind",
	Reveal = "Reveal",
	StealthBroken = "StealthBroken",
	ControlReversed = "ControlReversed",
	StaminaDrain = "StaminaDrain",
	CameraScramble = "CameraScramble",
	StunImmune = "StunImmune",
	SpeedBuff = "SpeedBuff",
})

export type StatusEffectId = keyof<typeof(StatusEffectIds)>
export type EffectSpec = {
	read Id: StatusEffectId,
	read Duration: number,
	read Stacks: number,
	read Modifiers: { read [string]: number },
	read Tags: { read string },
	read Dispellable: boolean,
}

local function spec(id: StatusEffectId, duration: number, modifiers: { [string]: number }, tags: { string }, dispellable: boolean): EffectSpec
	return table.freeze({
		Id = id,
		Duration = duration,
		Stacks = 1,
		Modifiers = table.freeze(modifiers),
		Tags = table.freeze(tags),
		Dispellable = dispellable,
	})
end

-- Durations are provisional seconds. Movement modifiers are fractional deltas.
-- These tags describe effects and are separate from CollectionService tags.
local specs: { [StatusEffectId]: EffectSpec } = {
	Slow = spec("Slow", 3, { WalkSpeed = -0.4, JumpPower = -0.4 }, { "Movement" }, true),
	Stun = spec("Stun", 2, { WalkSpeed = -1, JumpPower = -1 }, { "Movement", "Control" }, true),
	Blind = spec("Blind", 3, {}, { "Vision" }, true),
	Reveal = spec("Reveal", 5, {}, { "Visibility" }, true),
	StealthBroken = spec("StealthBroken", 4, {}, { "Visibility" }, true),
	ControlReversed = spec("ControlReversed", 4, {}, { "Control" }, true),
	StaminaDrain = spec("StaminaDrain", 5, {}, { "Stamina" }, true),
	CameraScramble = spec("CameraScramble", 3, {}, { "Vision" }, true),
	StunImmune = spec("StunImmune", 3, {}, { "Immunity" }, false),
	SpeedBuff = spec("SpeedBuff", 5, { WalkSpeed = 0.25 }, { "Movement" }, true),
}
local StatusEffectSpec = table.freeze(specs)

return table.freeze({
	StatusEffectIds = StatusEffectIds,
	StatusEffectSpec = StatusEffectSpec,
})
