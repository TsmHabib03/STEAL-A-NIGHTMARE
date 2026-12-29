"""Prepare an offline disposable gameplay copy and exact root-source commands."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]


def prepare(source_place, output):
    output.mkdir(parents=True, exist_ok=False)
    shutil.copyfile(source_place, output / "Game.rbxl")
    commands = []
    header = ('assert(game.PlaceId==0 and game.GameId==0 and not game.RunService:IsRunning())\n'
              'local server=game.ServerScriptService:WaitForChild("NightmareServer")\n')
    for path in sorted((ROOT / "src/server").glob("*.lua")):
        name = path.name.removesuffix(".server.lua").removesuffix(".lua")
        source = path.read_text(encoding="utf-8")
        assert "]==]" not in source
        class_name = "Script" if path.name.endswith(".server.lua") else "ModuleScript"
        commands.append(header + f'local module=server:FindFirstChild({json.dumps(name)}) or Instance.new("{class_name}")\n'
                        f'module.Name={json.dumps(name)} module.Source=[==[{source}]==] module.Parent=server\nreturn module:GetFullName()')
    for path in sorted((ROOT / "src/shared").glob("*.lua")):
        source = path.read_text(encoding="utf-8")
        commands.append(header + 'local folder=game.ReplicatedStorage.NightmareShared\n'
                        f'local module=folder:FindFirstChild({json.dumps(path.stem)}) or Instance.new("ModuleScript")\n'
                        f'module.Name={json.dumps(path.stem)} module.Source=[==[{source}]==] module.Parent=folder return module:GetFullName()')
    source = (ROOT / "src/client/NightmareClient.client.lua").read_text(encoding="utf-8")
    commands.append(header + 'local target\nfor _,item in game.StarterPlayer.StarterPlayerScripts:GetDescendants() do\n'
                    'if item.Name=="NightmareClient" and item:IsA("LocalScript") then assert(not target) target=item end end\n'
                    f'assert(target) target.Source=[==[{source}]==] return target:GetFullName()')
    clip = next((ROOT / "assets/animations").glob("*/*.rbxmx"))
    sequence = ET.parse(clip).getroot().find("Item[@class='KeyframeSequence']")
    frames = []
    for key in sequence.findall("Item[@class='Keyframe']"):
        poses = {}
        for pose in key.iter("Item"):
            if pose.get("class") != "Pose":
                continue
            props = pose.find("Properties")
            cf = props.find("CoordinateFrame[@name='CFrame']")
            poses[props.find("string[@name='Name']").text] = [float(cf.find(c).text) for c in
                ("X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22")]
        frames.append(dict(time=float(key.find("Properties/float[@name='Time']").text), poses=poses))
    assert len(frames) == 97
    commands.append(header + '''local folder=game.ServerStorage:FindFirstChild("NightmareAnimations") or Instance.new("Folder")
folder.Name="NightmareAnimations" folder.Parent=game.ServerStorage
local clip=folder:FindFirstChild("TuckletIdleCandidate01")
local rows=game.HttpService:JSONDecode([==[''' + json.dumps(sorted(frames, key=lambda r: r["time"]), separators=(",", ":")) + ''']==])
if not clip then
 clip=Instance.new("KeyframeSequence") clip.Name="TuckletIdleCandidate01" clip.Loop=true clip.Priority=Enum.AnimationPriority.Idle
 for index,row in rows do
  local key=Instance.new("Keyframe") key.Name=string.format("Frame_%03d",index-1) key.Time=row.time
  local root
  for _,name in {"Root","Puff","Corner_L","Corner_R","Carry"} do
   local pose=Instance.new("Pose") pose.Name=name pose.Weight=1 pose.CFrame=CFrame.new(table.unpack(row.poses[name]))
   pose.EasingStyle=Enum.PoseEasingStyle.Linear pose.EasingDirection=Enum.PoseEasingDirection.In
   pose.Parent=if name=="Root" then key else root if name=="Root" then root=pose end
  end
  key.Parent=clip
 end
 clip.Parent=folder
end
local keys=clip:GetKeyframes() assert(#keys==97)
table.sort(keys,function(a,b) return a.Time<b.Time end)
local checked=0
for index,key in keys do
 assert(math.abs(key.Time-rows[index].time)<0.000001)
 for _,pose in key:GetDescendants() do
  if pose:IsA("Pose") then
   local actual={pose.CFrame:GetComponents()} local expected=rows[index].poses[pose.Name] assert(expected)
   for n,value in actual do assert(math.abs(value-expected[n])<0.000001) end
   checked+=1
  end
 end
end
assert(checked==485) return {Frames=#keys,PosesVerified=checked,PlaceId=game.PlaceId,GameId=game.GameId}
''')
    for index, command in enumerate(commands, 1):
        (output / f"Install-{index:02}.lua").write_text(command, encoding="utf-8", newline="\n")
    paths = [*sorted((ROOT / "src").rglob("*.lua")), clip]
    manifest = dict(sourcePlace=str(source_place), sourceSha256=hashlib.sha256(source_place.read_bytes()).hexdigest().upper(),
                    commands=len(commands), files=[dict(path=str(p.relative_to(ROOT)).replace("\\", "/"),
                    sha256=hashlib.sha256(p.read_bytes()).hexdigest().upper()) for p in paths])
    (output / "inputs.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8", newline="\n")
    return manifest


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_place", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    print(json.dumps(prepare(args.source_place, args.output), indent=2))
