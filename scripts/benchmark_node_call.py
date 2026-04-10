import time
import subprocess
import os

def measure_node_call(setup_cmd):
    # We use -i to simulate interactive shell if needed, but here -c is enough
    # if we source the script.
    # We want to measure the time to run 'node --version'
    full_cmd = f"{setup_cmd}; node --version"
    start = time.perf_counter()
    subprocess.run(["bash", "-c", full_cmd], capture_output=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's Node Call Benchmark")
    print("===========================")
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))

    # Sync loading
    sync_setup = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"'
    sync_times = [measure_node_call(sync_setup) for _ in range(3)]
    sync_avg = sum(sync_times) / 3
    print(f"Sync NVM (node --version): {sync_avg:.3f}s")

    # Lazy loading (first call)
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))
    lazy_setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'
    lazy_times = [measure_node_call(lazy_setup) for _ in range(3)]
    lazy_avg = sum(lazy_times) / 3
    print(f"Lazy NVM (first call):    {lazy_avg:.3f}s")

    improvement = sync_avg - lazy_avg
    print("---------------------------")
    if improvement > 0:
        print(f"Lazy loading saves {improvement:.3f}s on startup, but first call still takes {lazy_avg:.3f}s")
    else:
        print(f"Lazy loading first call is actually slower by {-improvement:.3f}s (overhead of loading NVM on demand)")

if __name__ == "__main__":
    main()
