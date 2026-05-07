import time
import subprocess
import os

def measure_first_call(command, setup_script):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    cmd = f'export NVM_DIR="{nvm_dir}"; . {setup_script}; {command} --version'
    start = time.perf_counter()
    subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    print(f"Measuring first 'node --version' call with {lazy_load_script}...")
    times = [measure_first_call("node", lazy_load_script) for _ in range(3)]
    avg = sum(times) / len(times)
    print(f"Average first call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
