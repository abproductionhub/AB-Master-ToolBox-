import time
import subprocess
import os
import sys

def measure_startup(cmd):
    start = time.perf_counter()
    subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's Startup Benchmark")
    print("==========================")

    # Check if NVM_DIR is set
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))

    # Measure baseline (no NVM loading)
    base_times = [measure_startup("bash -c 'exit'") for _ in range(5)]
    base_avg = sum(base_times) / 5
    print(f"Base bash startup: {base_avg:.3f}s")

    # Measure with sync NVM loading
    sync_cmd = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"; exit'
    sync_times = [measure_startup(f"bash -c '{sync_cmd}'") for _ in range(5)]
    sync_avg = sum(sync_times) / 5
    print(f"Sync NVM startup:  {sync_avg:.3f}s")

    # Measure with lazy NVM loading (initial shell)
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))
    lazy_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; exit'
    lazy_times = [measure_startup(f"bash -c '{lazy_cmd}'") for _ in range(5)]
    lazy_avg = sum(lazy_times) / 5
    print(f"Lazy NVM startup:  {lazy_avg:.3f}s")

    improvement = sync_avg - lazy_avg
    percent = (improvement / sync_avg) * 100

    print("--------------------------")
    print(f"Optimization win:  {improvement:.3f}s ({percent:.1f}% faster shell startup)")

    # Measure first node call latency
    print("\n⚡ First Call Latency")
    print("==========================")
    node_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node -v'
    node_start = time.perf_counter()
    subprocess.run(f"bash -c '{node_cmd}'", shell=True, capture_output=True, text=True)
    node_latency = time.perf_counter() - node_start
    print(f"First node call:   {node_latency:.3f}s")

if __name__ == "__main__":
    main()
