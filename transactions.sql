Student submits a solution + test results inserted (COMMIT)
Scenario

Student S0148 submits solution for P0056 in contest CT012.
Submission and related test results should both be inserted together.

START TRANSACTION;

INSERT INTO submissions (
    submission_id,
    student_id,
    problem_id,
    contest_id,
    language,
    submitted_at,
    status,
    score,
    execution_time
)
VALUES (
    'SUB000201',
    'S0148',
    'P0056',
    'CT012',
    'Java',
    NOW(),
    'Running',
    0,
    0
);

INSERT INTO test_results (
    result_id,
    submission_id,
    test_case_id,
    status
)
VALUES
('TR0901','SUB000201','TC1001','Passed'),

('TR0902','SUB000201','TC1002','Failed');

COMMIT;
Expected final state
new submission stored
related test results stored
database remains consistent
all rows saved together
2. Course enrollment created then rolled back (ROLLBACK)
Scenario

Student S0148 tries to enroll in course C999.

Course validation fails because course does not exist.

START TRANSACTION;

INSERT INTO enrollments (
    enrollment_id,
    student_id,
    course_id,
    enrolled_on
)
VALUES (
    'EN0901',
    'S0148',
    'C999',
    CURRENT_DATE
);

ROLLBACK;
Expected final state
enrollment is NOT saved
table remains unchanged
invalid course reference prevented
Why rollback used

Foreign key/business rule failed.

3. Score correction with SAVEPOINT + partial rollback
Scenario

Correct score for SUB000056.

Also attempted status update.

Score is valid but status update was wrong, so partially rollback.

START TRANSACTION;

UPDATE submissions
SET score = 0
WHERE submission_id = 'SUB000056'
  AND score < 0;

SAVEPOINT score_fixed;

UPDATE submissions
SET status = 'Completed'
WHERE submission_id = 'SUB000056';

ROLLBACK TO score_fixed;

UPDATE submissions
SET status = 'Wrong Answer'
WHERE submission_id = 'SUB000056';

COMMIT;
Expected final state

Final row:

submission_id	score	status
SUB000056	0	Wrong Answer
Explanation
score correction kept
incorrect status change undone
valid status applied
transaction committed safely