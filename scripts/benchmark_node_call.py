import time
import subprocess
import os

def measure_node_call(setup_cmd):
    # Use a command that is unlikely to be shimmed by anything else
    full_cmd = f"bash -c '{setup_cmd}; node --version'"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    print("⚡ Bolt's Node Call Benchmark")
    print("===========================")

    # Measure with lazy NVM loading
    lazy_setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'
    lazy_times = [measure_node_call(lazy_setup) for _ in range(5)]
    lazy_avg = sum(lazy_times) / 5
    print(f"Lazy NVM first node call: {lazy_avg:.3f}s")

if __name__ == "__main__":
    main()
