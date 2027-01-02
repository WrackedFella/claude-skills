# D0125 Planning does not order cards that share only wiring files

- **Status:** Accepted, 2027-01-02 (Justin approved the change). Extends D0124.
- **Decision:** the Tech Lead's rules, which `refine` follows, do not count a file on the project's `Shared wiring files` list as shared: no dependency between slices that meet only there, and no promotion failure for it. Cards that change the same function or declaration in a listed file, or where one needs the other's change, are still linked. An unset list changes nothing.
- **Why:** D0124 releases the queue's overlap hold, but a `blocked by` link written at planning holds the same two cards anyway.
- **Evidence:** S117.
- **Sources:** S117; D0054; D0124.
- **Cost:** "same function" is the Tech Lead's judgment from the design and the code, not a checked fact; a miss is a merge conflict and a resolve run (D0031).
- **Not done:** removing links already written on existing cards; ordering between parts inside one card.
- **Reopen when:** conflicts in listed files between unlinked cards recur.
