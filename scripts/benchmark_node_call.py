import time
import subprocess
import os

def measure_node_call(lazy_load_script, nvm_dir):
    # Command to source the lazy-load script and then run node --version
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's Node Call Benchmark")
    print("==========================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    if not os.path.exists(lazy_load_script):
        print(f"Error: {lazy_load_script} not found")
        return

    print("Measuring 'cold start' latency of the first Node command...")

    times = []
    for i in range(5):
        t = measure_node_call(lazy_load_script, nvm_dir)
        times.append(t)
        print(f"  Attempt {i+1}: {t:.3f}s")

    avg_time = sum(times) / len(times)
    print("--------------------------")
    print(f"Average latency: {avg_time:.3f}s")

if __name__ == "__main__":
    main()
