# 🎤 MEMS Capacitive Microphone – Lumped-Parameter Simulation (MATLAB)

> **Note:** This is a 2026 re-implementation of my earlier MEMS microphone coursework project. The original MATLAB/Simulink files were not kept, so I rebuilt the model from first principles and extended it (noise, SNR, nonlinear distortion).

A single MATLAB script (`mems_microphone_sim.m`) that models a capacitive MEMS microphone, the kind used in phones and earbuds, from the physics of the diaphragm up to the electrical output. It uses core MATLAB only, with no toolboxes, and also runs in GNU Octave.

## How a MEMS microphone works

A very thin polysilicon **diaphragm** sits a few micrometres above a rigid, perforated **backplate**. Together they form a capacitor. A **bias voltage** charges this capacitor. Sound pressure moves the diaphragm, the air gap changes, and so the capacitance changes. Because the charge stays constant, the voltage changes in proportion to the deflection. That voltage is the audio signal.

## The model

The diaphragm is treated as a **mass–spring–damper** driven by sound pressure:

```
m·x'' + c·x' + k·x = A·p(t)
```

| Term | Physical origin | How it is computed |
|---|---|---|
| `k_mech` | bending stiffness of the clamped circular plate | plate theory: `k = 192πD/a²`, `D = Eh³/12(1−ν²)` |
| `k_air` | air trapped in the back volume acts as a spring | `k = ρ₀c₀²A²/V_back` |
| `k_el` | bias voltage pulls the plate → *negative* spring | `k = −ε₀AV_b²/g₀³` |
| `m_eff` | moving mass of the bent plate | kinetic energy of the mode shape → `9/5·ρhA` |
| `c` | air squeezed through the backplate holes | set by a damping ratio ζ = 0.35 |

**Read-out:** `v = (V_b/g₀)·x · C₀/(C₀+C_p)`. The parasitic capacitance `C_p` reduces the signal. A pressure vent adds a ~30 Hz high-pass.

## Results (default parameters)

| Quantity | Value | Typical commercial MEMS mic |
|---|---|---|
| Resonance frequency | 20.7 kHz | 15–30 kHz |
| Sensitivity @ 1 kHz | 17.9 mV/Pa = **−35.0 dBV/Pa** | −38 to −42 dBV/Pa |
| Pull-in voltage | 13.1 V (bias at 61 %) | bias typically 50–80 % of pull-in |
| Noise floor | 24.3 dBA SPL | 25–35 dBA |
| **SNR** (94 dB SPL, A-weighted) | **69.7 dB** | 60–70 dB |
| THD @ 94 / 120 / 130 dB SPL | 0.06 % / 1.3 % / 9.7 % | AOP (10 % THD) ≈ 120–135 dB SPL |

### Frequency response
The response is flat from ~50 Hz to ~10 kHz. It rolls off at low frequency because of the vent, peaks at the diaphragm resonance, then falls at 40 dB/decade.

![Frequency response](frequency_response.png)

### Noise and SNR
The damping that removes energy also injects random thermal force (fluctuation–dissipation theorem). This **Brownian noise** sets the noise floor and dominates over the preamplifier noise.

![Noise](noise.png)

### Nonlinear distortion
The electrostatic force `ε₀AV_b²/2(g₀−x)²` grows sharply as the gap closes, so very loud sound becomes asymmetric (harmonics). This was solved with `ode45` and analysed with an FFT.

![Time response](time_response.png)

### Design trade-off: bias voltage
A higher bias gives more sensitivity, but it softens the effective spring and moves the device closer to pull-in (collapse).

![Bias sweep](bias_sweep.png)

## Run it

```matlab
mems_microphone_sim
```

All parameters are at the top of the script. Try changing the diaphragm thickness `h`, the gap `g0`, the bias `Vb` or the back volume `Vback` and watch how sensitivity, resonance and SNR change.

## Simplifications
- The diaphragm is modelled as a piston equivalent of the first bending mode. Residual stress and higher modes are ignored.
- Squeeze-film damping is set as a damping ratio instead of being derived from the hole geometry.
- The linear frequency-domain model uses the electrostatic spring at zero deflection. The nonlinear time-domain model uses the exact force.
