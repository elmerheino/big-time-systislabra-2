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


% p_val = 3.6944;
% i_val = 0.0522;
% d_val = 50;

%% Common settings for all runs

Simulation_Time = 1500;

tGrid = (0:0.5:Simulation_Time).';


%% p controller

%% P = 1
p_val = 1;
i_val = 0;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_P1 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_P1  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_P1 = interp1(tu, SimOut.u(iu),  tGrid);

%% P = 2
p_val = 2;
i_val = 0;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_P2 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_P2  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_P2 = interp1(tu, SimOut.u(iu),  tGrid);

%% P = 5
p_val = 5;
i_val = 0;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_P5 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_P5  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_P5 = interp1(tu, SimOut.u(iu),  tGrid);


%% pi controller

%% PI: I = 0.01
p_val = 3.6944;
i_val = 0.01;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PI1 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PI1  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PI1 = interp1(tu, SimOut.u(iu),  tGrid);

%% PI: I = 0.03
p_val = 3.6944;
i_val = 0.03;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PI2 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PI2  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PI2 = interp1(tu, SimOut.u(iu),  tGrid);

%% PI: I = 0.0522
p_val = 3.6944;
i_val = 0.0522;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PI3 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PI3  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PI3 = interp1(tu, SimOut.u(iu),  tGrid);

%% PI: I = 0.1
p_val = 3.6944;
i_val = 0.1;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PI4 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PI4  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PI4 = interp1(tu, SimOut.u(iu),  tGrid);


%% pid controller

%% PID: D = 0
p_val = 3.6944;
i_val = 0.0522;
d_val = 0;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PID1 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PID1  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PID1 = interp1(tu, SimOut.u(iu),  tGrid);

%% PID: D = 10
p_val = 3.6944;
i_val = 0.0522;
d_val = 10;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PID2 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PID2  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PID2 = interp1(tu, SimOut.u(iu),  tGrid);

%% PID: D = 25
p_val = 3.6944;
i_val = 0.0522;
d_val = 25;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PID3 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PID3  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PID3 = interp1(tu, SimOut.u(iu),  tGrid);

%% PID: D = 50 (lecture values)
p_val = 3.6944;
i_val = 0.0522;
d_val = 50;
SimOut = sim('plant_pid', Simulation_Time);
[tu, iu] = unique(SimOut.time, 'last');
pkp_PID4 = interp1(tu, SimOut.pkp(iu), tGrid);
fg_PID4  = interp1(tu, SimOut.fg(iu),  tGrid);
fuel_PID4 = interp1(tu, SimOut.u(iu),  tGrid);


%% save simulations results

if ~isfolder(fullfile(here, "results"))
    mkdir(fullfile(here, "results"));
end
save(fullfile(here, "results", "pid_manual.mat"), "tGrid", "pkp_*", "fg_*", "fuel_*");

run(fullfile(here, "ex3_pid_manual_plots.m"))