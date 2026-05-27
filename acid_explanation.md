Score correction for submission SUB000056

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
1. Atomicity

Atomicity means a transaction is treated as one complete unit.

In this transaction:

score was updated from -10 to 0
status was mistakenly changed to Completed
rollback returned to savepoint
correct status Wrong Answer was updated
finally transaction committed

If the transaction failed before COMMIT, all changes would be undone.

This ensures partial incorrect changes are not permanently stored.

2. Consistency

Consistency means the database remains valid before and after transaction.

Before transaction:

score = -10 → invalid

After transaction:

score = 0
valid status = Wrong Answer

Database rules remain correct:

no negative score
submission status valid
record still linked to same student/problem

So transaction preserves database consistency.

3. Isolation

Isolation means one transaction should not interfere with another.

While this score correction is running:

other users should not see unfinished changes
another update cannot read temporary invalid state

Example:

Before commit another query should not see:

score = 0
status = Completed

because rollback may still happen.

After commit only final correct values become visible.

This prevents conflicts between simultaneous operations.

4. Durability

Durability means once committed, changes are permanently saved.

After:

COMMIT;

final values are stored.

Even if database/server crashes later:

score = 0
status = Wrong Answer

remain saved.

Committed data is durable and recoverable.