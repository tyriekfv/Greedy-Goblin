"""Runs every tests/test-*.lua at the same time with Lua 5.1 (pip install lupa). Exit code 0 = all passed."""
import glob, os, subprocess, sys
RUN = ("import sys\nfrom lupa import lua51\nL = lua51.LuaRuntime()\n"
       "L.execute(\"os.exit=function(c) error('EXIT '..tostring(c),0) end\")\n"
       "try: L.globals().dofile(sys.argv[1])\n"
       "except Exception as e:\n    s = str(e).split('\\n')[0]\n    if s != 'EXIT 0': print(e); sys.exit(1)\n")
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
jobs = [(f, subprocess.Popen([sys.executable, "-c", RUN, f], cwd=root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8"))
        for f in sorted(f"tests/{os.path.basename(p)}" for p in glob.glob(os.path.join(root, "tests", "test-*.lua")))]
bad = 0
for f, p in jobs:
    out = p.communicate()[0]
    lines = [l for l in out.splitlines() if "FAIL" in l or "passed" in l]
    if p.returncode: bad += 1; lines = lines or out.splitlines()[-15:]
    print(f, *lines, sep="\n  ")
sys.exit(1 if bad else 0)
