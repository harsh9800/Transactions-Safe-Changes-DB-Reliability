1. Delete duplicate attendance record from staging table

Assume audit found duplicate attendance for same student + same session.

Example:
A0145 and A0320

Both belong to student S0148 for session SE005.

SELECT query to identify rows
SELECT *
FROM attendance_staging
WHERE student_id = 'S0148'
  AND session_id = 'SE005';

Result:

attendance_id	student_id	session_id	status
A0145	S0148	SE005	Present
A0320	S0148	SE005	Present
DELETE query

Delete duplicate record with known ID.

DELETE FROM attendance_staging
WHERE attendance_id = 'A0320';
Verify after delete
SELECT *
FROM attendance_staging
WHERE student_id = 'S0148'
  AND session_id = 'SE005';

Result:

attendance_id	student_id	session_id
A0145	S0148	SE005
Why DELETE is safe
duplicate confirmed first
attendance_id uniquely identifies row
only extra copy removed
original attendance preserved
2. Delete orphan plagiarism flag

Suppose audit found plagiarism record linked to missing submission.

Example:

flag_id = PF008

linked to deleted submission SUB999999

SELECT query to identify row
SELECT *
FROM plagiarism_flags
WHERE submission_id = 'SUB999999';

Result:

flag_id	submission_id
PF008	SUB999999

Verify missing submission:

SELECT *
FROM submissions
WHERE submission_id = 'SUB999999';

Result: no rows

DELETE query
DELETE FROM plagiarism_flags
WHERE flag_id = 'PF008'
  AND submission_id = 'SUB999999';
Verify after delete
SELECT *
FROM plagiarism_flags
WHERE flag_id = 'PF008';

Result: no rows

Why DELETE is safe
verified parent submission does not exist
orphan record cannot be used
flag_id targets exactly one row
no valid plagiarism records removed
Example of “do not delete, correct instead”

For your report you can add:

Invalid score in submission SUB000056

Not deleted.

Reason:

submission belongs to real student/problem
only score is incorrect
better to UPDATE score = 0

Example note:

Submission SUB000056 was not deleted because the record is otherwise valid. Only the score value was incorrect, so correction is safer than deletion.

Summary
Operation	Record	Action
Duplicate attendance	A0320	Deleted
Orphan plagiarism flag	PF008	Deleted
Invalid score	SUB000056	Corrected instead