# ML Pipeline Repo: Architecture, Data Flow, and Deployment Guide

## Overview
This repository is designed for a modern, cloud-native ML pipeline that integrates with a web app and backend, using GKE, Vertex AI, Cloud SQL, and Cloud Storage. It supports secure data handling, continuous training, and blue/green deployments. This README provides all the context and decisions from previous planning and chat history.

---

## 1. Repo Structure

```
ml-pipeline-repo/
  /components/
    data_extraction.py
    data_processing.py
    train.py
    evaluate.py
    validate.py
    serve.py  # FastAPI app for model serving (optional, for real-time)
  pipeline.py  # Orchestrates the steps above (can be a script or Vertex AI pipeline)
  Dockerfile
  requirements.txt or pyproject.toml
  terraform/
    main.tf
    variables.tf
  README.md
```

---

## 2. Data Flow

- **Raw Data**: Uploaded to Cloud Storage (GCS) bucket by the backend after user upload.
- **Processed Data**: Also stored in GCS (separate folder/prefix).
- **Continuous Training**: ML pipeline watches for new data in GCS and retrains as needed (triggered by schedule, Pub/Sub, or manually).
- **Manual Deployments**: You control when a new model is deployed to Vertex AI for serving.
- **Model Serving**: Vertex AI endpoint (recommended), or FastAPI in a container if you want to manage serving yourself.
- **Web App/Backend**: User uploads file via web app → backend processes and stores data in GCS → ML pipeline trains on new data → model serves predictions for future users.

---

## 3. Security: Cloud SQL Proxy Sidecars

- Use Cloud SQL Proxy as a sidecar container in each deployment (web app, backend, ML model) that needs DB access.
- Store DB credentials and proxy service account keys securely as Kubernetes secrets.
- App connects to DB at `localhost:5432` (or another port if you prefer).
- Example Kubernetes manifest snippet:

```yaml
containers:
  - name: app
    image: ...
    env:
      - name: DB_HOST
        value: 127.0.0.1
      - name: DB_PORT
        value: "5432"
  - name: cloud-sql-proxy
    image: gcr.io/cloudsql-docker/gce-proxy:1.36.2
    command:
      - "/cloud_sql_proxy"
      - "-instances=YOUR_PROJECT:YOUR_REGION:YOUR_INSTANCE=tcp:5432"
      - "-credential_file=/secrets/cloudsql/credentials.json"
    volumeMounts:
      - name: cloudsql-instance-credentials
        mountPath: /secrets/cloudsql
        readOnly: true
volumes:
  - name: cloudsql-instance-credentials
    secret:
      secretName: cloudsql-instance-credentials
```

---

## 4. Blue/Green Deployments

- Use Kubernetes (GKE) with two deployments (blue and green).
- Route 80% of traffic to blue, 20% to green using Istio or GKE Gateway API for advanced routing.
- When deploying a new version, shift traffic gradually from blue to green, then swap.

---

## 5. Terraform

- Use Terraform to provision:
  - GCS buckets for raw and processed data
  - Vertex AI resources (training, endpoints)
  - Cloud SQL instance and IAM/service accounts
  - Kubernetes secrets for Cloud SQL Proxy
- Use separate workspaces or directories for dev, test, prod.

---

## 6. ML Pipeline Steps (Best Practice)

1. Data Extraction (from GCS)
2. Exploratory Data Analysis (EDA)
3. Data Preparation
4. Data Split (Train/Val/Test)
5. Model Training (TensorFlow)
6. Trained Model Artifact (SavedModel)
7. Model Evaluation (metrics)
8. Model Validation (manual/auto approval)
9. Model Serving (Vertex AI or FastAPI)
10. Model Monitoring (optional, can be added later)

---

## 7. Model Serving Example (FastAPI)

```python
from fastapi import FastAPI, Request
import tensorflow as tf
import numpy as np

app = FastAPI()
model = tf.keras.models.load_model("path/to/saved_model")

@app.post("/predict")
async def predict(request: Request):
    data = await request.json()
    input_data = np.array(data["inputs"])
    prediction = model.predict(input_data)
    return {"prediction": prediction.tolist()}
```

---

## 8. Recommendations

- **Keep repos separate**: web app, backend, and ML pipeline should be in their own repos for modularity and security.
- **Use GCS for data exchange**: backend writes to GCS, ML pipeline reads from GCS.
- **Use Cloud SQL Proxy sidecars**: for secure DB access from containers.
- **Use Terraform for all infra**: including GKE, Cloud SQL, Vertex AI, and secrets.
- **Manual model deployment**: for now, trigger model deployment only after manual approval.
- **Blue/green deployments**: for safe rollouts and quick rollback.

---

## 9. Getting Help

- If you need to scaffold code, Dockerfiles, Terraform, or FastAPI templates, ask Copilot Chat for the specific part you want to start with.
- You can always copy this README into a new chat to restore full context.

---

## 10. References
- [Vertex AI Documentation](https://cloud.google.com/vertex-ai/docs)
- [Cloud SQL Proxy Docs](https://cloud.google.com/sql/docs/mysql/connect-kubernetes-engine)
- [Terraform GCP Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [FastAPI Docs](https://fastapi.tiangolo.com/)

---

**This README contains all architectural, security, and workflow decisions from previous planning. Use it as the single source of truth for new chats or contributors.**
