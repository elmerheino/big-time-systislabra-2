%% Paths
here = fileparts(mfilename('fullpath'));
if isempty(here), here = pwd; end
addpath(fullfile(here, "..", "common"), fullfile(here, "..", "models"));

%% Parameters and initial values

T1 = 30.0; % time constant of the steam production in the boiler [s]
Ts = 15.0; % storage capacity of the boiler [kg/bar]

% Conversion factors:
k0 = 1.0;     % conversion factor from the fuel injection to the steam production
k1 = 2.0;     % flow resistance from the boiler to the steam stock [kg/(s*bar)]
k2 = 1/30;    % storage capacity of the steam stock [kg/bar]
k3 = 0.4;     % flow resistance to the turbine [kg/(s*bar)]
k4 = 1/300;   % storage capacity of the counter pressure stock [kg/bar]
k5 = 0.6;     % flow resistance into the steam battery [kg/(s*bar)]
k6 = 0.6;     % flow resistance out of the steam battery [kg/(s*bar)]

% Steam battery:
h1 = 8.3;
h2 = 21.0;
pcp = 13.0;
k_in = 25.5;
k_out = 210.0;

% Equilibrium values:
u_0    = 35.7;      % fuel injection [kg/s]
fp_0   = 35.7;      % steam generation in the boiler [kg/s]
pk_0   = 91.0;      % pressure of the boiler [bar]
pkp_0  = 89.25;     % pressure of the high pressure stock [bar]
fin_0  = 0.0;
fout_0 = 0.0;
pa_0   = 10.0;
ma_0   = 150000.0;
fkul_0 = 35.7;
pvp_0  = 3.0;

% Fuel injection: no step
u_0_1    = u_0;
u_0_time = 500;

% Valve setting (plant worker opens the valve at z1_time)
z1_0    = 1;
z1_time = 200;

open_valve = true;  % true: valve opening as in ex. 2, false: no valve step
flow_to_add = 3;
if open_valve
    fg_eq = k3*z1_0*pkp_0;
    z1_1  = (fg_eq + flow_to_add)/(k3*(pkp_0 + flow_to_add));
else
    z1_1  = z1_0;
end

x_eq = [fp_0; pk_0; pkp_0];

%% linearized ssystem: xdot = A x + B u
D = sqrt(pk_0^2 - pkp_0^2);     % requires pk_0 > pkp_0

A = [ -1/T1,              0,                         0;
       1/Ts,   -k1*pk_0/(Ts*D),     k1*pkp_0/(Ts*D);
       0,       k1*k2*pk_0/D,      -k1*k2*pkp_0/D ];

B = [ k0/T1; 0; 0 ];
n = size(A,1);

Co = ctrb(A,B);
fprintf('Controllability rank = %d (need %d)\n', rank(Co), n);

%% LQR design for each weighting candidate

% bryson's rule first, then trying other options from there
xmax = [2; 1; 1];     % fp [kg/s], pk [bar], pkp [bar] (adjust)
umax = 5;             % fuel injection deviation [kg/s] (adjust)
Q_base = diag(1./xmax.^2);
R_base = 1/umax^2;

labels = ["Bryson", "$10\,Q$", "$0.1\,Q$", "$10\,R$", "$0.1\,R$"];
qScale = [1,  10,  0.1, 1,  1  ];
rScale = [1,  1,   1,   10, 0.1];
nC = numel(labels);

Kall  = zeros(nC, n);
poles = zeros(n, nC);
for i = 1:nC
    Q = qScale(i) * Q_base;
    R = rScale(i) * R_base;
    [K_i, ~, ~] = lqr(A, B, Q, R);     % solves the algebraic Riccati equation
    Kall(i,:)  = K_i;
    poles(:,i) = eig(A - B*K_i);

    fprintf('\n--- %s ---\n', labels(i));
    fprintf('K = [%s]\n', num2str(K_i, '%10.4f'));
    fprintf('Closed-loop poles:\n'); disp(poles(:,i))
    fprintf('All stable: %d\n', all(real(poles(:,i)) < 0));
end


Simulation_Time = 1500;

tGrid = (0:0.5:Simulation_Time).';
nT = numel(tGrid);

pk_all  = zeros(nT, nC);
pkp_all = zeros(nT, nC);
fp_all  = zeros(nT, nC);
fg_all  = zeros(nT, nC);
u_all   = zeros(nT, nC);

%% some simulatioms

for i = 1:nC
    K_best = Kall(i,:);      % gain used by the Matrix Gain block in the model

    SimOut = sim('plant_state_feedback', Simulation_Time);
    [tu, iu] = unique(SimOut.time, 'last');

    pk_all(:,i)  = interp1(tu, SimOut.pk(iu),  tGrid);
    pkp_all(:,i) = interp1(tu, SimOut.pkp(iu), tGrid);
    fp_all(:,i)  = interp1(tu, SimOut.fp(iu),  tGrid);
    fg_all(:,i)  = interp1(tu, SimOut.fg(iu),  tGrid);
    u_all(:,i)   = interp1(tu, SimOut.u(iu),   tGrid);
end

%% Save results

if ~isfolder(fullfile(here, "results"))
    mkdir(fullfile(here, "results"));
end
save(fullfile(here, "results", "state_feedback.mat"), "tGrid", "labels", "Kall", "poles", ...
     "pk_all", "pkp_all", "fp_all", "fg_all", "u_all");

%% Plots

plot_latex(tGrid, pkp_all, ...
    fullfile(here, "figs", "lqr_pkp_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$", ...
    Legend=labels);

plot_latex(tGrid, fg_all, ...
    fullfile(here, "figs", "lqr_fg_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]", ...
    Legend=labels);

plot_latex(tGrid, u_all, ...
    fullfile(here, "figs", "lqr_u_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="Fuel injection $u$ [kg/s]", ...
    Legend=labels);



plot_latex(tGrid, pkp_all, ...
    fullfile(here, "figs", "lqr_pkp_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$", ...
    Legend=labels);

plot_latex(tGrid, fg_all, ...
    fullfile(here, "figs", "lqr_fg_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]", ...
    Legend=labels);

plot_latex(tGrid, u_all, ...
    fullfile(here, "figs", "lqr_u_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="Fuel injection $u$ [kg/s]", ...
    Legend=labels);