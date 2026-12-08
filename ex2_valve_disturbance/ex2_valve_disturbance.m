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
% u_0 = 35.7; % fuel injection [kg / s] <= Value changed in step block 
fp_0   = 35.7;	% steam generation in the boiler [kg/s]
pk_0   = 91.0;	% pressure of the boiler [bar]
pkp_0  = 89.25;	% pressure of the high pressure stock [bar]


fin_0  = 0.0;	% flow into the battery [kg/s]
fout_0 = 0.0;	% flow out of the battery [kg/s]
pa_0   = 10.0;	% pressure of the battery [bar]
ma_0   = 150000.0; % mass of the water in the battery [kg]

fkul_0 = 35.7; % flow to consumption [kg/s]
pvp_0  = 3.0;	% pressure of the counter pressure stock [bar]

%% Running the simulations inside of the Matlab-script

%% Simuloidaan case  ex. 2 

% Ex. 2 woker opens valve from open to open
z1_0 = 1;
z1_time = 600;
z1_1 = 1.0840336;

% p_val PID controller P value
p_val = 0.00;

Simulation_Time = 1500;
SimOut = sim('plant_pid',Simulation_Time);

%figure;
%plot(SimOut.time, SimOut.pkp)

plot_latex(SimOut.time, SimOut.pkp, fullfile(here, "figs", "open_loop_pkp_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$");

plot_latex(SimOut.time, SimOut.fg, fullfile(here, "figs", "open_loop_fg_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]")