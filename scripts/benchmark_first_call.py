import time
import subprocess
import os

def measure_command(setup_cmd, test_cmd):
    full_cmd = f"{setup_cmd}; {test_cmd}"
    start = time.perf_counter()
    subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Latency Benchmark")
    print("=====================================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    setup_lazy = f'export NVM_DIR="{nvm_dir}"; . "{lazy_load_script}"'

    # Measure first node call
    first_times = []
    for _ in range(3):
        t = measure_command(setup_lazy, "node --version")
        first_times.append(t)

    avg_first = sum(first_times) / len(first_times)
    print(f"First 'node --version' call: {avg_first:.3f}s")

    # Measure subsequent node call in same session
    setup_subsequent = f'{setup_lazy}; node --version > /dev/null'
    subsequent_times = []
    for _ in range(5):
        t = measure_command(setup_subsequent, "node --version")
        subsequent_times.append(t)

    avg_subsequent = sum(subsequent_times) / len(subsequent_times)
    print(f"Subsequent 'node --version' call: {avg_subsequent:.3f}s")

if __name__ == "__main__":
    main()
