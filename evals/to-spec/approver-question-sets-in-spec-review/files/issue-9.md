# 9 - Nightly database backup

Status: Ready for Spec Review
Milestone: MVP
Card on the map: Foundations column, MVP band.

## Story
As the product owner, I want a nightly backup of the database, so that we lose at most one day of plans if the database fails.

## Acceptance criterion
- A backup of the database is made every night at 3 am and kept for 14 days.
- Users see no change.

## Thread
- [Claude via Anna Berg] *Spec for approval* - 9 (nightly database backup): the spec checks that the backup job is scheduled at 3 am and that backups older than 14 days are removed. Red output attached. Do you approve this spec?
