# Candidate01 review tooling

Start with the [review report](../../docs/ASSIGNMENT_006_9_TUCKLET_CANDIDATE_REVIEW_PACKAGE.md) or the [local comparison page](../../docs/evidence/assignment0069-review/index.html). The original and candidate GIF links work independently of Studio and the HTML controls.

## Direct Studio review

Use a disposable copy of the unchanged FULLMAP. Confirm its existing Mock configuration before starting Play. Keep the Studio viewport visible.

1. In the Server Play Command Bar, execute the whole `InstallReview.command.lua` file.
2. In the Client Play Command Bar, execute the whole `PreviewReview.command.lua` file.
3. Use `shared.Assignment0069Review.seek(2)` for paused peak expansion. Use `.play()`, `.pause()`, `.view(true)` for profile and `.view(false)` for three-quarter. Seek 0, 2, 3 and 3.999 seconds to inspect the cycle.
4. Run `shared.Assignment0069Review.stop()` in the Client and stop Play without saving.

The server creates only a marked review display and an exact-data StringValue. The client uses the existing 006.8 builder to construct all 97 frames and 485 poses locally before temporary registration. This avoids registration against a partly replicated sequence and pose-property network rounding. Every readiness wait and the four-second track load check has a five-second bound. No RemoteFunction, inventory mutation or asset upload is required.

## Read-only verification

```powershell
python tests/tucklet-review/VerifyReview.py
python tests/tucklet-breathing/VerifyEvidence.py
git apply --check --whitespace=nowarn docs/proposals/assignment0069-integration.diff
```

The verifier requires Python, Pillow, Node.js and Git. It does not connect to Studio, open a browser or rewrite evidence. An optional `--output` path writes a result JSON. It can verify the lossless atlas pixels from their recorded hashes even when ignored raw render frames are absent.

## Optional reproduction

```powershell
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' `
  --background --factory-startup --python tests/tucklet-review/RenderReview.py `
  -- --root (Get-Location).Path
python tests/tucklet-review/PrepareReview.py
python tests/tucklet-review/PrepareIntegrationProposal.py
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' `
  --background --factory-startup --python tests/tucklet-review/InspectExports.py `
  -- --root (Get-Location).Path
```

`RenderReview.py` reads the existing original and candidate actions, fingerprints static assets and writes 192 real front/profile renders into ignored scratch. It never saves blend or FBX files. `PrepareReview.py` arranges those renders into local previews and generates the two exact-data commands. `--commands-only` regenerates the commands without encoding image files. `--provenance-only` refreshes recorded render-pixel hashes while retaining existing encoded previews.

`PrepareIntegrationProposal.py` reads the inspected CollectionService and writes only the proposed diff under docs. It never writes a production source file. The diff intentionally leaves the asset ID empty and has not been applied. It requires later approval and integrated runtime validation.

`InspectExports.py` imports the two existing FBX exports into empty Blender scenes and records a fresh read-only geometry, rig, motion and loop audit. It preserves both files byte-for-byte.

The checked-in evidence is the bounded review package. Raw renders, disposable places and source-only Rojo builds remain ignored scratch. Re-rendering is optional and may vary in image bytes with Blender, device or render-library versions. Revalidate any regenerated evidence and refresh its artifact manifest explicitly. Keep ordinary verification read-only.
