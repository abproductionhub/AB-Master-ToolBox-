import time
import subprocess
import os

def measure_first_call(shim_script):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    # Command to source the shim and then run 'node --version'
    # We use 'command -v node' to see where it is, but 'node --version' is a better test of execution.
    cmd = f'export NVM_DIR="{nvm_dir}"; . {shim_script}; node --version'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Latency Benchmark")
    print("=====================================")

    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    times = [measure_first_call(lazy_load_script) for _ in range(5)]
    avg = sum(times) / 5

    print(f"Average latency for first 'node' call: {avg:.3f}s")

if __name__ == "__main__":
    main()
