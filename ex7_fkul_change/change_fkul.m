% ==================================================
% MS-E2133 - Systems analysis laboratory II
% Matlab-script: Simulation and control of a thermal power plant
% ==================================================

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
u_0    = 35.7;	% fuel injection [kg / s]
fp_0   = 35.7;	% steam generation in the boiler [kg/s]
pk_0   = 91.0;	% pressure of the boiler [bar]
pkp_0  = 89.25;	% pressure of the high pressure stock [bar]

fin_0  = 0.0;	% flow into the battery [kg/s]
fout_0 = 0.0;	% flow out of the battery [kg/s]
pa_0   = 10.0;	% pressure of the battery [bar]
ma_0   = 150000.0; % mass of the water in the battery [kg]

fkul_0 = 35.7; % flow to consumption [kg/s]
pvp_0  = 3.0;	% pressure of the counter pressure stock [bar]

%% Inputs of the model

% No fuel injection step
u_0_1 = u_0;
u_0_time = 0;

% Ex. 7: plant worker has closed back the step
z1_0 = 1.0;
z1_time = 600;
z1_1 = 1.0;

% Ex. 7: the flow to consumption increases suddenly by 2 kg/s
dfkul = 2.0;       % size of the step [kg/s]
dfkul_time = 200;  % time of the step [s]

%% State feedback controller with integral action
% u = u_0 - K_tilde * [fp - fp_0; pk - pk_0; pkp - pkp_0; xi],  xi' = pkp_0 - pkp
% Choosing the K~ correspsonding to 0.1 R in ricatti equation

K_tilde = [9.3069   10.6830   21.4109   -0.7906];

%% Simulating the thing with the disturbance in f_kul
Simulation_Time = 1000;
SimOut = sim('plant_state_feedback_fkul', Simulation_Time);

%% How far does the counter pressure move?

pvp_hi = 1.1*pvp_0;   % +10 % limit
pvp_lo = 0.9*pvp_0;   % -10 % limit

dev = max(abs(SimOut.pvp - pvp_0));
fprintf("min pvp = %.4f bar, max pvp = %.4f bar\n", min(SimOut.pvp), max(SimOut.pvp));
fprintf("largest deviation = %.4f bar = %.2f %% of pvp_0 (limit 10 %%)\n", dev, 100*dev/pvp_0);

%% Figures

% Counter pressure together with the +-10 % limits
fig = plot_latex(SimOut.time, [SimOut.pvp, pvp_hi*ones(size(SimOut.time)), pvp_lo*ones(size(SimOut.time))], ...
    "figs/pvp_fkul_step_95lw.pdf", 0.95, ...
    XLabel="$t$ [s]", YLabel="Counter pressure $p_{vp}$ [bar]", ...
    Legend=["$p_{vp}$", "$1.1\,p_{vp,0}$", "$0.9\,p_{vp,0}$"], ...
    LegendLocation="east", YLim=[2.5 3.5]);

% Draw the limits as red dashed lines and save again
ax = findobj(fig, 'Type', 'axes');
ln = flipud(ax(1).Children);
set(ln(2:3), 'LineStyle', '--', 'Color', [0.84 0.15 0.16]);
exportgraphics(fig, "figs/pvp_fkul_step_95lw.pdf", 'ContentType', 'vector', 'BackgroundColor', 'white');
close(fig);

% Counter pressure close to the step (automatic y-axis)
plot_latex(SimOut.time, SimOut.pvp, "figs/pvp_fkul_step_zoom_95lw.pdf", 0.95, ...
    XLabel="$t$ [s]", YLabel="Counter pressure $p_{vp}$ [bar]", ...
    XLim=[dfkul_time-10, dfkul_time+90], Close=true);

% Pressure of the battery
plot_latex(SimOut.time, SimOut.pa, "figs/pa_fkul_step_95lw.pdf", 0.95, ...
    XLabel="$t$ [s]", YLabel="Battery pressure $p_{a}$ [bar]", Close=true);

% Sitten viel pienemmät kuvaajat et voi tehä paneelin

%% Figures

% Counter pressure together with the +-10 % limits
fig = plot_latex(SimOut.time, [SimOut.pvp, pvp_hi*ones(size(SimOut.time)), pvp_lo*ones(size(SimOut.time))], ...
    "figs/pvp_fkul_step_45lw.pdf", 0.45, ...
    XLabel="$t$ [s]", YLabel="Counter pressure $p_{vp}$ [bar]", ...
    Legend=["$p_{vp}$", "$1.1\,p_{vp,0}$", "$0.9\,p_{vp,0}$"], ...
    LegendLocation="east", YLim=[2.5 3.5]);

% Draw the limits as red dashed lines and save again
ax = findobj(fig, 'Type', 'axes');
ln = flipud(ax(1).Children);
set(ln(2:3), 'LineStyle', '--', 'Color', [0.84 0.15 0.16]);
exportgraphics(fig, "figs/pvp_fkul_step_45lw.pdf", 'ContentType', 'vector', 'BackgroundColor', 'white');
close(fig);

% Counter pressure close to the step (automatic y-axis)
plot_latex(SimOut.time, SimOut.pvp, "figs/pvp_fkul_step_zoom_45lw.pdf", 0.45, ...
    XLabel="$t$ [s]", YLabel="Counter pressure $p_{vp}$ [bar]", ...
    XLim=[dfkul_time-10, dfkul_time+90], Close=true);

% Pressure of the battery
plot_latex(SimOut.time, SimOut.pa, "figs/pa_fkul_step_45lw.pdf", 0.45, ...
    XLabel="$t$ [s]", YLabel="Battery pressure $p_{a}$ [bar]", Close=true);