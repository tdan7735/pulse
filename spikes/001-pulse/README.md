# Codex → Blood → SwiftUI
Run `bash spikes/001-pulse/run.sh` from Pulse with Codex signed in, Python 3, Blood and Xcode installed. Relaunch for a fresh snapshot.

## Verdict: PARTIAL
Codex returned both windows. A compiled Swift check confirmed the view model converts the returned percentages using a static Blood library. The standalone demo launched. This is not the sandboxed WidgetKit build: replace the Python transport and verify signed app data sharing separately.
