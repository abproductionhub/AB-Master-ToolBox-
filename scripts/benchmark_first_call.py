import time
import subprocess
import os

def measure_first_call(lazy_load_script, command="node --version"):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))

    # Measure first call with lazy loading
    # We need to source the lazy load script and then run the command
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {command}'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    duration = time.perf_counter() - start
    return duration

def main():
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    print("⚡ Measuring first-call latency...")
    times = []
    for i in range(3):
        dur = measure_first_call(lazy_load_script)
        times.append(dur)
        print(f"  Attempt {i+1}: {dur:.3f}s")

    avg = sum(times) / len(times)
    print(f"Average first-call latency: {avg:.3f}s")

if __name__ == "__main__":
    main()
