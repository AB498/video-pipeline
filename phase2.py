import os
import time
import argparse
import glob
import logging
import sys
import random


def setup_logging(data_dir, interval):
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
    return logging.getLogger(f"PHASE_2_{interval}")


def main():
    parser = argparse.ArgumentParser(description="Phase 2: Intermediate Processor")
    parser.add_argument("--data-dir", default="/data", help="Directory to read/write data")
    parser.add_argument("--interval", required=True, help="Interval ID (e.g., 0-100)")
    args = parser.parse_args()

    logger = setup_logging(args.data_dir, args.interval)
    logger.info(f"Starting intermediate analysis for interval {args.interval}...")

    # Read the Phase 1 output for this interval
    input_filename = f"phase_1_processed_{args.interval}.txt"
    input_path = os.path.join(args.data_dir, input_filename)

    if not os.path.exists(input_path):
        logger.error(f"Phase 1 input file not found: {input_path}")
        raise FileNotFoundError(f"Missing input: {input_path}")

    with open(input_path, "r") as f:
        raw_data = f.read()

    logger.info(f"Read Phase 1 data from {input_path}")

    # Simulate intermediate processing/analysis with random duration
    analysis_time = random.uniform(1, 20)
    logger.info(f"Simulating analysis for {analysis_time:.2f} seconds...")
    time.sleep(analysis_time)

    # Generate Phase 2 output
    output_filename = f"phase_2_analyzed_{args.interval}.txt"
    output_path = os.path.join(args.data_dir, output_filename)

    analyzed_content = f"Analyzed data for interval {args.interval}\n"
    analyzed_content += f"Source: {raw_data}\n"
    analyzed_content += f"Analysis timestamp: {time.time()}"

    with open(output_path, "w") as f:
        f.write(analyzed_content)

    logger.info(f"Analysis complete. Output written to {output_path}")


if __name__ == "__main__":
    main()
