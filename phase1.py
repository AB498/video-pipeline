import os
import time
import argparse
import logging
import sys
import random


def setup_logging(data_dir, interval):
    # Ensure dir exists (in case running standalone)
    os.makedirs(data_dir, exist_ok=True)

    log_file = os.path.join(data_dir, "pipeline.log")

    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
        handlers=[
            logging.FileHandler(log_file),
            logging.StreamHandler(sys.stdout)
        ]
    )
    return logging.getLogger(f"PHASE_1_{interval}")


def main():
    parser = argparse.ArgumentParser(description="Phase 1: Fan-out Processor")
    parser.add_argument("--data-dir", default="/data", help="Directory to read/write data")
    parser.add_argument("--interval", required=True, help="Interval ID (e.g., 0-100)")
    args = parser.parse_args()

    logger = setup_logging(args.data_dir, args.interval)
    logger.info(f"Starting heavy processing for interval {args.interval}...")

    # Simulate heavy CPU load with random duration to demonstrate dynamic parallelization
    processing_time = random.uniform(1, 60)
    logger.info(f"Simulating processing for {processing_time:.2f} seconds...")
    time.sleep(processing_time)

    # Generate output
    output_filename = f"phase_1_processed_{args.interval}.txt"
    output_path = os.path.join(args.data_dir, output_filename)

    content = f"Raw frame data for interval {args.interval} processed at {time.time()}"

    with open(output_path, "w") as f:
        f.write(content)

    logger.info(f"Finished processing. Output created at {output_path}")


if __name__ == "__main__":
    main()