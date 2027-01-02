# D0124 Shared wiring files do not hold a queued card

- **Status:** Accepted, 2027-01-02 (Justin approved the change; moho #1980). Amends D0054.
- **Decision:** a project may list `Shared wiring files` in `CLAUDE.md`: exact file paths that many cards edit in separate places. Its queue script does not count a listed file as an overlap against open PRs, running items or items started in the same pass. An entry that is not an existing file is ignored, so it still holds. Cards that change the same function in a listed file need a `blocked by` link. With no entry every overlap holds.
- **Why:** one wiring file serialises cards that would merge cleanly.
- **Evidence:** S117.
- **Sources:** S117; D0054; D0055.
- **Cost:** more merge conflicts in listed files, each a resolve run, a CI run and a review (D0031).
- **Not done:** globs or directories as entries, which could release more than intended; matching by function, which the Footprint does not carry; the Tech Lead's and `refine`'s rule that cards sharing a file are ordered by dependency, which is unchanged.
- **Reopen when:** conflicts in a listed file cost more runs than the holds they avoid.
