"""Prepare scoped Studio install commands from inspected source and existing XML.

No asset editing, upload, place save or economy source replacement occurs.
"""
import json
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent


def prepare():
    clip = next((ROOT/'assets/animations').glob('*/*.rbxmx'))
    sequence = ET.parse(clip).getroot().find("Item[@class='KeyframeSequence']")
    frames = []
    for key in sequence.findall("Item[@class='Keyframe']"):
        poses = {}
        for pose in key.iter('Item'):
            if pose.get('class') != 'Pose':
                continue
            props = pose.find('Properties')
            name = props.find("string[@name='Name']").text
            cf = props.find("CoordinateFrame[@name='CFrame']")
            poses[name] = [float(cf.find(component).text) for component in
                ('X','Y','Z','R00','R01','R02','R10','R11','R12','R20','R21','R22')]
        time = float(key.find("Properties/float[@name='Time']").text)
        frames.append(dict(time=time, poses=poses))
    frames.sort(key=lambda row: row['time'])
    assert len(frames) == 97 and frames[-1]['time'] == 4
    code = '''--!strict
-- Edit Command Bar, existing disposable FULLMAP only. Never sync persistence.
assert(game.RunService:IsStudio() and not game.RunService:IsRunning(), "Edit mode required")
assert(game.PlaceId == 0 and game.GameId == 0, "Local disposable place required")
local server = game.ServerScriptService:WaitForChild("NightmareServer")
assert(require(server.StorageConfig).Adapter == "Mock", "Mock persistence required")
'''
    for name in ('CreatureAnimationConfig', 'CreatureAnimationService'):
        source = (ROOT/f'src/server/{name}.lua').read_text()
        assert ']==]' not in source
        code += f'''local module = server:FindFirstChild("{name}") or Instance.new("ModuleScript")
module.Name = "{name}"
module.Source = [==[{source}]==]
module.Parent = server
'''
    source = (ROOT/'src/server/CollectionService.lua').read_text()
    code += f'server.CollectionService.Source = [==[{source}]==]\n'
    code += '''local existing = game.ServerStorage:FindFirstChild("NightmareAnimations")
local folder = existing or Instance.new("Folder")
folder.Name = "NightmareAnimations"
assert(not folder:FindFirstChild("TuckletIdleCandidate01"), "Do not replace an existing clip")
local frames = game.HttpService:JSONDecode([==['''+json.dumps(frames,separators=(',',':'))+''']==])
local clip = Instance.new("KeyframeSequence")
clip.Name = "TuckletIdleCandidate01"
clip.Loop = true
clip.Priority = Enum.AnimationPriority.Idle
for index, row in frames do
    local key = Instance.new("Keyframe")
    key.Name = string.format("Frame_%03d", index-1)
    key.Time = row.time
    local root: Pose? = nil
    for _, name in {"Root", "Puff", "Corner_L", "Corner_R", "Carry"} do
        local pose = Instance.new("Pose")
        pose.Name = name
        pose.Weight = 1
        pose.EasingStyle = Enum.PoseEasingStyle.Linear
        pose.EasingDirection = Enum.PoseEasingDirection.In
        pose.CFrame = CFrame.new(table.unpack(row.poses[name]))
        pose.Parent = if name == "Root" then key else root
        if name == "Root" then root = pose end
    end
    key.Parent = clip
end
clip.Parent = folder
folder.Parent = game.ServerStorage
return {Installed=true, Frames=#clip:GetKeyframes(), Persistence="Mock"}
'''
    (OUT/'Install.command.lua').write_text(code)
    fixture = '''--!strict
assert(game.RunService:IsStudio() and not game.RunService:IsRunning() and game.PlaceId==0 and game.GameId==0,
    "Local disposable Edit required")
assert(not game.ServerStorage:FindFirstChild("Assignment00610FailureVariants"), "Remove the prior test fixtures first")
local folder=Instance.new("Folder") folder.Name="Assignment00610FailureVariants"
'''
    config=(ROOT/'src/server/CreatureAnimationConfig.lua').read_text()
    service=(ROOT/'src/server/CreatureAnimationService.lua').read_text()
    variants={
        'InvalidReference': (config.replace('PublishedAnimationId = ""','PublishedAnimationId = "invalid"'),service),
        'LoadException': (config,service.replace('local track = (animator :: Animator):LoadAnimation(animation)',
            'error("Injected load exception")\n local track = (animator :: Animator):LoadAnimation(animation)')),
        'LateLoad': (config.replace('LoadTimeoutSeconds = 5','LoadTimeoutSeconds = 0.03'),
            service.replace('local track = (animator :: Animator):LoadAnimation(animation)',
                'task.wait(0.12)\n local track = (animator :: Animator):LoadAnimation(animation)')),
    }
    for name,(c,s) in variants.items():
        fixture+=f'''local variant=Instance.new("Folder") variant.Name="{name}"
local c=Instance.new("ModuleScript") c.Name="CreatureAnimationConfig" c.Source=[==[{c}]==] c.Parent=variant
local s=Instance.new("ModuleScript") s.Name="CreatureAnimationService" s.Source=[==[{s}]==] s.Parent=variant
variant.Parent=folder
'''
    runtime=(OUT/'RuntimeChecks.server.lua').read_text()
    fixture+='folder.Parent=game.ServerStorage\n'
    fixture+=f'''local s=Instance.new("Script") s.Name="Assignment00610RuntimeChecks"
s.Source=[==[{runtime}]==] s.Parent=game.ServerScriptService
return {{TestFixturesInstalled=true}}
'''
    (OUT/'InstallTests.command.lua').write_text(fixture)
    print('Prepared scoped install from exact existing encoded XML poses')


if __name__ == '__main__':
    prepare()
