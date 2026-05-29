import time
import subprocess
import os

def measure_command(cmd, setup=""):
    full_cmd = f"{setup}; {cmd}"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True, executable="/bin/bash")
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Benchmark")
    print("============================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))
    setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'

    # Measure first call to node
    first_call = measure_command("node --version", setup)
    print(f"First 'node' call:  {first_call:.3f}s")

    # Measure second call to node (should be fast as NVM is loaded)
    second_call = measure_command("node --version", f"{setup}; node --version")
    print(f"Second 'node' call: {second_call:.3f}s")

if __name__ == "__main__":
    main()
