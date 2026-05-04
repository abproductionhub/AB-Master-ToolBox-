import time
import subprocess
import os

def measure_first_call():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # We need to simulate a fresh shell where nvm-lazy-load.sh is sourced
    # and then 'node --version' is called.
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    start = time.perf_counter()
    subprocess.run(["bash", "-c", cmd], capture_output=True, text=True)
    end = time.perf_counter()

    return end - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    times = []
    for i in range(5):
        latency = measure_first_call()
        times.append(latency)
        print(f"Run {i+1}: {latency:.3f}s")

    avg = sum(times) / len(times)
    print("-----------------------------")
    print(f"Average first-call latency: {avg:.3f}s")

    if avg > 0.050:
        print("❌ Latency is too high! (> 50ms)")
    else:
        print("✅ Latency is optimal! (< 50ms)")

if __name__ == "__main__":
    main()
