# Changelog

## 0.3.1 — 2026-12-18

- Add `mri/reference/` with the original 37-page MRI experiment guide PDF and its page-marked plain-text extraction.
- Add `qlab/reference/` with the original 22-page QLab experiment guide PDF and its plain-text extraction.
- Link both guides from their experiment READMEs/docs and update `NOTICE.md`, copyright-scope notes and publishing checklist accordingly; the guides remain third-party material outside the MIT license.

## 0.3.0 — 2026-12-18

- Add standalone `qlab/` experiment package for 「量子光学3D虚拟仿真 QLab（3学时）」, kept separate from ICCD and MRI; root README is intentionally unchanged by this package.
- Official score **100/100** (04:12:25) with seven correctly timed procedural saves plus verified interference, Visibility, Bell and S data.
- Document the decisive minimum-scope experiment: adding the beam dump (p19) to the seven-piece generation module made step 2 officially credited even with lights still on and BBO-front 404 plate left at default.
- Publish the verified real relative-mouse drag primitive (`drag_real_v3.ps1`), full runbook, instrument/answer tables, privacy-redacted evidence and QLab-specific Skill/adaptation prompt.
- Record rejected approaches (cursor teleportation while button-down, early blue-state saves, blind angle tuning) so they are not repeated.

## 0.2.3 — 2026-12-17

- Crop the MRI official-score evidence to only the MRI grade row and its table/query header; remove unrelated course rows, banner and browser chrome.
- Clarify screenshot scope in the MRI README, evidence notes and third-party notice.

## 0.2.2 — 2026-12-17

- Commit the user's hand-edited README onboarding instructions verbatim.
- Rename the repository folder to `HuBi-virtual-lab-with-agent` and update repository-name references in maintainer docs/getting-started examples.

## 0.2.1 — 2026-12-17

- Replace the root README with a human-friendly onboarding guide (DSH setup, permissions, Computer Use plugin prerequisites, and first-run steps).
- Move the detailed technical/maintainer README to `docs/project-guide.md` and fix its relative links.
- Add direct navigation to the ICCD and MRI experiment packages, skills, changelog and detailed reference.

## 0.2.0 — 2026-12-17

- Add standalone `mri/` experiment package (kept separate from ICCD, with its own docs, tools, evidence, assets, prompt and Skill).
- Official 核磁成像（3学时） result **100/100** from a fully scripted, unattended Q1–Q8 run (33m15s, 93 native-modulus readings).
- Add portable `mri/tools/Invoke-MriRound.ps1` orchestrator: reset once → official native GS acquisition → 「采样→显示模数据」numeric time-domain peak → adaptive near-peak sampling → fill/submit current task without a second reset → final confirmation.
- Add `native_mod_peak.ps1`/`native_mod_amp.py` native time-domain modulus measurement helpers and `run8.ps1 -CurrentTask -AnswerFile`.
- Add `mri/prompts/ADAPT_AND_RUN.md` and `mri/skills/mri-virtual-lab/` for agents to calibrate/generate a machine-local adapter before use.
- Document rejected methods (screenshot red/green reconstruction, FFT spectral-peak maximization, measure/reset mismatch) and privacy-redacted official 100 score evidence.

## 0.1.0 — 2026-12-16

- Initial public-ready release.
- Add reusable `ustcori-virtual-lab` generic Agent Skill and references.
- Add portable elevated Win32 InputAgent scripts (`scripts/win32`), removing personal paths from the original working scripts.
- Add ICCD experiment package with:
  - official 100/100 result evidence (redacted) from 2026-12-15;
  - full runbook, control/coordinate map, scoring guide, troubleshooting and 80→100 retrospective;
  - dedicated `iccd-virtual-lab` Skill and quick-reference cards;
  - validated ICCD click/drag/probe helpers and curated non-personal screenshots;
  - original guide reference with third-party notice.
