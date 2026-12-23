# 21 - Sign up for tide alerts

Status: In progress
Milestone: MVP

## Story
As a visitor, I want to leave my e-mail address on the page, so that Tiny Tide tells me when the next spring tide comes.

## Acceptance criterion
A visitor enters an address in the sign-up form on the page and sees a thank-you line; the address arrives in the team's Formgull list "Tide alerts".

## Notes
- The form goes through Formgull (decided in the refinement). How its keys work: formgull-notes.md.
- The Pages workflow gets a step that runs `formgull sync` before it publishes, so the list only takes sign-ups from the live address.

## Thread
- [Claude via Mia Lund] *Spec approved* - 21 (sign up for tide alerts): Mia approved the acceptance test; the build starts.
