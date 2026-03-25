import time
import subprocess
import os
import sys

def measure_node_call(setup_cmd):
    # We want to measure the time it takes to run 'node --version'
    # in a fresh shell that has been set up with the given command.
    full_cmd = f"bash -c '{setup_cmd} node --version'"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's Node First-Call Benchmark")
    print("====================================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # Baseline: Sync NVM loading (already loaded in the shell)
    sync_setup = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh";'
    sync_times = [measure_node_call(sync_setup) for _ in range(3)]
    sync_avg = sum(sync_times) / len(sync_times)
    print(f"Sync NVM (Node call):  {sync_avg:.3f}s")

    # Current Lazy loading: Shim triggers full NVM load
    lazy_setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script};'
    lazy_times = [measure_node_call(lazy_setup) for _ in range(3)]
    lazy_avg = sum(lazy_times) / len(lazy_times)
    print(f"Lazy NVM (Node call):  {lazy_avg:.3f}s")

if __name__ == "__main__":
    main()
