# Load model parameters from GCS as JSON (for backend use)
import json
from google.cloud import storage

def load_params_from_gcs(bucket_name: str, blob_name: str):
    client = storage.Client()
    bucket = client.bucket(bucket_name)
    blob = bucket.blob(blob_name)
    params_json = blob.download_as_text()
    params = json.loads(params_json)
    print(f"Loaded params from gs://{bucket_name}/{blob_name}: {params}")
    return params

# Example usage in backend:
# params = load_params_from_gcs("your-bucket", "optimized_params.json")
