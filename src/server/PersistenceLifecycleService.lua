--!strict
-- Owns income scheduling and closing retries. Gameplay owns rates and intent.
local Scheduler = require(script.Parent.IncomeSchedulerService)
local Lifecycle = {}

function Lifecycle.new(profile: any, dependencies: any, policy: any): any
    local scheduler = Scheduler.new(profile, dependencies, policy)
    local tracked: {[any]: boolean} = {}
    local closing = false
    local self: any = {}

    function self:Track(player: any, rate: number): (boolean, string?)
        if closing then return false, "Closing" end
        local ok, reason = scheduler:Track(player, rate)
        if ok then tracked[player] = true end
        return ok, reason
    end

    function self:SetRate(player: any, rate: number): (boolean, string?)
        return scheduler:SetRate(player, rate)
    end

    function self:GetStatus(player: any): any?
        for _, entry in scheduler:Status().Entries do
            if entry.UserId == player.UserId then return entry end
        end
        return nil
    end

    function self:BeginClose(player: any): (boolean, string?)
        if tracked[player] then return scheduler:BeginClose(player) end
        -- This also cancels an acquisition that has not yet published a profile.
        return profile.Close(player)
    end

    function self:Pump(): any
        local status = scheduler:Pump()
        for player in pairs(tracked) do
            local entry = self:GetStatus(player)
            if entry and entry.Closed then
                local forgotten = scheduler:Forget(player)
                if forgotten then tracked[player] = nil end
            end
        end
        return status
    end

    function self:Shutdown(seconds: number): (boolean, string?)
        if type(seconds) ~= "number" or seconds < 0 or seconds >= math.huge or seconds ~= seconds then
            return false, "InvalidTimeout"
        end
        closing = true
        profile.StopLoading()
        local started, reason = scheduler:BeginShutdown()
        if not started then return false, reason end
        local deadline = dependencies.Now() + seconds
        repeat
            local status = self:Pump()
            if status.Completed then
                return profile.AwaitShutdown(math.max(0, deadline - dependencies.Now()))
            end
            if dependencies.Now() >= deadline then return false, "IncomeDrainIncomplete" end
            dependencies.Wait()
        until false
    end

    function self:IsClosing(): boolean return closing end
    return self
end
return Lifecycle
