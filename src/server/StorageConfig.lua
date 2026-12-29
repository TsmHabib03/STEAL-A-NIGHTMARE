--!strict
-- Persistence selection is deliberately independent from gameplay balance/config.
return table.freeze({
	Adapter = "Mock", -- DataStore adapter is implemented but must remain unselected until isolated approval.
	DataStoreName = "SAN_Profile_v1",
	KeyPrefix = "User_",
	LeaseSeconds = 120,
	SaveDebounceSeconds = 10,
	CheckpointSeconds = 60,
	QueueTimeoutSeconds = 1,
	ShutdownSeconds = 25,
	RetryLimit = 4,
	RetryBaseSeconds = 0.25,
})
