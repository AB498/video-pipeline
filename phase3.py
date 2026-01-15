import os
import time
import argparse
import glob
import logging
import sys


def setup_logging(data_dir):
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
    return logging.getLogger("PHASE_3_AGGREGATOR")


def main():
    parser = argparse.ArgumentParser(description="Phase 3: Aggregator")
    parser.add_argument("--data-dir", default="/data", help="Directory to read/write data")
    args = parser.parse_args()

    logger = setup_logging(args.data_dir)
    logger.info("Starting aggregation of all results...")

    # Find all output files from Phase 2
    pattern = os.path.join(args.data_dir, "phase_2_analyzed_*.txt")
    files = sorted(glob.glob(pattern))

    if not files:
        logger.warning("No Phase 2 files found to aggregate!")

    aggregated_content = []
    for filepath in files:
        with open(filepath, "r") as f:
            aggregated_content.append(f.read().strip())
        logger.info(f"Merged file: {os.path.basename(filepath)}")

    # Simulate final rendering time
    time.sleep(4)

    # Write final result
    final_output = os.path.join(args.data_dir, "final_video_manifest.txt")
    with open(final_output, "w") as f:
        f.write("\n".join(aggregated_content))
        f.write("\n\n[FINAL PIPELINE COMPLETE]")

    logger.info(f"Aggregation complete. Final manifest: {final_output}")


if __name__ == "__main__":
    main()