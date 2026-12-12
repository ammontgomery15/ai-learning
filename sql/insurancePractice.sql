CREATE TABLE Policies (Policy_ID INT, State VARCHAR(2), Premium INT);
CREATE TABLE Claims (Claim_ID INT, Policy_ID INT, Claim_Type VARCHAR(20),
                     Amount INT, Status VARCHAR(10), Filed_Date DATE);

INSERT INTO Policies VALUES (1,'NC',1200),(2,'SC',950),(3,'NC',1800),
                            (4,'OH',2200),(5,'SC',1600),(6,'OH',700);
INSERT INTO Claims VALUES
 (1,1,'auto',2500,'closed','2026-01-05'), (2,1,'property',18000,'open','2026-01-20'),
 (3,2,'auto',900,'closed','2026-02-03'),  (4,3,'liability',7200,'open','2026-02-14'),
 (5,3,'auto',3100,'closed','2026-03-01'), (6,4,'property',12500,'closed','2026-03-12'),
 (7,5,'liability',4800,'open','2026-03-25'), (8,2,'auto',1500,'closed','2026-04-02');

 /* SQL problems */

-- 1. Join the tables and show total claim amount by state.
SELECT Policies.State, SUM(Claims.Amount) as total_claim_amount

FROM Policies
JOIN Claims
ON Policies.Policy_ID = Claims.Policy_ID

GROUP BY Policies.State

-- 2. Use HAVING to show only claim types with total amount above $10,000.
SELECT Claim_Type, SUM(Amount) as total_claim_amount
FROM Claims
GROUP BY Claim_Type
HAVING SUM(Amount) > 10000

-- 3. Use two CTEs: one for total per claim type, one for average per claim type, then join them.
WITH totalPerClaim AS (
    SELECT Claim_Type, SUM(Amount) as total_amount
    FROM Claims c
    GROUP BY Claim_Type
),
averagePerClaim AS (
    SELECT Claim_Type, AVG(Amount) as average_amount
    FROM Claims c
    GROUP BY Claim_type
)
SELECT t.Claim_Type, t.total_amount, a.average_amount
FROM totalPerClaim t
JOIN averagePerClaim a
ON t.Claim_Type = a.Claim_Type

-- 4. Use ROW_NUMBER() or RANK() to rank claims by amount within each state.
SELECT c.Claim_ID, c.Claim_Type, c.Amount, p.State,
         RANK() OVER (PARTITION BY p.State ORDER BY c.Amount DESC) as claim_rank
FROM Claims c
JOIN Policies p
ON c.Policy_ID = p.Policy_ID
ORDER BY p.State, claim_rank

-- 5. Use LEFT JOIN to list policies with no claims.
SELECT p.Policy_ID, p.State, p.Premium
FROM Policies p
LEFT JOIN Claims c
ON p.Policy_ID = c.Policy_ID
WHERE c.Claim_ID IS NULL
ORDER BY p.Policy_ID

-- Stretch: calculate a running total of claim amount ordered by filed_date, using SUM() OVER (ORDER BY ...).
SELECT c.Claim_ID, c.Claim_Type, c.Amount, c.Filed_Date,
         SUM(c.Amount) OVER (ORDER BY c.Filed_Date) as running_total
FROM Claims c
ORDER BY c.Filed_Date

SELECT c.Claim_ID, c.Claim_Type, c.Amount, c.Filed_Date,
         SUM(c.Amount) OVER (PARTITION BY p.State ORDER BY c.Filed_Date) as running_total
FROM Claims c
JOIN Policies p
ON c.Policy_ID = p.Policy_ID
ORDER BY p.State, c.Filed_Date
