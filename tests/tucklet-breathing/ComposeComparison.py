"""Compose real Blender renders without changing or synthesizing creature poses."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]


def main():
    folder = ROOT / "scratch/assignment0068-review-frames"
    frames = []
    for frame in range(1, 97, 2):
        canvas = Image.new("RGB", (768, 416), (23, 22, 32))
        draw = ImageDraw.Draw(canvas)
        for x, label, title in ((0, "original", "Approved source"), (384, "candidate", "Candidate 01")):
            canvas.paste(Image.open(folder / f"{label}-{frame:03}.png").convert("RGB"), (x, 32))
            draw.text((x+10, 10), f"{title} | {(frame-1)/24:.3f} s", fill="white")
        frames.append(canvas)
    frames[0].save(ROOT / "docs/evidence/assignment0068-source-motion.gif", save_all=True,
                   append_images=frames[1:], duration=[80, 80, 90]*16, loop=0, optimize=False)
    print("48 independently rendered frames per action, four-second silent GIF")


if __name__ == "__main__":
    main()
