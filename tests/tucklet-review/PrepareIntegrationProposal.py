"""Write an unapplied diff. Never opens a production file for writing."""
import difflib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

CONFIG = '''--!strict
-- PROPOSED ONLY. Set an authorized, access-verified asset ID after approval.
return table.freeze({
    TuckletIdleAnimationId = "", -- Empty keeps the static approved display.
    ExpectedCanonicalScale = 0.01,
    LoadTimeoutSeconds = 5,
})
'''

SERVICE = '''--!strict
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Config = require(script.Parent:WaitForChild("CreatureAnimationConfig"))
local CreatureAnimationService = {}
local entries: {[Model]: any} = {}

function CreatureAnimationService.Stop(model: Model)
    local entry = entries[model]
    if not entry then return end
    entries[model] = nil
    if entry.destroying then entry.destroying:Disconnect() end
    if entry.track then
        pcall(function() entry.track:Stop(0) entry.track:Destroy() end)
    end
    if entry.animation then entry.animation:Destroy() end
end

local function startInternal(model: Model): (boolean, string?)
    if not RunService:IsServer() or not model:IsDescendantOf(Workspace) then
        return false, "Server Workspace display required"
    end
    if entries[model] then return true, "Already scheduled" end
    local assetId = Config.TuckletIdleAnimationId
    if assetId == "" then return false, "Animation remains unconfigured" end
    if not string.match(assetId, "^rbxassetid://[1-9]%d*$") then
        return false, "Invalid configured animation ID"
    end
    if model:GetAttribute("SpeciesId") ~= "NM001"
        or math.abs(model:GetScale()-Config.ExpectedCanonicalScale) > 1e-7 then
        return false, "Candidate rig or canonical scale mismatch"
    end
    for _,name in {"Root", "Puff", "Corner_L", "Corner_R", "Carry"} do
        local bone = model:FindFirstChild(name, true)
        if not bone or not bone:IsA("Bone") then return false, "Missing expected bone" end
    end
    local controller = model:FindFirstChildWhichIsA("AnimationController")
    if not controller then
        controller = Instance.new("AnimationController")
        controller.Parent = model
    end
    local animator = controller:FindFirstChildWhichIsA("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = controller
    end
    local animation = Instance.new("Animation")
    animation.Name = "TuckletIdle"
    animation.AnimationId = assetId
    local entry: any = {animation=animation}
    entries[model] = entry
    entry.destroying = model.Destroying:Connect(function()
        CreatureAnimationService.Stop(model)
    end)
    -- The presentation load runs after display construction. No yielding load
    -- is allowed to delay a placement result or change economic state.
    task.spawn(function()
        local ok, result = pcall(function() return animator:LoadAnimation(animation) end)
        if entries[model] ~= entry or not model:IsDescendantOf(Workspace) then
            if ok then pcall(function() result:Destroy() end) end
            return
        end
        if not ok then
            warn("Tucklet idle load failed for " .. model.Name .. ": " .. tostring(result))
            CreatureAnimationService.Stop(model)
            return
        end
        entry.track = result
        local played, failure = pcall(function()
            result.Priority = Enum.AnimationPriority.Idle
            result.Looped = true
            result:Play(0.15, 1, 1)
        end)
        if not played then
            warn("Tucklet idle playback failed: " .. tostring(failure))
            CreatureAnimationService.Stop(model)
        end
    end)
    -- A late load completion is discarded through the entry-identity check.
    -- Local acceptance is bounded. The engine request can finish later.
    task.delay(Config.LoadTimeoutSeconds, function()
        if entries[model] ~= entry then return end
        if entry.track and entry.track.IsPlaying and entry.track.Length > 0 then return end
        warn("Tucklet idle was not ready within the configured deadline")
        CreatureAnimationService.Stop(model)
    end)
    return true, "Load scheduled"
end

function CreatureAnimationService.Start(model: Model): (boolean, string?)
    local ok, accepted, reason = pcall(startInternal, model)
    if not ok then
        CreatureAnimationService.Stop(model)
        warn("Tucklet idle initialization failed: " .. tostring(accepted))
        return false, "Static display fallback"
    end
    return accepted, reason
end

return CreatureAnimationService
'''


def diff(path, before, after):
    return ''.join(difflib.unified_diff(before.splitlines(True),after.splitlines(True),
        fromfile='a/'+path if before else '/dev/null',tofile='b/'+path))


def main():
    path='src/server/CollectionService.lua'
    before=(ROOT/path).read_bytes().decode()
    newline='\r\n' if '\r\n' in before else '\n'
    after=before
    old='local CreatureModel = require(script.Parent:WaitForChild("CreatureModel"))'
    assert after.count(old)==1
    after=after.replace(old,old+newline+'local CreatureAnimationService = require(script.Parent:WaitForChild("CreatureAnimationService"))')
    old='\tif model then model:Destroy() displays[key] = nil end'
    assert after.count(old)==1
    after=after.replace(old,'\tif model then'+newline+'\t\tCreatureAnimationService.Stop(model)'+newline+'\t\tmodel:Destroy() displays[key] = nil'+newline+'\tend')
    old='\t\t\tcreature.Parent = Workspace'
    assert after.count(old)==1
    after=after.replace(old,old+newline+'\t\t\ttask.defer(function() CreatureAnimationService.Start(creature) end)')
    output=ROOT/'docs/proposals/assignment0069-integration.diff'
    output.parent.mkdir(exist_ok=True)
    output.write_bytes((diff('src/server/CreatureAnimationConfig.lua','',CONFIG)+
        diff('src/server/CreatureAnimationService.lua','',SERVICE)+diff(path,before,after)).encode())
    print('Prepared unapplied diff for three production paths. No production file was written.')


if __name__ == '__main__':
    main()
