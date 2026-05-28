import time
import subprocess
import os

def measure_first_call(command):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # We source the lazy load script and then run the command.
    # We time the whole thing, but the bash startup is very fast (~0.005s),
    # so most of the time will be NVM loading on first call.
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {command} --version'

    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True, executable='/bin/bash')
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("==============================")

    # Measure first call to node
    node_times = [measure_first_call("node") for _ in range(3)]
    node_avg = sum(node_times) / len(node_times)
    print(f"First 'node' call: {node_avg:.3f}s")

    # For comparison, a direct call (if node is already in path - though here we want to see what happens after NVM is loaded)
    # But the above already includes the lazy load script sourcing.

if __name__ == "__main__":
    main()
