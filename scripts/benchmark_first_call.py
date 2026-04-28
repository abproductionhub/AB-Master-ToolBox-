import time
import subprocess
import os
import sys

def measure_first_call(lazy_load_script_path):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    # Command to source the lazy load script and then run node --version
    # We use a fresh bash session for each measurement
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script_path}; node --version'

    start = time.perf_counter()
    subprocess.run(["bash", "-c", cmd], capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Benchmark")
    print("==========================")

    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")
    if not os.path.exists(lazy_load_script):
        print(f"Error: {lazy_load_script} not found")
        sys.exit(1)

    print(f"Measuring latency of the first 'node' command...")

    # Warm up
    measure_first_call(lazy_load_script)

    times = []
    for i in range(5):
        t = measure_first_call(lazy_load_script)
        times.append(t)
        print(f"  Attempt {i+1}: {t:.3f}s")

    avg = sum(times) / len(times)
    print("--------------------------")
    print(f"Average First Node Call: {avg:.3f}s")

    if avg < 0.050:
        print("✅ Performance Target Met (< 50ms)")
    else:
        print("❌ Performance Target Not Met (> 50ms)")

if __name__ == "__main__":
    main()
