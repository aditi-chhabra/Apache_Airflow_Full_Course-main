-- ============================================================
-- Claims Member Data - SQL Queries
-- ============================================================

-- Table: members
CREATE TABLE IF NOT EXISTS members (
    member_id       INT PRIMARY KEY,
    first_name      VARCHAR(100),
    last_name       VARCHAR(100),
    date_of_birth   DATE,
    gender          VARCHAR(10),
    plan_id         VARCHAR(50),
    enrollment_date DATE,
    state           VARCHAR(2)
);

-- Table: claims
CREATE TABLE IF NOT EXISTS claims (
    claim_id        INT PRIMARY KEY,
    member_id       INT REFERENCES members(member_id),
    claim_date      DATE,
    service_date    DATE,
    diagnosis_code  VARCHAR(20),
    procedure_code  VARCHAR(20),
    provider_id     INT,
    claim_amount    DECIMAL(10, 2),
    paid_amount     DECIMAL(10, 2),
    claim_status    VARCHAR(20)  -- 'approved', 'denied', 'pending'
);

-- ============================================================
-- 1. All claims with member details
-- ============================================================
SELECT
    c.claim_id,
    m.member_id,
    m.first_name,
    m.last_name,
    m.plan_id,
    c.claim_date,
    c.service_date,
    c.diagnosis_code,
    c.procedure_code,
    c.claim_amount,
    c.paid_amount,
    c.claim_status
FROM claims c
JOIN members m ON c.member_id = m.member_id;

-- ============================================================
-- 2. Total claim amount per member
-- ============================================================
SELECT
    m.member_id,
    m.first_name,
    m.last_name,
    COUNT(c.claim_id)   AS total_claims,
    SUM(c.claim_amount) AS total_claimed,
    SUM(c.paid_amount)  AS total_paid
FROM members m
LEFT JOIN claims c ON m.member_id = c.member_id
GROUP BY m.member_id, m.first_name, m.last_name
ORDER BY total_claimed DESC;

-- ============================================================
-- 3. Claims by status (approved / denied / pending)
-- ============================================================
SELECT
    claim_status,
    COUNT(*)            AS claim_count,
    SUM(claim_amount)   AS total_amount
FROM claims
GROUP BY claim_status;

-- ============================================================
-- 4. Denied claims for a specific member
-- ============================================================
SELECT
    c.claim_id,
    c.claim_date,
    c.diagnosis_code,
    c.claim_amount
FROM claims c
WHERE c.member_id = 1
  AND c.claim_status = 'denied';

-- ============================================================
-- 5. High-cost claims (over $10,000)
-- ============================================================
SELECT
    c.claim_id,
    m.first_name,
    m.last_name,
    c.claim_date,
    c.claim_amount,
    c.claim_status
FROM claims c
JOIN members m ON c.member_id = m.member_id
WHERE c.claim_amount > 10000
ORDER BY c.claim_amount DESC;

-- ============================================================
-- 6. Claims within a date range
-- ============================================================
SELECT
    c.claim_id,
    m.member_id,
    m.first_name,
    c.claim_date,
    c.claim_amount
FROM claims c
JOIN members m ON c.member_id = m.member_id
WHERE c.claim_date BETWEEN '2024-01-01' AND '2024-12-31'
ORDER BY c.claim_date;

-- ============================================================
-- 7. Members with no claims (never filed)
-- ============================================================
SELECT
    m.member_id,
    m.first_name,
    m.last_name,
    m.enrollment_date
FROM members m
LEFT JOIN claims c ON m.member_id = c.member_id
WHERE c.claim_id IS NULL;

-- ============================================================
-- 8. Monthly claim summary
-- ============================================================
SELECT
    DATE_TRUNC('month', claim_date) AS claim_month,
    COUNT(*)                         AS total_claims,
    SUM(claim_amount)                AS total_claimed,
    SUM(paid_amount)                 AS total_paid
FROM claims
GROUP BY claim_month
ORDER BY claim_month;
