import time
import subprocess
import os
import sys

def measure_node_call(setup_cmd):
    """
    Measures the time it takes for a cold-start 'node --version' call.
    """
    full_cmd = f"{setup_cmd}; node --version"
    start = time.perf_counter()
    # Using check=True to ensure errors are caught and shell=True for sourcing scripts
    subprocess.run(["bash", "-c", full_cmd], capture_output=True, text=True, check=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's Node Call Latency Benchmark")
    print("====================================")

    # Dynamically resolve NVM_DIR and script path
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    script_dir = os.path.dirname(os.path.abspath(__file__))
    lazy_load_script = os.path.join(script_dir, "nvm-lazy-load.sh")

    if not os.path.exists(lazy_load_script):
        print(f"Error: {lazy_load_script} not found.")
        sys.exit(1)

    setup_lazy = f'export NVM_DIR="{nvm_dir}"; . "{lazy_load_script}"'
    setup_sync = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"'

    try:
        # Warm up to minimize system variation
        measure_node_call(setup_lazy)
        measure_node_call(setup_sync)

        print("Measuring 'node --version' cold start latency (averaging 3 runs)...")

        lazy_times = []
        for _ in range(3):
            lazy_times.append(measure_node_call(setup_lazy))
        lazy_avg = sum(lazy_times) / 3
        print(f"Lazy load first call (with fast-path): {lazy_avg:.3f}s")

        sync_times = []
        for _ in range(3):
            sync_times.append(measure_node_call(setup_sync))
        sync_avg = sum(sync_times) / 3
        print(f"Sync load (NVM already loaded):      {sync_avg:.3f}s")

        overhead = lazy_avg - sync_avg
        print("------------------------------------")
        if overhead > 0.05:
            print(f"Status: Bottleneck found. Delay on first Node call: {overhead:.3f}s")
        else:
            print(f"Status: Optimization successful. Overhead is minimal: {overhead:.3f}s")

    except subprocess.CalledProcessError as e:
        print(f"Error during benchmark execution: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
