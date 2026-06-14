import time
import subprocess
import os

def measure_first_call():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # Measure how long it takes to run 'node --version' in a new bash session
    # that has sourced the lazy loader.
    # We must ensure NODE_VERSION_PATH is NOT inherited from the parent environment
    # to accurately measure the first call within that new session.
    cmd = f'export NVM_DIR="{nvm_dir}"; unset NODE_VERSION_PATH; . {lazy_load_script}; node --version'

    start = time.perf_counter()
    subprocess.run(["bash", "-c", cmd], capture_output=True, text=True)
    end = time.perf_counter()

    return end - start

if __name__ == "__main__":
    print("⚡ Bolt's First-Call Benchmark")
    print("============================")
    times = [measure_first_call() for _ in range(5)]
    avg = sum(times) / len(times)
    print(f"Average first Node call latency: {avg:.3f}s")
