% ==================================================
% MS-E2133 - Systems analysis laboratory II
% Matlab-script: Simulation and control of a thermal power plant
% ==================================================
% 
% Run this script to initialize the values needed in models/plant_pid.slx
% 
% The model is simulated with sim() near the end of this script.

%% Paths
% Shared functions (common/) and Simulink models (models/) live at the
% repository root; figures and results are written next to this script.
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
addpath(fullfile(here, "..", "common"), fullfile(here, "..", "models"));

%% Parameters and initial values

T1 = 30.0; % time constant of the steam production in the boiler [s]
Ts = 15.0; % storage capacity of the boiler [kg/bar]

% Conversion factors:
k0 = 1.0; % conversion factor from the fuel injection to the steam production
k1 = 2.0;	% flow resistance from the boiler to the steam stock [kg/(s*bar)]
k2 = 1/30;	% storage capacity of the steam stock [kg/bar]
k3 = 0.4;	% flow resistance to the turbine [kg/(s*bar)]
k4 = 1/300;	% storage capacity of the counter pressure stock [kg/bar]
k5 = 0.6;	% flow resistance into the steam battery [kg/(s*bar)]
k6 = 0.6;	% flow resistance out of the steam battery [kg/(s*bar)]

% Steam battery:
h1 = 8.3; % parameter of the steam battery
h2 = 21.0; % parameter of the steam battery [bar]
pcp = 13.0;	% battery charging pressure
k_in = 25.5;	% amplification of battery charge control
k_out = 210.0;	% amplification of battery discharge control


% Equilibrium values:
u_0 = 35.7; % fuel injection [kg / s] <= Value changed in step block 
fp_0   = 35.7;	% steam generation in the boiler [kg/s]
pk_0   = 91.0;	% pressure of the boiler [bar]
pkp_0  = 89.25;	% pressure of the high pressure stock [bar]


fin_0  = 0.0;	% flow into the battery [kg/s]
fout_0 = 0.0;	% flow out of the battery [kg/s]
pa_0   = 10.0;	% pressure of the battery [bar]
ma_0   = 150000.0; % mass of the water in the battery [kg]

fkul_0 = 35.7; % flow to consumption [kg/s]
pvp_0  = 3.0;	% pressure of the counter pressure stock [bar]

%% Simuloidaan ex. 3 säädetään vähän PID controlleria

z1_0 = 1;
z1_time = 200;

% Ex. 2 eager worker opens valve from open to open

% flow_to_add = 3;
% fg_eq = k3*z1_0*pkp_0;
% z1_1 = (fg_eq + flow_to_add)/ (k3*(pkp_0 + flow_to_add));
z1_1 = z1_0;

%% Ex. 3. Step in fuel injection i. e. no step
u_0_1 = u_0 + 3;
u_0_time = 500;


%% Optimal PID control values from lecture.
% p_val = 3.6944;
% i_val = 0.0522;
% d_val = 50;

%% Manuaalista kokeilua
p_val = 1;
i_val = 0;
d_val = 0;

Simulation_Time = 1500;
SimOut = sim('plant_pid',Simulation_Time);

plot_latex(SimOut.time, SimOut.pkp, fullfile(here, "figs", "p_sweep", "kp1_pkp_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$");

plot_latex(SimOut.time, SimOut.fg, fullfile(here, "figs", "p_sweep", "kp1_fg_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]")

%% Toinen arvo

p_val = 2;
i_val = 0;
d_val = 0;

Simulation_Time = 1500;
SimOut = sim('plant_pid',Simulation_Time);

plot_latex(SimOut.time, SimOut.pkp, fullfile(here, "figs", "p_sweep", "kp2_pkp_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$");

plot_latex(SimOut.time, SimOut.fg, fullfile(here, "figs", "p_sweep", "kp2_fg_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]")

%% Kolmas arvo

p_val = 5;
i_val = 0;
d_val = 0;

Simulation_Time = 1500;
SimOut = sim('plant_pid',Simulation_Time);

plot_latex(SimOut.time, SimOut.pkp, fullfile(here, "figs", "p_sweep", "kp5_pkp_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$");

plot_latex(SimOut.time, SimOut.fg, fullfile(here, "figs", "p_sweep", "kp5_fg_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]")


%% Z N tuning shitti

plot_latex_zn(SimOut.time, SimOut.pkp, fullfile(here, "figs", "zn_step_response_60lw.pdf"), 0.6, XLabel="$t$ [s]", YLabel="$y$");
[fig, zn] = plot_latex_zn(SimOut.time, SimOut.pkp, fullfile(here, "figs", "zn_step_response_60lw.pdf"), StepTime=1, StepSize=2);