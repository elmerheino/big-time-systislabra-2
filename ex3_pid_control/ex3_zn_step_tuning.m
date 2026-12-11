here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
addpath(fullfile(here, "..", "common"), fullfile(here, "..", "models"));
figDir = fullfile(here, "figs", "zn_tuning");

%% param.m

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

%% simulation

Simulation_Time = 2500;

in = Simulink.SimulationInput('plant_pid');
tGrid = (0:0.5:Simulation_Time).';

%% 1. Step response test (open loop, valve untouched)

z1_0 = 1;
z1_1 = z1_0;
z1_time = 600;

du = 3;
u_0_1 = u_0 + du;
u_0_time = 500;

p_val = 0;
i_val = 0;
d_val = 0;

SimOut = sim(in);
[tu, iu] = unique(SimOut.time, 'last');
pkp_step = interp1(tu, SimOut.pkp(iu), tGrid);

%% 2.-3. Maximum derivative and tangent

after = tGrid >= u_0_time;
t = tGrid(after) - u_0_time;
y0 = pkp_step(find(after, 1));
y = (pkp_step(after) - y0) / du;

dydt = gradient(y, t);
[slope, j] = max(dydt);

% intercepts
tau = t(j) - y(j)/slope;
a = slope * tau; 

% set the units right
tTan = u_0_time + [0; t(j) + 60];
pTan = y0 + du*slope*(tTan - u_0_time - tau);

zoom = tGrid >= u_0_time - 20 & tGrid <= u_0_time + 300;
fig = plot_latex(tGrid(zoom), pkp_step(zoom), fullfile(figDir, "step_response_60lw.pdf"), 0.6, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$");
ax = findobj(fig, 'Type', 'axes');
hold(ax, 'on');
plot(ax, tTan, pTan, '--', 'LineWidth', 1.2, 'Color', [255 127 14]/255);
plot(ax, u_0_time + t(j), pkp_step(find(after, 1) + j - 1), 'ko', ...
    'MarkerSize', 4, 'MarkerFaceColor', 'k');

plot(ax, u_0_time + [0 tau], [y0 y0], 'k-');                 % tau
plot(ax, u_0_time + [0 0], [y0 - du*a, y0], 'k-');           % a*du

text(ax, u_0_time + tau/2, y0, "$\tau$", 'Interpreter', 'latex', ...
    'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'center');
text(ax, u_0_time - 3, y0 - du*a/2, "$a\,\Delta u$", 'Interpreter', 'latex', ...
    'HorizontalAlignment', 'right');
legend(ax, ["$p_{kp}$" "Steepest tangent"], 'Interpreter', 'latex', 'Location', 'southeast');
ylim(ax, [y0 - du*a - 0.5, max(pkp_step(zoom)) + 0.5]);
hold(ax, 'off');
exportgraphics(fig, fullfile(figDir, "step_response_60lw.pdf"), 'ContentType', 'vector');

%% 4. the controller parameters we get from the table

name = ["P"; "PI"; "PID"];
kp = [1/a; 0.9/a; 1.2/a];
Ti = [Inf; tau/0.3; tau/0.5];
Td = [0; 0; 0.5*tau];
ki = kp ./ Ti;
kd = kp .* Td;

fprintf('maximum derivative = %.5g at t = %.1f \n', slope, t(j));
fprintf('a = %.5g,  tau = %.5g s\n\n', a, tau);
disp(table(name, kp, Ti, Td, ki, kd));
