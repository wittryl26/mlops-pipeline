# Data Processing Step
# Replace with logic to clean and preprocess data

def process_data(df):
    print("Processing data: dropping NA and normalizing features...")
    df = df.dropna()
    # Normalize features (min-max)
    for col in df.columns:
        if col != 'target':
            df[col] = (df[col] - df[col].min()) / (df[col].max() - df[col].min())
    return df

if __name__ == "__main__":
    process_data()
