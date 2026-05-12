import time
import subprocess
import os

def measure_first_call(command, setup_cmd):
    full_cmd = f"{setup_cmd}; {command}"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True, executable="/bin/bash")
    return time.perf_counter() - start

def main():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    setup_lazy = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'

    print("Measuring first 'node -v' call with current lazy load...")
    times = [measure_first_call("node -v", setup_lazy) for _ in range(5)]
    avg = sum(times) / 5
    print(f"Average first call time: {avg:.3f}s")

if __name__ == "__main__":
    main()
