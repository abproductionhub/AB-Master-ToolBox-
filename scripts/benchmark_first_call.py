import time
import subprocess
import os

def measure_first_call(cmd_to_run):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # We source the lazy load script and then run the command
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {cmd_to_run}'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    times = []
    for _ in range(3):
        t = measure_first_call("node --version")
        times.append(t)
        print(f"First 'node' call: {t:.3f}s")

    avg = sum(times) / len(times)
    print(f"Average: {avg:.3f}s")

if __name__ == "__main__":
    main()
