--!strict
-- One shared gate per server. No request queue and no service/network calls here.
local Budget = {}
function Budget.new(dependencies: any, policy: any): any
	assert(policy.RequestsPerMinute > 0 and policy.Burst >= 1 and policy.Reserve >= 0, "InvalidBudgetPolicy")
	local tokens, last = policy.Burst, dependencies.Now()
	local self: any = {Admitted = 0, Deferred = 0}
	function self:TryAcquire(): (boolean, string?)
		local now = dependencies.Now()
		if now < last then self.Deferred += 1 return false, "ClockReversed" end
		tokens = math.min(policy.Burst, tokens + (now - last) * policy.RequestsPerMinute / 60)
		last = now
		local ok, reads, writes = pcall(function() return dependencies.ReadBudget(), dependencies.WriteBudget() end)
		if not ok or type(reads) ~= "number" or type(writes) ~= "number"
			or not (reads >= policy.Reserve + 1 and writes >= policy.Reserve + 1) then
			self.Deferred += 1 return false, "BudgetUnavailable"
		end
		if tokens < 1 then self.Deferred += 1 return false, "LocalRateLimit" end
		tokens -= 1 self.Admitted += 1
		return true, nil
	end
	return self
end
return Budget
