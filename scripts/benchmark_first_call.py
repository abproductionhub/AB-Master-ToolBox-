import time
import subprocess
import os

def measure_first_call(cmd_to_run, setup_cmd):
    # We want to measure the time it takes to run a command in a new shell
    # where the setup_cmd (lazy loading) has been run.
    full_cmd = f'{setup_cmd}; {cmd_to_run}'
    start = time.perf_counter()
    subprocess.run(['bash', '-c', full_cmd], capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    setup_lazy = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}'
    setup_sync = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"'

    print("Measuring 'node --version'...")

    # Sync (Full NVM load)
    sync_times = [measure_first_call("node --version", setup_sync) for _ in range(5)]
    sync_avg = sum(sync_times) / 5
    print(f"Sync NVM first call:  {sync_avg:.3f}s")

    # Lazy (Optimized implementation)
    lazy_times = [measure_first_call("node --version", setup_lazy) for _ in range(5)]
    lazy_avg = sum(lazy_times) / 5
    print(f"Lazy NVM first call:  {lazy_avg:.3f}s")

    print("-----------------------------")
    if lazy_avg > 0:
        diff = sync_avg - lazy_avg
        print(f"Difference: {diff:.3f}s")

if __name__ == "__main__":
    main()
