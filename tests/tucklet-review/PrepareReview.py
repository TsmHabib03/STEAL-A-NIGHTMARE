"""Package existing action renders and exact Candidate01 data for local review."""
import hashlib
import json
from pathlib import Path
import sys

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
NAME = "NM001_Tucklet_Breathing_TR_0068_Candidate01"
OUTPUT = ROOT/"docs/evidence/assignment0069-review"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def main():
    OUTPUT.mkdir(exist_ok=True)
    frames_folder = ROOT/"scratch/assignment0069-render-frames"
    times = [(frame-1)/24 for frame in range(1,97,2)]
    durations = [80,80,90]*16
    rows = []
    commands_only = "--commands-only" in sys.argv
    provenance_only = "--provenance-only" in sys.argv
    for view in (() if commands_only else ("front", "side")):
        atlas = Image.new("RGB", (768*8,384*6))
        singles = {"original":[],"candidate":[]}
        pairs = []
        for index,frame in enumerate(range(1,97,2)):
            pair = Image.new("RGB",(768,384))
            for x,label,title in ((0,"original","Approved original"),(384,"candidate","Candidate01")):
                path = frames_folder/f"{view}-{label}-{frame:03}.png"
                with Image.open(path) as source:
                    image = source.convert("RGB")
                assert image.size == (384,384)
                pair.paste(image,(x,0))
                captioned = Image.new("RGB",(384,416),(24,23,33))
                captioned.paste(image,(0,32))
                ImageDraw.Draw(captioned).text((10,10),f"{title} | {view} | {times[index]:.3f} s",fill="white")
                singles[label].append(captioned)
                rows.append(dict(view=view,label=label,frame=frame,time=times[index],
                                 input=path.relative_to(ROOT).as_posix(),sha256=digest(path),
                                 pixelSha256=hashlib.sha256(image.tobytes()).hexdigest().upper()))
            atlas.paste(pair,((index%8)*768,(index//8)*384))
            captioned = Image.new("RGB",(768,416),(24,23,33))
            captioned.paste(pair,(0,32))
            draw = ImageDraw.Draw(captioned)
            draw.text((10,10),f"Approved original | {view} | {times[index]:.3f} s",fill="white")
            draw.text((394,10),f"Candidate01 | {view} | {times[index]:.3f} s",fill="white")
            pairs.append(captioned)
        if provenance_only:
            continue
        atlas.save(OUTPUT/f"{view}-frames.webp",lossless=True,method=6)
        if view == "front":
            for label,frames in singles.items():
                frames[0].save(OUTPUT/f"{label}.gif",save_all=True,append_images=frames[1:],
                               duration=durations,loop=0,optimize=False)
        if view == "side":
            pairs[0].save(OUTPUT/"depth-comparison.gif",save_all=True,append_images=pairs[1:],
                           duration=durations,loop=0,optimize=False)
        for index,title in ((0,"neutral"),(24,"expansion"),(36,"contraction")):
            pairs[index].save(OUTPUT/f"{view}-{title}.png")
    candidate_path=ROOT/f"assets/animations/{NAME}/{NAME}.json"
    data=json.loads(candidate_path.read_text())
    # This file installs only a disposable display and the existing clip data.
    # It performs no grant, income mutation, asset upload or production sync.
    compact={k:data[k] for k in ("name","fps","duration","sourceSha256","targetModelScale")}
    compact["frames"]=[dict(time=r["time"],poses=r["poses"]) for r in data["frames"]]
    builder=(ROOT/"tests/tucklet-breathing/BuildSequence.lua").read_text()
    server='''--!strict
-- Paste in the Server Command Bar of a disposable FULLMAP Play session.
-- Exact existing Candidate01 data. This creates no new animation candidate.
local RunService=game:GetService("RunService")
assert(RunService:IsStudio() and RunService:IsRunning() and RunService:IsServer(), "Server Play Command Bar required")
local name="Assignment0069_Candidate01_ReviewOnly"
assert(not workspace:FindFirstChild(name), "Stop and remove the prior review fixture first")
local template=game.ServerStorage.NightmareAssets.Creatures.NM001_Tucklet_v003
local model=template:Clone()
model.Name=name
model:SetAttribute("Assignment0069ReviewOnly",true)
local marker=workspace.SAN_Prototype001_GrayboxCourtyard["02_Plots"].Plot_01.Future_Pedestal_Positions.Pedestal_Position_02
model:PivotTo(marker.CFrame*CFrame.new(0,marker.Size.Y/2,0))
for _,part in model:GetDescendants() do
 if part:IsA("BasePart") then part.Anchored=true part.CanCollide=false part.CanTouch=false end
end
local payload=Instance.new("StringValue")
payload.Name="Assignment0069_CandidateData"
assert(not game.ReplicatedStorage:FindFirstChild(payload.Name), "Prior review data still exists")
payload.Value=[==['''+json.dumps(compact,separators=(',',':'))+''']==]
payload:SetAttribute("CandidateJsonSha256","'''+digest(candidate_path)+'''")
model.Parent=workspace
payload.Parent=game.ReplicatedStorage
print("Candidate01 review fixture ready. Switch to Client and run PreviewReview.command.lua")
'''
    (ROOT/"tests/tucklet-review/InstallReview.command.lua").write_text(server,encoding="utf-8")
    preview=(ROOT/"tests/tucklet-breathing/Preview.lua").read_text().replace(
        'Assignment0068ReviewCamera','Assignment0069ReviewCamera').replace(
        'center+Vector3.new(3,1.5,7)','center+(Preview.ViewOffset or Vector3.new(3,1.5,7))')
    client='''--!strict
-- Paste in the Client Command Bar after InstallReview.command.lua.
assert(game.RunService:IsStudio() and game.RunService:IsRunning() and game.RunService:IsClient(), "Client Play Command Bar required")
assert(not shared.Assignment0069Review, "Call shared.Assignment0069Review.stop() and clear it before restarting")
local preview=(function()
'''+preview+'''\nend)()
local model=assert(workspace:WaitForChild("Assignment0069_Candidate01_ReviewOnly",5), "Run the Server installer first")
local payload=assert(game.ReplicatedStorage:WaitForChild("Assignment0069_CandidateData",5), "Candidate data missing")
local expectedBytes='''+str(len(json.dumps(compact,separators=(',',':'))))+'''
local function complete(): boolean
 if #payload.Value~=expectedBytes or not model:FindFirstChildWhichIsA("Animator",true) then return false end
 for _,name in {"Root","Puff","Corner_L","Corner_R","Carry"} do
  local bone=model:FindFirstChild(name,true)
  if not bone or not bone:IsA("Bone") then return false end
 end
 return true
end
local replicationDeadline=os.clock()+5
while not complete() and os.clock()<replicationDeadline do game.RunService.Heartbeat:Wait() end
assert(complete(),"Review model or exact data payload incomplete after five seconds")
-- Register only a fully constructed local sequence. This avoids incremental
-- sequence replication and network quantization of the small pose rotations.
local build=(function()
'''+builder+'''\nend)()
local localSequence=build(game.HttpService:JSONDecode(payload.Value),model)
assert(#localSequence:GetKeyframes()==97 and localSequence.Frame_096.Time==4,"Clip completeness failed")
local poseCount=0
for _,item in localSequence:GetDescendants() do if item:IsA("Pose") then poseCount+=1 end end
assert(poseCount==485,"Incomplete candidate poses")
shared.Assignment0069Review=preview
preview.start(model,localSequence)
preview.reviewCamera()
local baseStop=preview.stop
function preview.stop()
 local result=baseStop()
 localSequence:Destroy()
 return result
end
function preview.view(side: boolean)
 preview.ViewOffset=if side then Vector3.new(8,0.6,0) else Vector3.new(3,1.5,7)
end
function preview.play()
 assert(preview.Track, "Review is stopped")
 preview.Track:AdjustSpeed(1)
end
function preview.pause()
 assert(preview.Track, "Review is stopped")
 preview.Track:AdjustSpeed(0)
end
local deadline=os.clock()+5
while math.abs(preview.Track.Length-4)>0.001 and os.clock()<deadline do game.RunService.Heartbeat:Wait() end
if math.abs(preview.Track.Length-4)>0.001 then preview.stop() error("Four-second candidate did not load within five seconds") end
print("Candidate01 local review ready, no upload. Use shared.Assignment0069Review.seek(2), .play(), .view(true), .stop()")
'''
    (ROOT/"tests/tucklet-review/PreviewReview.command.lua").write_text(client,encoding="utf-8")
    dimensions={label:[row[label] for row in data["dimensions"]] for label in ("source","candidate")}
    (OUTPUT/"data.js").write_text('window.reviewData='+json.dumps(dict(
        times=times, dimensions=dimensions, source=data["sourceSha256"], candidate=NAME),separators=(',',':'))+';\n')
    if commands_only:
        print("PASS exact-data Studio commands regenerated without rerendering")
        return
    (ROOT/"docs/evidence/assignment0069-preview-provenance.json").write_text(json.dumps(dict(
        candidateJson=candidate_path.relative_to(ROOT).as_posix(),candidateSha256=digest(candidate_path),
        existingComparisonSha256=digest(ROOT/"docs/evidence/assignment0068-source-motion.gif"),
        samples=48,durationSeconds=4,renderInputs=rows,authoredNewAnimation=False,
        processing="Real render tiles arranged in lossless WebP atlases. GIFs add labels and palette quantization. No pose interpolation or image warping."),indent=2)+'\n')
    print("PASS existing action previews, synchronized atlases and exact-data Studio commands prepared")


if __name__ == "__main__":
    main()
