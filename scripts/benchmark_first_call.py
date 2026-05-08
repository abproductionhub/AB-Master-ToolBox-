import time
import subprocess
import os

def measure_first_call(nvm_dir, lazy_load_script, command="node -v"):
    # We need to source the lazy load script and then run the command
    # and measure the total time for that specific bash execution.
    cmd = f'export NVM_DIR="{nvm_dir}"; . "{lazy_load_script}"; {command}'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{cmd}'", shell=True, capture_output=True, text=True)
    end = time.perf_counter()

    return end - start

def main():
    print("⚡ Bolt's First-Call Latency Benchmark")
    print("====================================")

    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    if not os.path.exists(lazy_load_script):
        print(f"Error: {lazy_load_script} not found.")
        return

    print(f"Measuring latency for 'node -v' with current lazy-loading...")

    times = []
    for i in range(5):
        t = measure_first_call(nvm_dir, lazy_load_script)
        times.append(t)
        print(f"  Run {i+1}: {t:.3f}s")

    avg = sum(times) / len(times)
    print(f"\nAverage first-call latency: {avg:.3f}s")
    print("------------------------------------")
    print("Note: This includes bash startup + lazy load sourcing + first command execution.")

if __name__ == "__main__":
    main()
