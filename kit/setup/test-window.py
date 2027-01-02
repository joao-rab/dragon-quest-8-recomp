"""Smoke-test the Win32 setup without a ROM or an installation."""
import ctypes
from ctypes import wintypes
import os
from pathlib import Path
import subprocess
import sys
import time

program = Path(sys.argv[1]).resolve(strict=True)
env = os.environ.copy()
for key in ("RECOMPLAUNCHER", "RECOMPLAUNCHER_DATA"):
    env.pop(key, None)

user = ctypes.WinDLL("user32", use_last_error=True)
user.FindWindowW.argtypes = [wintypes.LPCWSTR, wintypes.LPCWSTR]
user.FindWindowW.restype = wintypes.HWND
user.GetWindowThreadProcessId.argtypes = [wintypes.HWND, ctypes.POINTER(wintypes.DWORD)]
user.PostMessageW.argtypes = [wintypes.HWND, wintypes.UINT, wintypes.WPARAM, wintypes.LPARAM]
user.IsWindowVisible.argtypes = [wintypes.HWND]

for args in ([], ["--setup"]):
    with subprocess.Popen([program, *args], env=env) as app:
        try:
            deadline = time.monotonic() + 30
            while time.monotonic() < deadline:
                if app.poll() is not None:
                    raise RuntimeError(f"Setup exited early ({app.returncode})")
                window = user.FindWindowW("ZakuroGameSetup", None)
                pid = wintypes.DWORD()
                if window and user.IsWindowVisible(window):
                    user.GetWindowThreadProcessId(window, ctypes.byref(pid))
                    if pid.value == app.pid:
                        user.PostMessageW(window, 0x0010, 0, 0)  # WM_CLOSE
                        if app.wait(timeout=10):
                            raise RuntimeError("Setup did not close cleanly")
                        break
                time.sleep(0.2)
            else:
                raise TimeoutError(f"Setup window missing for {args}")
        finally:
            if app.poll() is None:
                app.kill()
print("First launch and --setup both opened the integrated setup.")
