import subprocess
import time
import os

def measure_first_call():
    nvm_dir = os.path.expanduser("~/.nvm")
    script_path = "scripts/nvm-lazy-load.sh"

    # We need a shell that sources the lazy-load script and then runs node
    cmd = f'export NVM_DIR="{nvm_dir}"; source {script_path}; node --version'

    start = time.perf_counter()
    subprocess.run(["bash", "-c", cmd], capture_output=True)
    end = time.perf_counter()

    return (end - start) * 1000

if __name__ == "__main__":
    latencies = []
    for _ in range(5):
        latencies.append(measure_first_call())

    avg = sum(latencies) / len(latencies)
    print(f"Average first call latency: {avg:.2f}ms")
