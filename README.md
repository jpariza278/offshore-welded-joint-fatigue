# Offshore welded-joint fatigue under variable sea states

**MATLAB academic project · random vibration · stress power spectral density · Rainflow · Miner · Narrow Band · Dirlik**

How long could a welded tubular joint in a deep-water offshore platform withstand wave-induced stress? This project studies that question from a prescribed **stress power spectral density (PSD)**. I modeled 11 sea states, generated sample stress histories, implemented cycle-based fatigue calculations, and compared spectral fatigue estimates for one representative sea state.

This is an academic method demonstration for a **joint**, not a certified remaining-life assessment of an entire platform. The provided assignment does not include joint geometry, inspection data, sea-state occurrence probabilities, or a field-validated S–N curve.

![Saved MATLAB stress PSDs for the 11 sea states](figures/project1_psd.png)

*Saved MATLAB figure from the original Project 1 Live Script. Curves correspond to sea states 1–11 in code order; the original figure labels them `data1`–`data11`. Frequency is in Hz. Stress PSD units depend on the unresolved stress-unit convention discussed below.*

## Engineering problem

The course brief defines a stress PSD for a welded tubular joint, with structural natural frequency **0.286 Hz** and damping ratio **0.02**. Significant wave height `Hs` and dominant period `Td` vary across **11 sea states**: `Hs = 0.76–16.01 m` and `Td = 4.40–17.30 s`. The first assignment asks for combined fatigue damage and life using synthesized stress histories. The follow-on assignment restricts the analysis to **sea state 4** (`Hs = 5.53 m`, `Td = 10.30 s`) and asks for a comparison of spectral methods.

The PSD has two notable features in the saved MATLAB plot: wave-energy peaks move with the sea state, while the sharp structural response remains near `fn = 0.286 Hz`. This is why fatigue damage cannot be inferred from wave height alone. The exact equation and input table are in [Method and inputs](docs/method-and-inputs.md).

## My work

The supplied project record identifies these contributions:

1. Parameterized the 11 sea states and evaluated the prescribed stress PSD over a frequency grid in MATLAB.
2. Synthesized sample stress time histories from the spectra and visualized how the response changes across states.
3. Implemented Rainflow cycle counting, a Goodman mean-stress correction, a Basquin S–N relation, and Miner damage accumulation.
4. For sea state 4, calculated spectral moments and the zero-upcrossing rate, then implemented Narrow Band and two numerical forms of Dirlik's method.

The original files include a spectral script named for **Matteo Fondin and Juan Ariza**. This repository preserves that filename and presents the work as an academic project with collaborators; it does not claim sole authorship of every original file.

## Workflow

```mermaid
flowchart LR
    A[11 sea states: Hs, Td] --> B[Prescribed stress PSD G(f)]
    B --> C[Gaussian Fourier coefficients]
    C --> D[Sample stress histories]
    D --> E[Rainflow cycles]
    E --> F[Goodman + S-N + Miner damage]
    B --> G[State 4 spectral moments]
    G --> H[Zero-upcrossing rate]
    H --> I[Narrow Band and Dirlik damage rates]
```

![Saved MATLAB stress histories for the 11 sea states](figures/project1_stress_signals.png)

*Saved realization from the original Project 1 Live Script. Each history spans only its state's dominant period, so these traces illustrate the synthesis method rather than a representative operating year.*

## Results in the original saved executions

| Calculation | Saved output | What it establishes |
| --- | ---: | --- |
| Project 1 temporal version A | `1.4695e8` in variable `cycles`; printed as **4 years, 240 days, 19 h** | A saved execution of the original code. The unit conversion is not justified by the modeled exposure. |
| Project 1 temporal version B | `1.4784e9` in variable `cycles`; printed as **46 years, 320 days, 17 h** | An alternative saved execution differing by about a factor of ten. Neither number is selected as a final service-life estimate. |
| State 4, Narrow Band | **297 years, 96 days, 22 h** | Conditional spectral estimate using the script's S–N parameters and continuous exposure to state 4. |
| State 4, Dirlik analytical | **442 years, 7 days, 16 h** | Conditional spectral estimate for the same state and script parameters. |
| State 4, Dirlik density integration | **442 years, 8 days, 7 h** | Numerical cross-check of the analytical Dirlik expression, not a third independent fatigue model. |

These values are **embedded outputs in the original `.mlx` files**. MATLAB was unavailable in the review environment, so I did not claim a fresh rerun. The two temporal outputs disagree, and the temporal code treats a repetition count as elapsed seconds. The spectral outputs are for a single hypothetical sea state and cannot be substituted for a weighted 11-state service-life prediction. [Engineering assessment](docs/engineering-assessment.md) records the issues and the validation work required.

## Repository guide

| Path | Purpose |
| --- | --- |
| [`matlab/live/project1/`](matlab/live/project1/) | Original Project 1 Live Script and its two helper functions. |
| [`matlab/live/project1_alternate/`](matlab/live/project1_alternate/) | Alternate Project 1 Live Script with a different saved output. |
| [`matlab/live/project2/`](matlab/live/project2/) | Original Project 2 Live Script, standalone `.m` script, and helpers. |
| [`matlab/readable/`](matlab/readable/) | Code cells transcribed from the main `.mlx` files into GitHub-readable `.m` files, with section headings added. Calculations have not been silently repaired. |
| [`figures/`](figures/) | Figures extracted from the saved MATLAB Live Script outputs. |
| [`data/sea_states.csv`](data/sea_states.csv) | The 11 input pairs transcribed from the assignment. |
| [`docs/method-and-inputs.md`](docs/method-and-inputs.md) | Mathematical model, parameters, and both computational paths. |
| [`docs/engineering-assessment.md`](docs/engineering-assessment.md) | Interpretation limits, known code issues, and next validation steps. |
| [`tools/extract_live_scripts.py`](tools/extract_live_scripts.py) | Recreates the readable `.m` copies and saved figure assets from the `.mlx` archives. |

The three course PDFs remain outside this public repository. Their problem statement and model data are summarized here for context; the repository contains the project's code and its own documentation.

## Reproducing the code

Use MATLAB with the functions `normrnd` and `rainflow` available. The original Live Scripts and the readable exports have separate execution paths:

```matlab
cd('matlab/readable')
project1_temporal     % Original calculations: see limitations before interpreting life
project2_spectral     % Sea state 4: Narrow Band and two Dirlik formulations
```

`DSP.m` and `time_format_conversion.m` are in the same folder as these readable scripts. Alternatively, open the corresponding `.mlx` files inside `matlab/live/project1/` or `matlab/live/project2/` in MATLAB. The standalone Project 2 `.m` file in `matlab/live/project2/` uses a **different lower frequency bound** from the Project 2 Live Script. The output is random in Project 1 because the original code does not fix an RNG seed.

To regenerate the text exports and saved figures from the original Live Scripts, run `python tools/extract_live_scripts.py` with Python 3. No MATLAB is required for this extraction step.

## Scope and provenance

This repository preserves the original academic calculations and makes their assumptions visible. The PSD and sea-state table come from the supplied *Projet Deep Water* assignment; the theoretical appendix covers Basquin, spectral moments, Miner, Narrow Band and Dirlik. The narrative account of my contribution comes from the accompanying project summary. The original course PDFs and exploratory notebooks unrelated to the fatigue deliverables are not published here.

The strongest next step is to establish a consistent stress unit and S–N calibration, verify PSD-to-time-history variance, obtain sea-state occurrence durations, then calculate damage **per unit service time**. Until that is done, the saved life figures are best read as method outputs, not engineering design values.
