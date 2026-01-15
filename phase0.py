import os
import time
import argparse
import json
import uuid
import logging
import sys


def setup_logging(data_dir):
    # Ensure dir exists so we can create the log file
    os.makedirs(data_dir, exist_ok=True)

    log_file = os.path.join(data_dir, "pipeline.log")

    # Configure logging
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
        handlers=[
            logging.FileHandler(log_file),
            logging.StreamHandler(sys.stdout)
        ]
    )
    return logging.getLogger("PHASE_0")


def main():
    parser = argparse.ArgumentParser(description="Phase 0: Initialization")
    parser.add_argument("--data-dir", default="/data", help="Directory to store workflow data")
    args = parser.parse_args()

    logger = setup_logging(args.data_dir)
    logger.info("Initializing workflow...")

    # Simulate checking video source
    time.sleep(2)

    # Generate a run ID and mock metadata
    run_id = str(uuid.uuid4())[:8]
    metadata = {
        "run_id": run_id,
        "video_source": "s3://sports-data/game_footage_v1.mp4",
        "total_frames": 300,
        "status": "initialized"
    }

    output_file = os.path.join(args.data_dir, "metadata.json")
    with open(output_file, "w") as f:
        json.dump(metadata, f)

    logger.info(f"Success. Run ID: {run_id}. Metadata written to {output_file}")


if __name__ == "__main__":
    main()