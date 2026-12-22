# Studio Inspector

Experimental Roblox Studio plugin for read-only project inspection. MIT licensed (see repository LICENSE).

## Features
- Counts instances and scripts in common project services.
- Flags whitespace-only scripts, unanchored Workspace parts and repeated mesh, sound and decal references.
- Click findings to select instances.
- No telemetry or automatic fixes.

Findings are review prompts, not proof of bugs or performance problems. Repeated assets and unanchored parts are often intentional. Script access may be restricted. Results are capped at 300 displayed findings; totals include all findings. The scan is not a snapshot and may be affected by concurrent edits.

## Install locally
With Rojo installed, run `rojo build -o StudioInspector.rbxmx`. In a blank Studio place, insert the resulting model, then right-click the model in Explorer and choose Save as Local Plugin. Remove the inserted model from the test place. Open the Inspector toolbar button. Do not publish the test place with the plugin model inside it.

## Manual test checklist (not yet performed)
- Open a blank place and install the plugin.
- Add an empty Script, an unanchored Part and two Decals sharing a texture.
- Scan and verify findings; click each result to check selection.
- Anchor the part and scan again; verify the finding disappears.
- Confirm the plugin does not modify project instances.

## Status
Initial prototype, not yet tested in Roblox Studio. No performance benchmarking, deprecated API detection, search or automatic fixes in this version.
