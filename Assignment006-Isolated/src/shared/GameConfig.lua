--!strict
local Config = {
	StartingCoins = 100,
	StarterEggCost = 100,
	StarterIncomePerSecond = 1,
	IncomeIntervalSeconds = 1,
	MaxOwnedCreatures = 3,
	RequestCooldownSeconds = 0.35,
	InteractionDistance = 14,
}

return table.freeze(Config)
