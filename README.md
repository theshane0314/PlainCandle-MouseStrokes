# PlainCandle MouseStrokes

Tiny Windows utility that lets you drive the mouse cursor from the keyboard. Pick any letter or digit, map it to **Move Up / Down / Left / Right**, **Left Click**, or **Right Click**, and toggle the whole thing on/off with **F8**.

Built as a single PowerShell script with a WinForms UI and a low-level keyboard hook. No install, no dependencies beyond what ships with Windows.

## Run it

Double-click `PlainCandle MouseStrokes.bat`, or from a terminal:

```
powershell -ExecutionPolicy Bypass -File "PlainCandle MouseStrokes.ps1"
```

## Use it

1. Add rows for each key you want to bind.
2. Tune **Pixels per step** (how far the cursor jumps per tick) and **Update every (ms)** (tick rate).
3. Hit **START** or press **F8**. Bound keys are intercepted globally and stop reaching other apps until you toggle off.
4. Minimizing hides to the tray; right-click the tray icon to exit.

Defaults: `Q W E R` = up / down / left / right.

## Notes

- Requires Windows. Uses `user32.dll` (`SetWindowsHookEx`, `mouse_event`, `SetCursorPos`).
- The script installs a global low-level keyboard hook while active — same mechanism AutoHotkey uses. Some anti-cheat / kernel-level input drivers will block it.
- Single file, no telemetry, no network.
