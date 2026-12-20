"""Run a Lua 5.1 script under LuaJIT (lupa). Usage: python runlua.py script.lua [args...]
The script sees the args in the global table `arg` (arg[1] ...)."""
import sys
import lupa.luajit21 as lj

rt = lj.LuaRuntime(unpack_returned_tuples=True)
g = rt.globals()
g.arg = rt.table_from(sys.argv[2:])
with open(sys.argv[1], encoding="utf-8") as f:
    src = f.read()
rt.execute(src)
