"""Record terminal input without contacting a model or executing prompts."""
import json
import os
from pathlib import Path
import sys
import tty

tty.setraw(sys.stdin.fileno())
target = Path(sys.argv[1])
target.write_bytes(b"")
target.with_suffix(".json").write_text(json.dumps({"cwd": os.getcwd(), "args": sys.argv[2:]}))
print("AGY_TEST_READY", flush=True)
with target.open("ab", buffering=0) as stream:
    while True:
        data = os.read(sys.stdin.fileno(), 65536)
        if not data:
            break
        stream.write(data)
