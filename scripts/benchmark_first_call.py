import time
import subprocess
import os

def measure_first_call(cmd_to_run):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # We want to measure how long it takes to run 'node -v' in a shell that has the lazy loader sourced
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {cmd_to_run}'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First Call Benchmark")
    print("=============================")

    node_v_time = measure_first_call("node -v")
    print(f"First 'node -v' call with lazy loading: {node_v_time:.3f}s")

    # Compare with a shell that already has node in path (roughly)
    # We can estimate this by running node -v directly if it's already in path,
    # but to be fair we should compare it to the base bash startup + node -v execution.

    base_startup = 0.006 # from previous run

    # Find where node is currently (if it is)
    node_path_proc = subprocess.run("which node", shell=True, capture_output=True, text=True)
    if node_path_proc.returncode == 0:
        node_path = node_path_proc.stdout.strip()
        start = time.perf_counter()
        subprocess.run(f"{node_path} -v", shell=True, capture_output=True, text=True)
        node_exec_only = time.perf_counter() - start
        print(f"Direct 'node -v' execution:           {node_exec_only:.3f}s")
        print(f"Overhead:                             {node_v_time - (base_startup + node_exec_only):.3f}s")

if __name__ == "__main__":
    main()
