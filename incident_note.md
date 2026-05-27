Incident: UPDATE without WHERE clause on submissions table
What went wrong

A developer attempted to fix the invalid negative score for submission SUB000056 and accidentally ran:

UPDATE submissions
SET score = 0;

The query was executed without a WHERE clause.

What data could be affected

This would update every row in the submissions table.

Possible impact:

all student scores become 0
contest rankings become incorrect
performance reports become invalid
grading history is lost
regrade decisions become unreliable

Example:

Valid scores like:

SUB000010 = 95
SUB000025 = 72
SUB000056 = -10

would all become:

0
How the issue could be detected

The issue can be detected by:

Checking unexpected values:

SELECT submission_id, score
FROM submissions
WHERE score = 0;

Comparing with backup or staging table:

SELECT s.submission_id,
       s.score,
       ss.score
FROM submissions s
JOIN submissions_staging ss
ON s.submission_id = ss.submission_id
WHERE s.score <> ss.score;

Large number of changed rows would indicate accidental update.

How rollback, backups, or transactions could help

If query was inside a transaction:

START TRANSACTION;

UPDATE submissions
SET score = 0;

ROLLBACK;

all accidental changes are reversed.

If already committed:

restore scores from submissions_staging
or recover from database backup

Example:

UPDATE submissions s
SET score = ss.score
FROM submissions_staging ss
WHERE s.submission_id = ss.submission_id;
Preventive measures for future

To avoid this:

always run SELECT first
always use specific WHERE
test updates on staging table first
wrap risky queries inside transactions
verify affected row count before commit
keep backup copies before data repair

Example safe query:

UPDATE submissions
SET score = 0
WHERE submission_id = 'SUB000056'
  AND score < 0;