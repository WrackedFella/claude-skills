## Issue
Closes #

## Summary
**Before:** <!-- the behavior or gap a reader would have seen -->

**After:** <!-- what a reader sees now, in observable terms -->

**How:** <!-- the mechanism and non-obvious choices; spec deviations as a closing paragraph -->

## Test evidence
- [ ] The gate passes: `{{gate_command}}`
- [ ] New or changed tests fail without the change
- [ ] Domain-logic changes: the failing tests were reviewed before implementation (findings below), or this is glue

## Mutation testing
<!-- `{{mutation_command}}` on the changed domain-logic code: caught / missed / unviable.
     Justify any survivor judged equivalent. Write "glue only" when nothing changed in scope. -->

## Quality passes
- [ ] `/devflow:comment-audit` run on the diff
- [ ] `/devflow:wiki` run on the diff: pages updated, or none needed

## Risk and manual verification
<!-- Blast radius, what a person must check by hand, anything unresolved. -->
