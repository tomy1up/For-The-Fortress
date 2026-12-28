"""Lance une simulation Godot sans fenêtre, en priorité minimale : le jeu du porteur et les tests des autres sessions passent avant.
Windows range d'office un tel processus sur les cœurs économes, où une régression en cours peut le geler (0 % de processeur pendant dix minutes, 28 décembre 2026) : on lève cette restriction (EcoQoS)."""
import ctypes, os, subprocess
from ctypes import wintypes as w
GODOT = "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64.exe" # exécutable réel, pas l'enveloppe console : c'est lui qu'il faut régler
class _Throttle(ctypes.Structure): _fields_ = [("Version", w.ULONG), ("ControlMask", w.ULONG), ("StateMask", w.ULONG)]
_k = ctypes.WinDLL("kernel32", use_last_error=True); _k.SetProcessInformation.argtypes = [w.HANDLE, ctypes.c_int, ctypes.c_void_p, w.DWORD]
def godot(project, script, env, timeout=1800):
    p = subprocess.Popen([GODOT, "--headless", "--path", str(project), "--script", str(script)], env={**os.environ, **env}, stdout=subprocess.PIPE, stderr=subprocess.PIPE, stdin=subprocess.DEVNULL, text=True, encoding="utf-8", errors="replace", creationflags=0x08000040)
    s = _Throttle(1, 1, 0); _k.SetProcessInformation(int(p._handle), 4, ctypes.byref(s), ctypes.sizeof(s))
    try: out, err = p.communicate(timeout=timeout)
    except subprocess.TimeoutExpired: p.kill(); p.communicate(); raise
    return p.returncode, out, err
