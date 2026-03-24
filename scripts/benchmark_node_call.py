import time
import subprocess
import os

def measure_first_call(lazy_load_script, cmd="node --version"):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    full_cmd = f'export NVM_DIR="{nvm_dir}"; . {lazy_load_script}; {cmd}'

    start = time.perf_counter()
    subprocess.run(f"bash -c '{full_cmd}'", shell=True, capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    print("⚡ Bolt's Node First-Call Benchmark")
    print("==================================")

    lazy_load_script = os.path.abspath(os.path.join(os.path.dirname(__file__), "nvm-lazy-load.sh"))

    # measure first-call latency (avg of 3 to account for variations, though each is a fresh bash session)
    latencies = [measure_first_call(lazy_load_script) for _ in range(3)]
    avg_latency = sum(latencies) / len(latencies)

    print(f"First 'node --version' call latency: {avg_latency:.3f}s")

if __name__ == "__main__":
    main()
