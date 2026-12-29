--!strict
-- Conservative isolated defaults. These are scheduling limits, not currency rates.
return table.freeze({
	BatchSeconds = 15, CheckpointSeconds = 45, MaxProfiles = 6, MaxWorkers = 2,
	MaxAttempts = 4, RetryBaseSeconds = 2, RetryMaxSeconds = 30,
	MaxPendingCoins = 1000000000, MaxRate = 3,
	RequestsPerMinute = 60, Burst = 2, Reserve = 10,
})
