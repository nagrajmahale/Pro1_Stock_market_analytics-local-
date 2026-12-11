# =====================================================
# File: src/run_pipeline.py
# Purpose: Run full local pipeline in correct order
# =====================================================

import load_raw
import build_dimensions
import transform_facts
import quality_checks


def main():
    print("Starting local stock market pipeline.")

    load_raw.main()
    build_dimensions.main()
    transform_facts.main()
    quality_checks.main()

    print("Pipeline completed successfully.")


if __name__ == "__main__":
    main()