import time
import subprocess
import os

def measure_first_call(cmd):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {cmd}'

    start = time.perf_counter()
    result = subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    duration = time.perf_counter() - start

    if result.returncode != 0:
        print(f"Error: Command '{cmd}' failed with return code {result.returncode}")
        print(f"Stderr: {result.stderr}")
        return None

    return duration

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("==============================")

    cmd = "node --version"
    times = []
    for i in range(5):
        t = measure_first_call(cmd)
        if t is not None:
            times.append(t)

    if not times:
        print("All attempts failed.")
        return

    avg = sum(times) / len(times)
    print(f"First '{cmd}' call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
