# AFTERIMAGE: instrument design

> An instrument that progressively misremembers what you play.

Status: proposed design, 2026-12-20. The concept is agreed; implementation details below are initial hypotheses to validate by listening. First target: M-VAVE FM-1; independent of Audiofactory.

## Musical premise

A note is both sound and an event that changes the future instrument. A recurring phrase develops a recognizable but evolving timbre. Released notes leave interacting resonances. Past musical gestures can recur imperfectly; a state is the history of an instrument, not only a preset.

The goal is playable emergence, not a conventional FM synth with menus or arbitrary random modulation. A player must still be able to articulate an intention, stop recurrence and recover a usable state. Two sessions from the same initial state should diverge when played differently.

## First prototype

- A limited polyphonic voice bank (start with four voices, measure before increasing), initially using a sine carrier plus phase modulation and a smoothed envelope. This is a proposed DSP seed, not a commitment to recreating DX7.
- A bounded 12-pitch-class trace bank. Each entry has a strength and a timbral displacement. Note-on reads the current trace, then updates it; note duration/velocity optionally influence subsequent updates. Notes played near one another affect a shared context as well. Decay moves traces toward neutral on a time basis, not a number-of-notes basis.
- History alters audible modulation depth, tuning ratio, release, and eventually resonance; keep pitch tracking and gain bounded. Smooth updates to voices to prevent clicks. Repeated input must not merely saturate to the same harsh timbre.
- Later: recognize short interval/rhythm sequences (transposition-relative where practical), using a bounded phrase dictionary with decay and eviction. Recalling a motif must be distinguishable from a random note generator.
- Later: damped resonator bank excited by played/released notes; cross-coupling bounded for stability. Then an optional mutating sequencer and imperfect phrase recurrence. Recurrence output cannot recursively reinforce the memory indefinitely; tag events with their origin and explicitly control the feedback.
- Save and restore versioned memory state (parameters, traces, phrase dictionary, PRNG state as appropriate); do not depend on serializing active audio buffers. User-triggered saves first, not flash writes per note.

## Controls

Four performance encoders, always available on the main screen. Parameters use a normalized range internally; exact mappings and perceptual curves are to be auditioned.

| Control | Intended behavior |
|---|---|
| MEMORY | Strength of historical influence; at zero, new notes sound like the baseline instrument |
| INSTABILITY | Degree of bounded corruption of remembered material, rather than unrelated noise |
| RECURRENCE | Likelihood/prominence of remembered phrases returning; zero means no autonomous note recurrence |
| DECAY | Time for remembered influence and residual resonances to fade |

Provide a dedicated freeze/unfreeze memory action (playing still works), deliberate clear/reset with confirmation, explicit save/load, and a panic/stop action. Avoid deep menu pages and surprises on power-up; startup loads a neutral state unless explicitly configured otherwise. Keep physical MASTER as volume rather than repurposing it. During early versions, distinguish unavailable features on display instead of showing nonfunctional controls.

The home display should show the four values, activity/history intensity, and freeze or recurrence status. No full-screen patch editor required to play.

## Architecture

Keep the original instrument logic platform-independent. Proposed directories (not created yet):

- `src/core/`: note events, time, history, PRNG, voice allocation, synthesis and state serialization.
- `src/platform/fm1/`: FM1 platform adapter only.
- `src/platform/host/`: host rendering and test harness.
- `tests/`: deterministic event fixtures, memory invariants, audio render checks.
- `docs/`: design decisions, tested hardware/build notes, current handoff.

The platform supplies timestamped note/encoder events and an audio buffer callback. The core receives a sample rate and frame count at initialization/render, not device globals. No allocation, filesystem I/O, logging, or blocking synchronization in the sample callback. Start with fixed-size arrays, explicit saturation and deterministic seeded randomness. Choose C/C++ and fixed-point strategy after confirming target compiler details; prefer portable C for the initial proof. Use a host baseline for audible comparisons, while profiling the actual target before claiming voice counts or performance.

## Verification and listening

- A fixed seed and identical timestamped inputs produce repeatable state/output on a given build.
- With MEMORY at zero, previous playing does not affect subsequent sound; with it above zero, a phrase replayed after different input histories audibly differs.
- A note-off always releases the correct voice; voice stealing and panic never leave stuck notes.
- Freeze stops memory writes and decay without stopping sound; reset restores a defined neutral memory state.
- At stable settings and repeated note events, DSP stays finite and bounded. No clipping at nominal gain, no clicks due to parameter jumps, no overruns on hardware during a sustained test.
- RECURRENCE at zero prevents generated notes; test the origin filter when enabled.
- Time-based decay behaves consistently across event rates. Save/load reproduces the persistent state; corrupt or unsupported versions fail gracefully.
- Render a baseline and two different performance histories followed by identical probe phrases to WAV; listen and compare before tuning the model. A successful numeric test is not proof of musical usefulness.

## Non-goals for first playable version

DX7 patch compatibility, full sequencer, wireless connectivity, external editor, general synth architecture, ML inference, new bootloader, and external orchestration. The core idea should stand on its own with notes and knobs.
