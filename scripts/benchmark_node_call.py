import time
import subprocess
import os

def measure_node_call(lazy_load_script):
    nvm_dir = os.environ.get("NVM_DIR", os.path.expanduser("~/.nvm"))
    cmd = f"export NVM_DIR=\"{nvm_dir}\"; . {lazy_load_script}; node --version"
    start = time.perf_counter()
    subprocess.run(["bash", "-c", cmd], capture_output=True, text=True)
    return time.perf_counter() - start

def main():
    lazy_load_script = os.path.abspath("scripts/nvm-lazy-load.sh")

    print("Measuring cold start of 'node --version' with current lazy loader...")
    latencies = [measure_node_call(lazy_load_script) for _ in range(3)]
    avg_latency = sum(latencies) / len(latencies)
    print(f"Average latency: {avg_latency:.3f}s")

if __name__ == "__main__":
    main()
