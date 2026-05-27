import time
import subprocess
import os

def measure_first_call():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    # We use a bash command that sources the lazy load script and then runs 'node --version'
    # This simulates the first time a user runs node in a new shell.
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    start = time.perf_counter()
    subprocess.run(cmd, shell=True, capture_output=True, text=True, executable='/bin/bash')
    duration = time.perf_counter() - start
    return duration

def main():
    print("⚡ Bolt's First-Call Benchmark")
    print("=============================")

    times = [measure_first_call() for _ in range(5)]
    avg = sum(times) / len(times)

    print(f"Average first-call latency (with full NVM load): {avg:.3f}s")

if __name__ == "__main__":
    main()
