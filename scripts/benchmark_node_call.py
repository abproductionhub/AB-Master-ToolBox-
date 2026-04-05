import time
import subprocess
import os

def measure_node_call():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    # We need to measure the time it takes to run 'node --version'
    # in a shell that has just sourced the lazy loader.
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

print(f"First node call latency: {measure_node_call():.3f}s")
