import time
import subprocess
import os

def measure_first_call(cmd_to_run):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # We want to measure the time it takes to run 'node --version' in a shell that has the lazy load script sourced.
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {cmd_to_run}'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    first_call_time = measure_first_call("node --version")
    print(f"First 'node --version' call: {first_call_time:.3f}s")

    # Measure second call in the same session to see the difference (though here it's a new bash instance)
    # But let's just compare it to a raw node call if node is already in path (it might not be)

    # Try to find where node is after nvm is loaded
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    find_node_cmd = f'export NVM_DIR="{nvm_dir}"; . "$NVM_DIR/nvm.sh"; which node'
    node_path = subprocess.check_output(f"bash -c '{find_node_cmd}'", shell=True, text=True).strip()

    if node_path:
        start = time.perf_counter()
        subprocess.run(f"{node_path} --version", shell=True, capture_output=True, text=True)
        raw_call_time = time.perf_counter() - start
        print(f"Raw 'node --version' call:   {raw_call_time:.3f}s")

        overhead = first_call_time - raw_call_time
        print(f"First call overhead:        {overhead:.3f}s")

if __name__ == "__main__":
    main()
