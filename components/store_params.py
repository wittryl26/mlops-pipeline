# Store model parameters to GCS as JSON
import json
from google.cloud import storage

def save_params_to_gcs(params: dict, bucket_name: str, blob_name: str):
    client = storage.Client()
    bucket = client.bucket(bucket_name)
    blob = bucket.blob(blob_name)
    blob.upload_from_string(json.dumps(params), content_type='application/json')
    print(f"Saved params to gs://{bucket_name}/{blob_name}")

# Example usage after training:
# params = {"coefficient1": 0.87, "coefficient2": 1.23}
# save_params_to_gcs(params, "your-bucket", "optimized_params.json")
