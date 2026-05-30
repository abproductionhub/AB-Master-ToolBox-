import time
import subprocess
import os

def measure_command(cmd):
    start = time.perf_counter()
    subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("==============================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # Test 'node --version' with lazy loading
    # We need to source the script and then run the command in the same shell
    cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; node --version'

    times = []
    for i in range(5):
        t = measure_command(f"bash -c '{cmd}'")
        times.append(t)
        print(f"Run {i+1}: {t:.3f}s")

    avg = sum(times) / len(times)
    print("------------------------------")
    print(f"Average first call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
