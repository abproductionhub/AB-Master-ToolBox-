import time
import subprocess
import os

def measure_first_call(cmd):
    start = time.perf_counter()
    subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("==========================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # Command to measure first call of 'node --version' with lazy loading
    # We need to make sure node is NOT in the path already, or use a clean environment
    test_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    times = []
    for _ in range(5):
        t = measure_first_call(f"bash -c '{test_cmd}'")
        times.append(t)

    avg = sum(times) / 5
    print(f"First 'node --version' call with current lazy loading: {avg:.3f}s")

if __name__ == "__main__":
    main()
