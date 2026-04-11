import time
import subprocess
import os

def measure_node_call(setup_cmd):
    # We want to measure the time it takes to run 'node --version'
    # in a new bash shell that has the setup_cmd applied.
    full_cmd = f"bash -c '{setup_cmd}; node --version'"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    print("⚡ Node First Call Benchmark")
    print("===========================")

    # Current Lazy Load (sources nvm.sh on first call)
    current_lazy_setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'
    current_times = [measure_node_call(current_lazy_setup) for _ in range(3)]
    current_avg = sum(current_times) / 3
    print(f"Current lazy load first call: {current_avg:.3f}s")

    # Sync load (already sourced)
    sync_setup = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"'
    sync_times = [measure_node_call(sync_setup) for _ in range(3)]
    sync_avg = sum(sync_times) / 3
    print(f"Sync load (warm) call:        {sync_avg:.3f}s")
    # Note: sync_avg here includes the startup cost of sourcing nvm.sh EVERY time we run the command in the benchmark
    # because measure_node_call starts a NEW bash shell.

if __name__ == "__main__":
    main()
