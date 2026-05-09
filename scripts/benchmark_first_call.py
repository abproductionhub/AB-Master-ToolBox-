import time
import subprocess
import os

def measure_first_call(setup_cmd, test_cmd="node --version"):
    full_cmd = f'{setup_cmd}; {test_cmd}'
    start = time.perf_counter()
    subprocess.run(["bash", "-c", full_cmd], capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    print("⚡ Bolt's First-Call Latency Benchmark")
    print("=====================================")

    # Baseline: No NVM, just node (if in path, but here it's not until NVM loads)
    # We'll use a known fast command as baseline
    base_avg = sum(measure_first_call("true", "true") for _ in range(5)) / 5
    print(f"Baseline (true):      {base_avg:.3f}s")

    # Current Lazy Load First Call
    setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'
    lazy_times = [measure_first_call(setup) for _ in range(5)]
    lazy_avg = sum(lazy_times) / 5
    print(f"Current Lazy First:   {lazy_avg:.3f}s")

if __name__ == "__main__":
    main()
