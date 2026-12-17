# Third-party notices / 第三方材料说明

## Original work in this repository

Unless a file says otherwise, the scripts, skills and notes authored for this repository are released under the MIT License (`LICENSE`).

## Teaching guide and experiment wording

`iccd/reference/ICCD实验指导书.pdf` and its extracted text are copies of the experiment guide supplied in the original working workspace. They are included as study/reference material for students and for describing how the simulation is meant to be used. Copyright in the guide, its figures and any vendor wording belongs to its original authors/publisher (the guide names 科大奥锐 / USTCORi; the course page is the Hunan University virtual physics lab system).

Before publishing this repository publicly, the maintainer should either:

1. confirm that redistribution of the guide is permitted (for example by the course/institution or an open license), or
2. remove the PDF/text under `iccd/reference/` and replace them with a link to the official guide plus the repository's own independently written summary.

MIT licensing of this repository does **not** relicense third-party teaching materials, screenshots or trademarks.

## Screenshots

The screenshots in `iccd/assets/`, `mri/assets/` and `qlab/assets/` were captured from the local virtual experiment for documentation. Any names, student IDs, accounts or other personal data were removed/covered before publication. The MRI score evidence is tightly cropped to the grade-table header and the single MRI result row. The QLab final-score evidence is tightly cropped to the grade-table header and the single QLab row; the minimal-run report is cropped and has its account/name line covered. Browser chrome, personal fields and unrelated historical rows are not published. The logo, UI artwork and instrument images remain the property of their original rights holders.

## QLab reference material and scope

`qlab/docs/` contains independently written summaries, coordinates, fixed-bank reference values and troubleshooting observations for the QLab virtual experiment. No third-party QLab guide PDF or full extracted text is redistributed. The scripts under `qlab/tools/` use the Windows input APIs on the user's authorized desktop only; they do not read credentials or modify scores. Reference data in `qlab/evidence/` was verified against a 100-point local submission and is not a claim of universal constants or a guarantee of future scores.

## MRI reference material and scope

`mri/docs/` contains independently written summaries of the official instructions and observed behavior; no third-party MRI guide PDF or full extracted text is redistributed in `mri/reference/`. The reference run's answer JSON and measurement CSV under `mri/evidence/` contain no account identifiers or browser data. T1/T2 constants in the reference automation were verified for this client/task bank; other versions must perform the native fitting procedures themselves.

## Trademarks

USTCORi, 科大奥锐, 湖南大学 and other product/institution names are trademarks of their respective owners. This community project is not affiliated with, endorsed by, or sponsored by them.

## No warranty of fitness for assessment

The workflow is for authorized learning, practice and accessibility automation. Grades reported here are for a particular local client version and server session on 2026-12-15; they are not a guarantee of future scores.
