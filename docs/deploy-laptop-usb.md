# Deploy on a laptop + Reachy Mini Lite (USB)

Use this when the **conversation app and daemon run on the same laptop** and the robot is connected by **USB-C or USB-A**. Audio and video come **from the robot**, not the laptop mic or webcam.

## One-time setup

1. **Python 3.10+** (3.12 recommended) and **git**.
2. Clone the repo and create a venv at the repo root:

   ```powershell
   cd path\to\reachymate
   uv venv --python 3.12
   .\.venv\Scripts\Activate.ps1
   ```

3. Install the **Reachy Mini SDK** and this app in the **same** environment:

   ```powershell
   uv pip install reachy-mini
   uv pip install -e .
   ```

   Optional extras (same shell):

   ```powershell
   uv pip install -e ".[yolo_vision]"           # head tracker: --head-tracker yolo
   uv pip install -e ".[receptionist,yolo_vision]"   # receptionist + YOLO
   ```

4. **OpenAI API key**: copy `.env.example` to `.env` and set `OPENAI_API_KEY=...`, or export `OPENAI_API_KEY` before starting. Never commit `.env`.

5. **Receptionist only**: install [ffmpeg](https://ffmpeg.org/download.html) and ensure `ffmpeg` is on `PATH`. First run downloads large models (YOLO, InsightFace, Whisper).

## Every session (order matters)

1. Power on **Reachy Mini Lite** and plug in **USB** (use a data-capable cable; try another port if the robot is not detected).

2. **Terminal A — daemon** (leave running):

   ```powershell
   cd path\to\reachymate
   .\.venv\Scripts\Activate.ps1
   reachy-mini-daemon
   ```

   If that command is not found, try `reachy-mini` per your installed SDK version. Wait until the daemon reports a connected robot (no “timeout while waiting for connection”).

3. **Terminal B — ReachyConvoMate**:

   ```powershell
   cd path\to\reachymate
   .\.venv\Scripts\Activate.ps1
   reachy-convo-mate --gradio
   ```

   **Receptionist + dashboard + YOLO** (typical):

   ```powershell
   reachy-convo-mate --gradio --receptionist --head-tracker yolo
   ```

4. Open **http://127.0.0.1:7860/** in a browser. Receptionist UI: **http://127.0.0.1:7860/receptionist/**.

### Optional: one command from the repo (app only)

After the daemon is running, from the repo root:

```powershell
.\scripts\run-reachymate-laptop.ps1
.\scripts\run-reachymate-laptop.ps1 -Receptionist
```

## Flags that match this hardware

- **USB Lite** uses the default media backend. Do **not** pass `--wireless-version` for a wired robot.
- **`--on-device`** is for **wireless** + GStreamer on the same machine, not for normal USB Lite.

## Alternative: start from the daemon UI

After `pip install -e .`, restart the daemon once so it discovers the `reachy_mini_apps` entry point. Then start **ReachyConvoMate** from the daemon **Applications** list instead of Terminal B.

## If something breaks

- **Timeout / robot not found**: USB cable, port, power; start **daemon before** the app. See [`microphone-and-camera.md`](microphone-and-camera.md).
- **App missing in daemon**: app and daemon must use the **same** venv; reinstall `uv pip install -e .` and restart the daemon. See [`../install.md`](../install.md).
