# Assessing inhibition as a major cause of forgetting

Experiments, stimuli, data and analyses for:

> Doppalapudi, A., & Shiffrin, R. M. *Assessing inhibition as a major cause of forgetting.* Proceedings of the National Academy of Sciences (accepted).

Correspondence: Richard Shiffrin (shiffrin@iu.edu) · Anirudh Doppalapudi (adoppalapudi@albany.edu)

## Overview

Three online cued-recall studies used a variant of the retrieval-practice paradigm (Anderson, Bjork & Bjork, 1994) with an added study phase, so that competition and selective use of context could be controlled. Each study has four phases:

1. Category–exemplar pairs are studied.
2. Some pairs are tested or restudied, or nothing happens (control).
3. New pairs are studied.
4. All pairs are given a final cued-recall test.

Some conditions preceded trials with 0.5 s picture primes that were either *irrelevant* or *relevant (harmful)*.

| Study | Experiment | Data | N | Categories | Paper table |
|---|---|---|---|---|---|
| 1 | `Experiments/Experiment_1.html` | `Data/Experiment_1_data/` | 139 | 16 | Table 3 |
| 2 | `Experiments/Experiment_2.html` | `Data/Experiment_2_data/` | 63 | 18 | Table 4 |
| 3 | `Experiments/Experiment_3.html` | `Data/Experiment_3_data/` | 139 | 18 | Table 5 |

## Repository layout

```
Experiments/
  Experiment_1.html        Study 1 (jsPsych)
  Experiment_2.html        Study 2
  Experiment_3.html        Study 3
  Plugin/Timeout2.js       Timed free-recall plugin used by all three studies
  inhib/
    related/               Relevant (harmful) picture primes, Studies 2 and 3
    unrelated/             Irrelevant picture primes, all studies
Analysis/                  MATLAB scripts: one per study, plus a combined analysis
Data/                      Cleaned participant files, one .xlsx per participant
```

## Running the experiments

The experiments use [jsPsych](https://www.jspsych.org/) 7.3.1, loaded from unpkg, so an internet connection is needed. Recruitment, consent and demographic screens from the original online sessions have been removed.

1. Download or clone the repository.
2. From inside `Experiments/`, start a local web server: `python -m http.server`
3. Open `http://localhost:8000/Experiment_1.html` (or `_2` / `_3`) in a browser.

At the end of a session the data are shown on screen as CSV.

## Running the analyses

The scripts need MATLAB with the Statistics and Machine Learning Toolbox.

1. In each study script, set the `dataFolder` line at the top to the matching folder in `Data/`.
2. Run the three study scripts. Each one prints its table from the paper (Tables 3–5). Results stay in the workspace with names suffixed `_1`, `_2` and `_3` so they can be combined.
3. Run the combined script to print Table 6, the omnibus sign test and SI Table S4. It runs any study script whose results are missing from the workspace.

## Data

Each participant file (`ss001.xlsx`, …) has two header rows followed by one row per trial, in four column groups:

- **Phase 1:** stimulus and studied item
- **Phase 2:** stimulus, prompt, response, answer, correct and RT
- **Phase 3:** stimulus and studied item
- **Phase 4:** prompt, response, answer, correct and RT

The files contain no identifying information. Participant responses are left exactly as typed.

## Citation

If you use these materials, please cite the paper above.
