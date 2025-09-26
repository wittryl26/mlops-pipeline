# Pipeline Orchestration Script
# This script can be run directly or adapted for Vertex AI Pipelines

from components.data_extraction import extract_data
from components.data_processing import process_data
from components.train import train_model
from components.evaluate import evaluate_model
from components.validate import validate_model

def run_pipeline():
    print("Starting ML pipeline...")
    extract_data()
    process_data()
    train_model()
    evaluate_model()
    validate_model()
    print("Pipeline complete.")

if __name__ == "__main__":
    run_pipeline()
