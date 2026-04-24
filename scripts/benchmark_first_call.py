import time
import subprocess
import os

def measure_first_call(cmd_to_run):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    # We want to measure how long it takes to run the command in a fresh shell where NVM is lazy-loaded
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {cmd_to_run}'

    start = time.perf_counter()
    subprocess.run(["bash", "-c", full_cmd], capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Latency Benchmark")
    print("=====================================")

    times = [measure_first_call("node --version") for _ in range(5)]
    avg = sum(times) / len(times)

    print(f"Average 'node --version' first-call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
