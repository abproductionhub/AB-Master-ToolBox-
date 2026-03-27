import time
import subprocess
import os

def measure_node_call(setup_cmd):
    full_cmd = f"{setup_cmd}; node --version"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True, executable='/bin/bash')
    return time.perf_counter() - start

def main():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    setup_lazy = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'

    print("Measuring 'node --version' with current lazy load (first call)...")
    times = [measure_node_call(setup_lazy) for _ in range(3)]
    avg = sum(times) / len(times)
    print(f"Average time: {avg:.3f}s")

if __name__ == "__main__":
    main()
