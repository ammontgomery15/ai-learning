-- SAMPLE QUERY FOR python/hello.py

-- Setup: synthetic data
CREATE TABLE Claims (
    Claim_ID INT,
    Claim_Type VARCHAR(20),
    Amount DECIMAL(10, 2)
);

INSERT INTO Claims (Claim_ID, Claim_Type, Amount) VALUES
    (101, 'auto', 2500),
    (102, 'property', 18000),
    (103, 'auto', 900),
    (104, 'liability', 7200);

-- Total claim amount by type
WITH filtered_claims AS (
    SELECT Claim_Type, Amount
    FROM Claims
    WHERE Claim_Type IN ('auto', 'property', 'liability')
)
SELECT
    Claim_Type,
    SUM(Amount) AS total_amount
FROM filtered_claims
GROUP BY Claim_Type
ORDER BY total_amount DESC;
