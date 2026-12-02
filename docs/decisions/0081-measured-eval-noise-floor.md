# D0081 Measured eval noise floor: a standard set detects only large shifts

- **Status:** Accepted, 2026-12-02. Amends D0008 with a measured floor; D0008's one-run rule stands per card.
- **Decision:**
  - **Pass.** On a standard set (5 cards x 2 runs, 10 replays an arm), a pass gap of 2 or fewer between arms is noise. A gap of 3 or more is a signal to grow the set or bisect, not a verdict. A per-card gap of one run stays noise (D0008).
  - **Cost.** A set-level cost shift within ±13% is noise, and so is a per-card shift within ±15%. A smaller real shift needs pooled sets: successive release sets, or more runs.
  - **Held-out set.** The six `heldout` cards are the overfitting check. Their baseline on `ed4e232` is 5 of 12 pass, median $6.38 a replay. A release that improves the standard set but not the held-out set is read as tuned to the standard cards.
  - **Re-measure.** Run one A/A pair (same `devflow_ref`, two labels) whenever the standard set or the harness changes materially, alongside D0079's smoke A/A for harness changes.
- **Why:**
  - **Identical arms disagree.** With devflow and harness identical, the arms gave the same causes on 1 of 5 cards and passed 4 vs 5 of 10. Resampling each card at its pooled pass rate, identical arms differ by 2 or more passes 31% of the time and by 3 or more 9% of the time (S79).
  - **Cost spread.** Set totals differed by +0.9%, bootstrap 95% interval -9% to +13%; per card ±11-14%; two runs of one card are a median 13% apart (S79).
  - **Earlier verdicts hold.** The green-light A/B (S75: pass 9 of 31 in both arms, cost +6.9%) sits inside this floor, so "no change" was the right reading.
  - **Repeated trials are the only cure.** Agent outcomes vary run to run; reliability needs k trials, and a single comparison at small n cannot separate small effects (S1).
- **Evidence:** S75, S79.
- **Sources:** S1, S4, S75, S79.
- **Reopen when:** pooled release sets give 30 or more replays an arm, which allows a proper test (D0008's reopen condition); or the standard set changes.
