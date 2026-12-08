# MS-E2133 Systems analysis laboratory II – Thermal power plant

MATLAB/Simulink work for the thermal power plant assignment. The assignment
text is in [`docs/instructions.pdf`](docs/instructions.pdf).

## Layout

```
.
├── docs/
│   └── instructions.pdf                 assignment text
├── report/                              LaTeX report, mirrored from Overleaf (read-only here)
├── common/                              shared MATLAB functions
│   ├── plot_latex.m                     LaTeX-styled figure export
│   └── plot_latex_zn.m                  Ziegler–Nichols step-response figure + gains
├── models/                              Simulink models (added to the path by every script)
│   ├── plant_pid.slx                    plant with PID controller            (ex. 2, 3)
│   ├── plant_state_feedback.slx         plant with state feedback u = -Kx    (ex. 4)
│   ├── plant_state_feedback_int.slx     state feedback + integral action     (ex. 5)
│   └── archive/                         untouched course template and old snapshots
├── ex2_valve_disturbance/
│   ├── ex2_valve_disturbance.m          open loop, valve z1 opened at t = 600 s
│   └── figs/
├── ex3_pid_control/
│   ├── ex3_pid_manual.m                 manual P / PI / PID tuning, saves results
│   ├── ex3_pid_manual_plots.m           figures from results/pid_manual.mat
│   ├── ex3_p_gain_sweep.m               single-run P-gain figures (Kp = 1, 2, 5)
│   ├── ex3_zn_tuning.m                  Ziegler–Nichols step-response tuning
│   ├── figs/{manual,p_sweep}/
│   └── results/
├── ex4_state_feedback/
│   ├── ex4_state_feedback.m             LQR state feedback
│   ├── figs/
│   └── results/
└── ex5_integral_action/
    ├── ex5_integral_action.m            LQR state feedback with integral action
    ├── figs/
    └── results/
```

## Running

Open any `exN_*/exN_*.m` script and run it. Each script adds `common/` and
`models/` to the MATLAB path itself, and writes its figures to `figs/` and
its `.mat` results to `results/` inside its own exercise folder, so it does
not matter what MATLAB's current folder is.

## Report (Overleaf)

`report/` is a one-way mirror of the Overleaf project, kept up to date by
[`.github/workflows/sync-overleaf.yml`](.github/workflows/sync-overleaf.yml)
(hourly, or on demand from the Actions tab → *Sync report from Overleaf* →
*Run workflow*). The workflow only clones from Overleaf; it never pushes to it.
Edit the report on Overleaf, not here: local edits to `report/` are
overwritten on the next sync.

## Figure names

`<what>_<signal>_<width>lw.pdf`, where

- `signal` is `pkp` (pressure of the high pressure stock), `fg` (flow into
  the turbine) or `u` (fuel injection), and
- `width` is the width the figure was made for, as a fraction of
  `\linewidth` (`45lw` → `0.45\linewidth`, `95lw` → `0.95\linewidth`).

For example `ex3_pid_control/figs/manual/pi_pkp_45lw.pdf` is the PI tuning
study, high pressure stock pressure, made for half a column.
