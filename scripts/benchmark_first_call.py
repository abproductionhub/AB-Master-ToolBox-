import time
import subprocess
import os

def measure_call(cmd, env_setup):
    full_cmd = f"{env_setup} {cmd}"
    start = time.perf_counter()
    subprocess.run(full_cmd, shell=True, capture_output=True, text=True, executable="/bin/bash")
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("============================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    env_setup = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script};'

    # Measure first call to node (should be fast now)
    first_call_times = [measure_call("node --version", env_setup) for _ in range(5)]
    first_call_avg = sum(first_call_times) / 5
    print(f"First 'node --version' avg: {first_call_avg:.3f}s")

    # Measure subsequent call (should be extremely fast)
    subsequent_env = f'{env_setup} node --version > /dev/null;'
    subsequent_call_times = [measure_call("node --version", subsequent_env) for _ in range(5)]
    subsequent_call_avg = sum(subsequent_call_times) / 5
    print(f"Subsequent 'node --version' avg: {subsequent_call_avg:.3f}s")

    # Compare with full load (for baseline)
    full_load_env = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh";'
    full_load_times = [measure_call("node --version", full_load_env) for _ in range(5)]
    full_load_avg = sum(full_load_times) / 5
    print(f"Full NVM load 'node --version' avg: {full_load_avg:.3f}s")

    improvement = full_load_avg - first_call_avg
    percent = (improvement / full_load_avg) * 100
    print("----------------------------")
    print(f"Optimization win: {improvement:.3f}s ({percent:.1f}% faster first call)")

if __name__ == "__main__":
    main()
