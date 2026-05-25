import time
import subprocess
import os

def measure_command(cmd, setup=""):
    full_cmd = f"{setup} {cmd}"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True, executable='/bin/bash')
    return time.perf_counter() - start

def main():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script};'

    print("Measuring first call latency...")
    times = []
    for _ in range(3):
        t = measure_command("node --version", setup)
        times.append(t)
        print(f"Call: {t:.3f}s")

    avg = sum(times) / len(times)
    print(f"Average first call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
