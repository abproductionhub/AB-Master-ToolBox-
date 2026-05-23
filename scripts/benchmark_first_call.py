import time
import subprocess
import os

def measure_command(setup_cmd, command):
    full_cmd = f"{setup_cmd}; {command}"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True, executable="/bin/bash")
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Benchmark")
    print("============================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    setup_lazy = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'

    # Measure first call to node
    # We use 'node --version' as a lightweight command
    times = []
    for i in range(3):
        t = measure_command(setup_lazy, "node --version")
        times.append(t)
        print(f"Call {i+1}: {t:.3f}s")

    avg = sum(times) / len(times)
    print(f"Average first-call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
