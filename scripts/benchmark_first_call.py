import time
import subprocess
import os

def measure_first_call(cmd_to_run):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # We need to source the lazy load script AND THEN run the command, all in one bash session
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {cmd_to_run}'

    start = time.perf_counter()
    subprocess.run(["bash", "-c", full_cmd], capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's First-Call Benchmark")
    print("============================")

    cmd = "node -v"
    times = [measure_first_call(cmd) for _ in range(5)]
    avg = sum(times) / 5
    print(f"First '{cmd}' call with lazy load: {avg:.3f}s")

if __name__ == "__main__":
    main()
