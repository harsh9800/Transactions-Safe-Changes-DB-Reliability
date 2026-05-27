1. Fix negative score value
Before update
SELECT submission_id,
       student_id,
       score
FROM submissions
WHERE submission_id = 'SUB000056';

Result:

submission_id	student_id	score
SUB000056	S0148	-10
UPDATE query
UPDATE submissions
SET score = 0
WHERE submission_id = 'SUB000056'
  AND score < 0;
After update
SELECT submission_id,
       student_id,
       score
FROM submissions
WHERE submission_id = 'SUB000056';

Result:

submission_id	score
SUB000056	0
Why WHERE clause is safe
submission_id is unique.
score < 0 prevents updating valid rows.
only one known invalid record is changed.

2. Correct missing batch value

Student S0148 had invalid batch B999.

Before update
SELECT student_id,
       full_name,
       batch_id
FROM students
WHERE student_id = 'S0148';
UPDATE query
UPDATE students
SET batch_id = 'B001'
WHERE student_id = 'S0148'
  AND batch_id = 'B999';
After update
SELECT student_id,
       full_name,
       batch_id
FROM students
WHERE student_id = 'S0148';
Why WHERE clause is safe
student_id targets one row.
second condition ensures only invalid batch is replaced.
prevents accidental overwrite if already corrected.

3. Fix contest timing

Contest CT005

Before update
SELECT contest_id,
       start_time,
       end_time
FROM contests
WHERE contest_id = 'CT005';

Result:

contest_id	start_time	end_time
CT005	12:00	11:00
UPDATE query
UPDATE contests
SET end_time = '2025-04-05 13:00:00'
WHERE contest_id = 'CT005'
  AND end_time < start_time;
After update
SELECT contest_id,
       start_time,
       end_time
FROM contests
WHERE contest_id = 'CT005';
Why WHERE clause is safe
updates only contest CT005
runs only if invalid timing exists
valid contests unaffected

4. Fix invalid attendance status

Example invalid value PRESENTT

Before update
SELECT attendance_id,
       student_id,
       status
FROM attendance
WHERE attendance_id = 'A0012';

Result:

attendance_id	student_id	status
A0012	S0148	PRESENTT
UPDATE query
UPDATE attendance
SET status = 'Present'
WHERE attendance_id = 'A0012'
  AND status = 'PRESENTT';
After update
SELECT attendance_id,
       student_id,
       status
FROM attendance
WHERE attendance_id = 'A0012';
Why WHERE clause is safe
attendance_id uniquely identifies row
invalid status checked exactly
valid attendance records remain unchanged