# Method and inputs

## Prescribed problem

The academic brief models fatigue at a welded tubular joint in an offshore platform through the **stress-response** PSD `G(f)`, rather than through a full wave-to-structure finite-element model:

```text
                 A Hs^phi exp[-1050 / (Td 2πf)^4]
G(f) = ------------------------------------------------------------
       Td^4 (2πf)^5 { [1 - (f/fn)^2]^2 + [2 ξ f/fn]^2 }
```

Here `f` is frequency in Hz; `Hs` is significant wave height; `Td` is dominant wave period; `fn` is the structural natural frequency; and `ξ` is damping ratio. The equation is reproduced from the image in the Project 1 brief and the unchanged MATLAB `DSP` function.

| Parameter | Original value | Where it enters |
| --- | ---: | --- |
| Scale factor `A` | 5580 | Stress PSD numerator |
| Sea-height exponent `phi` | 3.25 | `Hs^phi` |
| Natural frequency `fn` | 0.286 Hz | Resonance denominator |
| Damping ratio `ξ` | 0.02 | Resonance denominator |
| Maximum analyzed frequency | 0.5 Hz | Numerical grid |
| Number of grid intervals | `2^12 = 4096` | `df = (fmax-fmin)/4096`, 4097 samples including endpoints |

The Project 1 Live Scripts and Project 2 Live Script use `fmin = 10e-4 = 0.001 Hz`. The standalone Project 2 `.m` script uses `fmin = 0.0001 Hz`. This inconsistency is retained rather than silently standardized. A source comment incorrectly describes `phi` as a natural frequency; its role in the formula is an exponent.

## Sea-state inputs

These are also provided as [`data/sea_states.csv`](../data/sea_states.csv).

| State | Hs (m) | Td (s) | State | Hs (m) | Td (s) |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0.76 | 4.40 | 7 | 9.90 | 13.60 |
| 2 | 2.28 | 7.70 | 8 | 11.43 | 14.70 |
| 3 | 3.81 | 9.10 | 9 | 12.96 | 15.80 |
| 4 | 5.53 | 10.30 | 10 | 14.48 | 16.50 |
| 5 | 6.86 | 11.60 | 11 | 16.01 | 17.30 |
| 6 | 8.38 | 12.70 | | | |

The assignment gives **no occurrence probability or annual duration** for any state. A weighted annual damage rate cannot be obtained from this table alone.

## Project 1: time-domain route

The first Live Script computes `G(k,f)` for all 11 states. It then constructs one stress realization `X_k(t)` from independent normal Fourier coefficients and cosine/sine terms at every frequency-grid point. Each realization has 1000 samples spanning `0 ≤ t ≤ Td(k)`.

The code calls MATLAB `rainflow` and extracts cycle range, mean stress and count. It takes stress amplitude `Sa = range/2`, adjusts the Basquin stress coefficient with Goodman (`sf_prime = sf × (1 - Sm/Su)`), and sums `count/Nf(Sa)` using Miner. The original parameter values in the temporal code are `b = -0.2513`, `sf = 1.95e4`, `Su = 200`, and critical damage `Dcr = 0.5`.

The Project 1 brief, however, prints `s' = 1.97e4 Pa` and `Su = 200 MPa`. The implementation does not document a conversion that puts the random stress signal and `Su` in the same units. It computes `Dcr / sum(total_damage)` and calls the result `cycles`, then passes it to a function expecting **seconds**. No sea-state weighting or time normalization appears in the source.

## Project 2: spectral route

Only sea state 4 is used. The code evaluates the same PSD and computes the angular-frequency-weighted moments

```text
m_n = integral (2πf)^n G(f) df,  n = 0, 1, 2, 4
ν_0 = sqrt(m_2/m_0) / (2π)    zero-upcrossing rate
```

Numerical integration uses MATLAB `trapz`. The saved PSD is shown below.

![Saved state 4 stress PSD](../figures/project2_sea_state4_psd.png)

With `T = 1 s`, `beta = 4.35`, `C = 1.23e15`, and `Dcr = 1`, Narrow Band evaluates a Rayleigh amplitude expectation; Dirlik uses a mixed amplitude distribution calculated from `m0,m1,m2,m4`. One Dirlik implementation uses the analytical gamma-function expression; the second integrates the amplitude density numerically on `Sa = 0:0.1:6 sqrt(m0)`. Life is `Dcr / expected_damage_per_second`. These are **conditional** calculations assuming continuous exposure to state 4 and the script's S–N calibration.

The Project 2 brief asks for a third spectral method and a conclusion about frequency bandwidth. Neither is completed by the supplied code. The two Dirlik expressions are alternate evaluations of one model.

## Original source record

This documentation is based on the provided `PROJET1.pdf` (2 pages), `PROJET2.pdf` (1 page), `Annexe.pdf` (6 pages), MATLAB Live Scripts and `.m` files. The PDFs are retained in the local source folder and are intentionally excluded from the public repository. Formula transcription was checked against the image embedded in `PROJET1.pdf`; saved figures and result strings were extracted directly from the `.mlx` archives. No MATLAB rerun was available during repository preparation.
