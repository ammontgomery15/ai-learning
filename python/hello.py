import pandas as pd

# Small made-up dataset
data = {
    "claim_id": [101, 102, 103, 104],
    "claim_type": ["auto", "property", "auto", "liability"],
    "amount": [2500, 18000, 900, 7200],
}

df = pd.DataFrame(data)

print(df.head())
print("Average claim amount:", df["amount"].mean())
print(df.groupby("claim_type")["amount"].sum())
