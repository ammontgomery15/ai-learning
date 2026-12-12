import pandas as pd

claims = pd.DataFrame({
    "claim_id": range(1, 9),
    "policy_id": [1, 1, 2, 3, 3, 4, 5, 2],
    "claim_type": ["auto", "property", "auto", "liability", "auto", "property", "liability", "auto"],
    "amount": [2500, 18000, 900, 7200, 3100, 12500, 4800, 1500],
    "status": ["closed", "open", "closed", "open", "closed", "closed", "open", "closed"],
    "filed_date": pd.to_datetime(["2026-01-05", "2026-01-20", "2026-02-03", "2026-02-14",
                                  "2026-03-01", "2026-03-12", "2026-03-25", "2026-04-02"]),
})

policies = pd.DataFrame({
    "policy_id": [1, 2, 3, 4, 5, 6],
    "state": ["NC", "SC", "NC", "OH", "SC", "OH"],
    "premium": [1200, 950, 1800, 2200, 1600, 700],
})


# Pandas problems

# 1. Show only open claims over $5,000.
open_large = claims[(claims["status"] == "open") & (claims["amount"] > 5000)]
print(open_large)

# 2. Find the average claim amount by claim_type.
# avg_claim_amount = claims.groupby("claim_type")["amount"].mean() -- better option below
avg_claim_amount = (
    claims.groupby("claim_type")
    .agg(avg_amount=("amount", "mean"))
    .reset_index()
)
print(avg_claim_amount)

# 3. Merge claims with policies and calculate total claim amount by state.
merged = pd.merge(claims, policies, on="policy_id", how="left")
total_claims_by_state = (
    merged.groupby("state")
    .agg(total_amount=("amount", "sum"))
    .reset_index()
)
print(total_claims_by_state)

# 4. Add a column size that labels each claim "large" if amount ≥ 5000, otherwise "small".
# claims["size"] = claims["amount"].apply(lambda x: "large" if x >= 5000 else "small") -- faster below
import numpy as np
claims["size"] = np.where(claims["amount"] >= 5000, "large", "small")
print(claims)

# 5. Show the top 3 claims by amount, with their state.
top_claims = (
    merged.nlargest(3, "amount")
    [["claim_id", "amount", "state"]]
)
print(top_claims)

# Stretch: find policies with no claims. (Hint: a left merge, then look for NaN.)

# no_claims = pd.merge(policies, claims, on="policy_id", how="left", indicator=True)
# no_claims = no_claims[no_claims["claim_id"].isna()][["policy_id", "state", "premium"]]

# This way is shorter all together
no_claims = policies[~policies["policy_id"].isin(claims["policy_id"])]
print(no_claims)
