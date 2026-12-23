#!/bin/sh
set -eu
/usr/bin/python3 - <<'PY'
import contextlib, io, os, runpy, subprocess, sys, time
cli = runpy.run_path('bin/caffeinate-idle')
parse, run = cli['parse'], cli['run']
events = []
class Mock:
    def display(self, flags): events.append(flags)
    def activity(self): events.append('wake')
    def power(self): events.append('ac')
run.__globals__['Desktop'] = Mock
for args, expected in [([],4),(['-i'],4),(['-d'],8),(['-di'],12),(['-id'],12)]:
    events.clear()
    assert run(parse(args + ['true'])) == 0
    assert events == [expected], events
assert run(parse(['-t','1','-w','999999','--','sh','-c','exit 23'])) == 23
assert run(parse(['-d','--','test','two words','=','two words'])) == 0
events.clear()
assert run(parse(['-su','true'])) == 0
assert events[:3] == ['wake',8,'ac']
with contextlib.redirect_stderr(io.StringIO()):
    for args in [['-t','0'],['-t','bad'],['-w','-1'],['-m'],['-x']]:
        try: parse(args)
        except SystemExit as e: assert e.code == 2
        else: raise AssertionError(args)
    assert parse(['-dimsu']).d
start = time.monotonic()
class Terminal(io.StringIO):
    def isatty(self): return True
with contextlib.redirect_stderr(Terminal()) as err, contextlib.redirect_stdout(Terminal()) as out:
    assert run(parse(['-t','1'])) == 0
assert not err.getvalue() and not out.getvalue()
assert time.monotonic() - start >= 1
with subprocess.Popen(['sleep','0.2']) as child:
    assert run(parse(['-w',str(child.pid),'-t','5'])) == 0
    assert child.poll() == 0
print('All command tests passed.')
PY
