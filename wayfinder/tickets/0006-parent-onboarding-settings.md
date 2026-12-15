---
type: grilling
status: closed
blocked-by:
---

# 0006 — Parent onboarding + gated settings flow

## Question

What exactly happens in the first-run parent onboarding and in settings? Decide: screens and order of onboarding (create per-child profiles: name, age/photo/avatar; pick starting difficulty; confirm the parental gate), the full settings list (adjust age/difficulty per profile, sound on/off, reset progress, delete profile?), and the gate behavior (hold 3s + math question — which numbers, random each time?). Skills: grilling + domain-modeling.

## Resolution

First run: welcome → **parent gate** (press-and-hold 3s ring, then random math a+b with a,b ∈ 2...9, 3 attempts) → create profile (name, age 2–8 stepper, avatar emoji) → profile picker. Later: big profile tiles; "+" tile and the settings gear are both gated. Settings: per-profile age stepper, sound on/off, reset progress, delete profile, add profile. Persistence: one JSON file in Documents (`meester-schrift-state.json`).
