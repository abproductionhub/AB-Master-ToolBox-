import time
import subprocess
import os

def measure_first_call(lazy_load_script, nvm_dir):
    # Command to source lazy load and then run node --version
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'
    start = time.perf_counter()
    subprocess.run(f"bash -c '{cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    times = [measure_first_call(lazy_load_script, nvm_dir) for _ in range(5)]
    avg = sum(times) / 5
    print(f"First node call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
