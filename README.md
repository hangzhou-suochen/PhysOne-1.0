
<div align="center">

# PhysOne 1.0

**Geometry-Aware Attention and Mixture-of-Experts for Physics Foundation Model**

</div>

---

## Overview

**PhysOne 1.0 is a unified neural surrogate — a *physics foundation model* — that predicts physical fields directly from geometry and operating conditions across several engineering disciplines that are normally handled by separate, domain-specific solvers.**

Traditional surrogates are built one discipline at a time: an aerodynamic model for the airframe, a separate solver for crashworthiness, another for acoustic metamaterials, another for antenna design. Every one of them needs its own data pipeline, its own training run and its own maintenance. PhysOne 1.0 takes the opposite route. A single framework accepts the irregular representation that each discipline actually uses — surface meshes, full-vehicle finite-element volumes, two-dimensional crystalline lattices, spherical observation grids — and returns the field that each discipline actually needs, without forcing every problem onto a common grid or into a common output tensor.

This repository hosts the project page and visualization assets for the model. 


---



## Architecture at a glance

Heterogeneous physical inputs are encoded from irregular geometry into a continuous latent representation; a shared geometry-aware representation drives sparse, domain-specialized expert computation; task-specific heads reconstruct each field in its own native form. Full algorithmic details are in the <a href="#preprint">preprint</a>.

<p align="center">
  <img src="assets/fig_architecture.png" width="820" alt="PhysOne 1.0 architecture overview">
</p>


---
## Visualization results

The five result panels below are held-out test cases. Every result panel is a prediction of the unified PhysOne 1.0 model. It is compared against the reference solver solution with an identical camera, colour scale and rendering pipeline, so ground truth and prediction can be read directly against each other.

### Scenarios covered

| Domain | Geometry | Operating conditions | Prediction target | Physical character |
| --- | --- | --- | --- | --- |
| **AirCraft** | 3-D aircraft surface mesh | Mach, angle of attack, sideslip | Six aerodynamic surface field components | Fluid dynamics |
| **Car-Crash** | 3-D full-vehicle finite-element geometry | Impact angle | Per-node displacement trajectory | Nonlinear structural dynamics |
| **Helmholtz** | 2-D crystalline acoustic metamaterial | Frequency, wavenumber, geometric parameters | Complex acoustic pressure `[Re(p), Im(p)]` | Frequency-domain acoustics |
| **Electromagnetics — near field** | 3-D automotive body with variable roof aperture | Sunroof length/width ratios; 1.2 GHz excitation | Nine cabin field components | Frequency-domain Maxwell |
| **Electromagnetics — far field** | Same body and aperture sweep | Same excitation | `E_φ` antenna radiation pattern | Frequency-domain Maxwell |


### 1 · AirCraft — aerodynamic surface field

Two components of the six-channel aerodynamic surface field, rendered on the original **331,971-point** aircraft surface mesh, for three inflow cases (rows **a–c**). Component 2 (top panel of each row) carries the largest per-point variance and appears as a smooth, broadly distributed field over the suction surface; component 4 (bottom panel) is zero-mean with strong spanwise striations. Relative `L₂` error over these cases is **0.0370–0.0391**, evaluated at the 6,526 voxel centres where the field is defined.


<p align="center">
  <img src="assets/fig_aircraft_combined.png" width="620" alt="AirCraft aerodynamic surface field: ground truth, prediction and absolute error for three inflow cases">
</p>



### 2 · Car-Crash — full-vehicle structural response

At this instant the field is dominated by a near-uniform translation of the body — the passenger cell, bed and roof sit in the top colour band — on which the front-end impact zone is superimposed as a compact low-displacement region. The prediction reproduces the body level, the extent and boundary of the front-end patch, and the wheel pattern on both vehicles. The residual concentrates at the boundary of the front-end patch and around the wheel arches, while the parts that move the most are reproduced with no visible difference at this rendering scale. Trajectory-mean relative `L₂` errors are **1.02 %** over 41 steps (Silverado) and **0.52 %** over 25 steps (Toyota).


<p align="center">
  <img src="assets/fig_carcrash_combined.png" width="880" alt="Car-Crash per-node displacement magnitude on two full vehicle meshes: ground truth versus prediction in three views">
</p>



### 3 · Helmholtz — acoustic field in a crystalline metamaterial

Complex pressure magnitude `|p|` in a two-dimensional crystalline acoustic metamaterial (split-ring resonator chain) at three frequencies spanning about one octave (rows **a–c**). The upper panel of each row shows the full computational domain at its true data aspect ratio; the lower panel zooms on the first three scatterer periods. White gaps are regions without data points (split-ring voids). The relative `L₂` error **0.016–0.024** across these cases, smallest for the resonant low-frequency case and largest where fine inter-ring structure dominates.

<p align="center">
  <img src="assets/fig_helmholtz_combined.png" width="880" alt="Phononic crystal acoustic pressure magnitude: ground truth, prediction and absolute error at three frequencies">
</p>



### 4 · Electromagnetics — near field in the vehicle cabin

Total electric field `E_total` in the vehicle cabin for three **held-out** roof-aperture designs (rows **a–c**), rendered as an X-ray point cloud whose opacity follows field strength, with a semi-transparent glass-roof shell. Over the three selected aperture geometries the macro relative `L₂` error stays in **0.0127–0.0169**; for case (a) the 99th-percentile absolute error is 0.0087 V, ≈0.24 % of the peak field. The residual is confined to the aperture edge and the weak-field interior.

<p align="center">
  <img src="assets/fig_em_nearfield_combined.png" width="820" alt="Electromagnetic near field in the vehicle cabin for three held-out antenna aperture designs">
</p>



### 5 · Electromagnetics — far-field radiation pattern

Antenna far-field radiation pattern with radial coordinate `r = E_φ` (in volts) on a spherical grid of **65,341 directions**, for three held-out designs (rows **a–c**). Both the lobed structure and the fine diffraction striations near the nadir are reproduced. Pooled relative `L₂` error stays within **0.0043–0.0080** (`R² ≥ 0.99988`) across the three cases; the error shell shows that the residual lives on the deep nulls and low-order lobe intersections, where the absolute field is small — exactly the region most sensitive to aperture size, and the reason the figure is rendered with a bounded absolute-error colour scale.

<p align="center">
  <img src="assets/fig_em_farfield_combined.png" width="700" alt="Antenna far-field radiation patterns for three held-out designs: ground truth, eight-seed ensemble prediction and absolute error">
</p>

---

## Preprint

| | |
| --- | --- |
| **Title** | *PhysOne 1.0: Geometry-Aware Attention and Mixture-of-Experts for Physics Foundation Model* |
| **Preprint** | `TBD` → `https://arxiv.org/abs/<ARXIV-ID>` |

---
