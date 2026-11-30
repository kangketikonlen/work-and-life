# All 12 Endings & Game Overs

Every ending and game over transitions into its own dedicated illustrated scene in `scenes/endings/` with a multi-character VN dialogue sequence before revealing the final epilogue card.

## Week-Complete Endings (Day 7 Midnight)
Evaluated in priority order inside `GameState._evaluate_ending()` using `effective_rent = $800` (or `$600` if Ibu Kos's Day 6 deal was completed):

1. **`ENDING_CYBER_OUTLAW`** *(Secret Ending)*
   - **Condition:** Rent paid **AND** max bonding with NekoPhantom / Cybercat (`Rank 5 MAX` & `100 Bond`) **AND** `dark_gigs_completed >= 2`.
   - **Outcome:** Crypto wallet overflows, rent is paid three times over, and MC slips deeper into the underground ShadowBoard network.
2. **`ENDING_BALANCED_PRO`** *(True Ending)*
   - **Condition:** Rent paid **AND** `client_trust >= 70` **AND** `partner_bond >= 70` **AND** `sanity >= 50`.
   - **Outcome:** Cleanest possible freelance week—monthly retainer offer secured, love and health intact.
3. **`ENDING_BURNOUT_HUSTLER`**
   - **Condition:** Rent paid **AND** `sanity < 20`.
   - **Outcome:** Rent is covered with cash to spare, but MC collapses asleep on the keyboard in total exhaustion.
4. **`ENDING_BROKE_ROMANTIC`**
   - **Condition:** Rent **not** paid **AND** `partner_bond >= 80`.
   - **Outcome:** Short on rent, but MC's partner stands by him over late-night ramen in the rain.
5. **`ENDING_CHAOTIC_SURVIVOR`**
   - **Condition:** Rent paid (any other stats).
   - **Outcome:** Barely made it with a messy room and stamped rent receipt—chaotic victory!
6. **`ENDING_EVICTED`**
   - **Condition:** Rent **not** paid and `partner_bond < 80`.
   - **Outcome:** Locked out on the sidewalk at twilight with a cardboard box and an eviction notice.

---

## Game Overs (Triggered Immediately When a Meter Hits `0`)
Physical/mental collapses (`HUNGER`, `ENERGY`, `SANITY`) play a **CRT glitch & monitor shutdown animation** before transitioning.

1. **`GAMEOVER_HUNGER`** (`hunger <= 0`) — MC collapses and is rushed to the ER; Mom and the Doctor step in, and Mom takes over MC's life, ending his freelance dream.
2. **`GAMEOVER_ENERGY`** (`energy <= 0`) — MC suffers a fatal heart attack from overwork in the ER.
3. **`GAMEOVER_SANITY`** (`sanity <= 0`) — MC gives up on city life and boards the train back to his hometown for good.
4. **`GAMEOVER_PARTNER`** (`partner_bond <= 0`) — MC's girlfriend breaks up with him; he goes on to become wealthy and successful, yet forever alone.
5. **`GAMEOVER_CLIENT`** (`client_trust <= 0`) — Blacklisted from GigFlow with no income, no rent, and forced to abandon his dream.
6. **`GAMEOVER_MOM`** (`mom_bond <= 0`) — MC eventually becomes successful and builds a family, yet carries permanent estrangement and quiet regret.
