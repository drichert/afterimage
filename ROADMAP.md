# Roadmap

Milestones are gates, not estimates.

| Milestone | Deliverable | Exit condition |
| --- | --- | --- |
| 0A | Local inventory and platform selection | Document actual USB interfaces, upstream revision, toolchain build and backup/recovery readiness |
| 0B | Known-good template | After approval, standard application update and physical I/O smoke test succeed |
| 1 | Host playable DSP | Offline renderer and interactive host test; notes release cleanly, bounded output and deterministic fixtures |
| 2 | Memory prototype | Different histories give audibly different probe phrases; zero-memory control, decay, freeze and clear behave predictably |
| 3 | FM1 playable prototype | Same core on hardware; four primary controls as applicable, measurable CPU headroom and sustained audio stability |
| 4 | Emergent recall | Phrase recognition, bounded recurrence, interacting resonances; no runaway generated-note loops |
| 5 | Mutating sequence and persistence | Optional sequence mutation; versioned state restore, safe save and clear; listening sessions guide tuning |

Milestones 0A and 1 can proceed in parallel locally. Physical firmware experiments remain behind the recovery and approval gates in docs/FM1.md. No expansion to ESP32 or Audiofactory integration until the FM1 prototype establishes the core instrument idea.
