import time
import subprocess
import os

def measure_first_call():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # We want to measure how long 'node --version' takes in a shell that has lazy loaded NVM
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{cmd}'", shell=True, capture_output=True, text=True)
    end = time.perf_counter()

    return end - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    times = [measure_first_call() for _ in range(5)]
    avg = sum(times) / 5
    print(f"Average first 'node' call time: {avg:.3f}s")

if __name__ == "__main__":
    main()
