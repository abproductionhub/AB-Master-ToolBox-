import time
import subprocess
import os

def measure_first_call(lazy_load_script):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    # Command to source lazy-load and then run node --version
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    if not os.path.exists(lazy_load_script):
        print(f"Error: {lazy_load_script} not found")
        return

    times = []
    for i in range(5):
        t = measure_first_call(lazy_load_script)
        times.append(t)
        print(f"Call {i+1}: {t:.3f}s")

    avg = sum(times) / 5
    print("-----------------------------")
    print(f"Average first node call: {avg:.3f}s")

    if avg < 0.050:
        print("✅ Performance target met (< 50ms)")
    else:
        print("❌ Performance target NOT met (> 50ms)")

if __name__ == "__main__":
    main()
