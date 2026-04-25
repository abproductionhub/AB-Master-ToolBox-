import time
import subprocess
import os
import sys

def measure_first_call(cmd):
    start = time.perf_counter()
    subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Benchmark")
    print("=============================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # Baseline: node call without NVM (if node is in path, might fail if not installed system-wide)
    # But here we want to compare current lazy-load vs optimized lazy-load.

    # Current lazy-load behavior:
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    times = []
    for _ in range(5):
        times.append(measure_first_call(f"bash -c '{cmd}'"))

    avg = sum(times) / len(times)
    print(f"First 'node --version' call latency: {avg:.3f}s")

    if avg < 0.050:
        print("✅ Target met (< 50ms)")
    else:
        print("❌ Target not met (> 50ms)")

if __name__ == "__main__":
    main()
