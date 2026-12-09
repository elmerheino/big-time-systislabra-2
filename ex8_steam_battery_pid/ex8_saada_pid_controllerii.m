% ==================================================
% MS-E2133 - Systems analysis laboratory II
% Matlab-script: Simulation and control of a thermal power plant
% ==================================================

% ex8 skripti tekee kans kuvaajt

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

% No step in the fuel injection (u_0_time = 0 is the sample time of the block)
u_0_1 = u_0;
u_0_time = 0;

% The plant worker has closed the valve back to z1 = 1.0
z1_0 = 1.0;
z1_time = 600;
z1_1 = 1.0;

% The flow to consumption increases by 2 kg/s at t = 200 s
dfkul = 2.0;
dfkul_time = 200;

% Steam battery on (1) or off (0)
bat_max = 1;

%% Net flow into the steam battery (charging - discharging) [kg/s]
% Not logged in the model. It is calculated from p_vp and p_a with the same
% equations as the battery controllers in the model:
%   charging:    k5*sqrt(pcp^2 - pa^2) * clamp(-k_in*(pvp_0 - pvp),    0, bat_max)
%   discharging: k6*pa                 * clamp( k_out*(pvp_0 - pvp)/pa, 0, bat_max)

charge    = @(pvp, pa) k5*sqrt(pcp^2 - pa.^2) .* min(max(-k_in*(pvp_0 - pvp), 0), bat_max);
discharge = @(pvp, pa) k6*pa .* min(max(k_out*(pvp_0 - pvp)./pa, 0), bat_max);
calc_fbat = @(pvp, pa) charge(pvp, pa) - discharge(pvp, pa);

%% State feedback controller with integral action
% u = u_0 - K_tilde * [fp - fp_0; pk - pk_0; pkp - pkp_0; xi],  xi' = pkp_0 - pkp
% Choosing the K~ corresponding to 0.1 R in ricatti equation

K_tilde = [9.3069   10.6830   21.4109   -0.7906];

%% Common settings for all runs

Simulation_Time = 800;
tGrid = (0:0.5:Simulation_Time).';

%% ===== No controller =====

%% No controller
p_val = 0;
i_val = 0;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_none   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_none    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_none = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_none  = calc_fbat(pvp_none, pa_none);

%%  P controller, P = 1, 5, 20 

%% P = 1
p_val = 1;
i_val = 0;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_P1   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_P1    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_P1 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_P1  = calc_fbat(pvp_P1, pa_P1);

%% P = 5
p_val = 5;
i_val = 0;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_P2   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_P2    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_P2 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_P2  = calc_fbat(pvp_P2, pa_P2);

%% P = 20
p_val = 20;
i_val = 0;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_P3   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_P3    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_P3 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_P3  = calc_fbat(pvp_P3, pa_P3);

%% I controller, I = 0.01, 0.05, 0.2, 1

%% I = 0.01
p_val = 0;
i_val = 0.01;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_I1   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_I1    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_I1 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_I1  = calc_fbat(pvp_I1, pa_I1);

%% I = 0.05
p_val = 0;
i_val = 0.05;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_I2   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_I2    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_I2 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_I2  = calc_fbat(pvp_I2, pa_I2);

%% I = 0.2
p_val = 0;
i_val = 0.2;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_I3   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_I3    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_I3 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_I3  = calc_fbat(pvp_I3, pa_I3);

%% I = 1
p_val = 0;
i_val = 1;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_I4   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_I4    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_I4 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_I4  = calc_fbat(pvp_I4, pa_I4);

%% PI controller, (P, I) = (1, 0.2), (5, 0.2), (20, 0.2), (5, 1)

%% PI: P = 1, I = 0.2
p_val = 1;
i_val = 0.2;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_PI1   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_PI1    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_PI1 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_PI1  = calc_fbat(pvp_PI1, pa_PI1);

%% PI: P = 5, I = 0.2
p_val = 5;
i_val = 0.2;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_PI2   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_PI2    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_PI2 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_PI2  = calc_fbat(pvp_PI2, pa_PI2);

%% PI: P = 20, I = 0.2
p_val = 20;
i_val = 0.2;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_PI3   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_PI3    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_PI3 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_PI3  = calc_fbat(pvp_PI3, pa_PI3);

%% PI: P = 5, I = 1
p_val = 5;
i_val = 1;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_PI4   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_PI4    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_PI4 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_PI4  = calc_fbat(pvp_PI4, pa_PI4);

%% ID controller, I = 0.2, D = 0, 10, 100, 1000

%% ID: D = 0
p_val = 0;
i_val = 0.2;
d_val = 0;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_ID1   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_ID1    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_ID1 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_ID1  = calc_fbat(pvp_ID1, pa_ID1);

%% ID: D = 10
p_val = 0;
i_val = 0.2;
d_val = 10;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_ID2   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_ID2    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_ID2 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_ID2  = calc_fbat(pvp_ID2, pa_ID2);

%% ID: D = 100
p_val = 0;
i_val = 0.2;
d_val = 100;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_ID3   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_ID3    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_ID3 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_ID3  = calc_fbat(pvp_ID3, pa_ID3);

%% ID: D = 1000
p_val = 0;
i_val = 0.2;
d_val = 1000;
SimOut = sim('plant_steam_battery_PID', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pvp_ID4   = interp1(tu, SimOut.pvp(iu),  tGrid);
pa_ID4    = interp1(tu, SimOut.pa(iu),   tGrid);
valve_ID4 = interp1(tu, SimOut.z1(iu),   tGrid);
fbat_ID4  = calc_fbat(pvp_ID4, pa_ID4);

%% Save results

if ~isfolder(fullfile(here, "results"))
    mkdir(fullfile(here, "results"));
end
save(fullfile(here, "results", "pid_manual_ex8.mat"), "tGrid", "pvp_*", "fbat_*", "valve_*");

%% Plot (reads the saved results, can be run on its own)

run(fullfile(here, "ex8_plotsw.m"))