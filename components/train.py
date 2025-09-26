# Model Training Step
# Replace with logic to train your ML model (e.g., TensorFlow, scikit-learn)

from sklearn.linear_model import LinearRegression
import joblib

def train_model(df):
    print("Training linear regression model...")
    X = df.drop('target', axis=1)
    y = df['target']
    model = LinearRegression()
    model.fit(X, y)
    print(f"Coefficients: {model.coef_}")
    # Save model for serving
    joblib.dump(model, "model.joblib")
    return model

if __name__ == "__main__":
    train_model()
