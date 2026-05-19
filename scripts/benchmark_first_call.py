import time
import subprocess
import os

def measure_first_call(command, mode="lazy"):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    # Use relative path for portability
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    if mode == "lazy":
        # First call after sourcing lazy-load.sh
        full_cmd = f'export NVM_DIR="{nvm_dir}"; . "{lazy_load_script}"; {command} --version'
    elif mode == "sync":
        # Sourcing nvm.sh then calling node
        full_cmd = f'export NVM_DIR="{nvm_dir}"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"; {command} --version'
    elif mode == "direct":
        # Calling node directly assuming it's already in path (for reference)
        # We find the path first
        node_path = subprocess.run(f"bash -c 'export NVM_DIR=\"{nvm_dir}\"; [ -s \"$NVM_DIR/nvm.sh\" ] && . \"$NVM_DIR/nvm.sh\"; which node'", shell=True, capture_output=True, text=True).stdout.strip()
        if not node_path:
            return None
        full_cmd = f'"{node_path}" --version'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("============================")

    # Time to get 'node --version' including NVM initialization
    sync_times = [measure_first_call("node", mode="sync") for _ in range(5)]
    sync_avg = sum(sync_times) / 5
    print(f"Sync NVM (init + call):  {sync_avg:.3f}s")

    # Time to get 'node --version' when lazy loading is used (it triggers full NVM init or fast path)
    lazy_times = [measure_first_call("node", mode="lazy") for _ in range(5)]
    lazy_avg = sum(lazy_times) / 5
    print(f"Lazy NVM (first call):   {lazy_avg:.3f}s")

    # Direct call (no NVM init overhead)
    direct_time = measure_first_call("node", mode="direct")
    if direct_time is not None:
        direct_times = [measure_first_call("node", mode="direct") for _ in range(5)]
        direct_avg = sum(direct_times) / 5
        print(f"Direct call (no init):   {direct_avg:.3f}s")

if __name__ == "__main__":
    main()
