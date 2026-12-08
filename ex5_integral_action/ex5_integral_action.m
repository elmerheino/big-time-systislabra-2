% ==================================================
% MS-E2133 - Systems analysis laboratory II
% Matlab-script: Simulation and control of a thermal power plant
% ==================================================
%
% Ex. 5: state feedback WITH INTEGRAL ACTION (LQR) for the upper section.
%
% Extended state:   xt = [fp; pk; pkp; xi],   xi' = e = r - y = pkp_0 - pkp
% Control law:      u  = u_0 - K_tilde*(xt - xt_eq),   K_tilde = [K ki]
%
% This file designs the gains, RUNS the nonlinear model for each weighting
% choice, saves the results and makes the plots (styled by plot_latex.m).
% The model (models/plant_state_feedback_int.slx) reads the 1x4 gain from the workspace variable
% K_tilde (K_best is set to the same value, see the simulation loop).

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
pk_0   = 91.0;      % pressure of the boiler [bar] (rounded, made exact below)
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

% Equilibrium flow through the turbine
fg_eq = k3*z1_0*pkp_0;                    % = 35.7 kg/s

open_valve = true;  % true: valve opening as in ex. 2, false: no valve step
flow_to_add = 3;
if open_valve
    % Flow into the turbine is k3*z1*pkp. At the moment the valve opens pkp is
    % still pkp_0, so adding flow_to_add kg/s needs  z1_1 = (fg + 3)/(k3*pkp_0).
    z1_1 = (fg_eq + flow_to_add)/(k3*pkp_0);
else
    z1_1 = z1_0;
end

%% Equilibrium state
% The assignment gives pk_0 = 91.0, which is rounded: with fg = 35.7 the exact
% equilibrium is pk = sqrt(pkp^2 + (fg/k1)^2) = 91.0175. Use the exact value so
% that the plant is exactly at rest before the disturbance (and the integral
% state stays at 0). To go back to the rounded value, delete the pk_0 line.
D    = fg_eq/k1;                          % sqrt(pk_0^2 - pkp_0^2) at equilibrium
pk_0 = sqrt(pkp_0^2 + D^2);
x_eq = [fp_0; pk_0; pkp_0];

%% Linearized upper section: dxdot = A dx + B du   (design only)
% State dx = [fp; pk; pkp] (deviations), input du = fuel injection deviation.
% NOTE: fg = k3*z1*pkp depends on pkp, which gives the extra -k2*k3*z1_0 term
% in the (3,3) element of A.
A = [ -1/T1,              0,                         0;
       1/Ts,   -k1*pk_0/(Ts*D),     k1*pkp_0/(Ts*D);
       0,       k1*k2*pk_0/D,      -k1*k2*pkp_0/D - k2*k3*z1_0 ];

B = [ k0/T1; 0; 0 ];
C = [ 0 0 1 ];                            % output y = pkp
n = size(A,1);

Co = ctrb(A,B);
fprintf('Controllability rank of (A,B)     = %d (need %d)\n', rank(Co), n);

%% Augmented system with the integral of the error (ex. 5)
% xi' = e = r - C*x, with r = pkp_0  ->  in deviations xi' = -C*dx
At = [ A,  zeros(n,1);
      -C,  0          ];
Bt = [ B; 0 ];
nt = n + 1;

Cot = ctrb(At,Bt);
fprintf('Controllability rank of (At,Bt)   = %d (need %d)\n', rank(Cot), nt);

%% LQR design for each weighting candidate

% Starting point: Bryson's rule, 1/(max acceptable deviation)^2
% The last entry is the weight of the integral state xi [bar*s]. It sets the
% integral gain directly: |ki| = sqrt(Q(4,4)/R).
xmax = [2; 1; 1; 20];  % fp [kg/s], pk [bar], pkp [bar], xi [bar*s] (adjust)
umax = 5;              % fuel injection deviation [kg/s] (adjust)
Q_base = diag(1./xmax.^2);
R_base = 1/umax^2;

labels = ["Bryson", "$10\,Q$", "$0.1\,Q$", "$10\,R$", "$0.1\,R$"];
qScale = [1,  10,  0.1, 1,  1  ];
rScale = [1,  1,   1,   10, 0.1];
nC = numel(labels);

Kall  = zeros(nC, nt);
poles = zeros(nt, nC);
for i = 1:nC
    Q = qScale(i) * Q_base;
    R = rScale(i) * R_base;
    [K_i, ~, ~] = lqr(At, Bt, Q, R);   % solves the algebraic Riccati equation
    Kall(i,:)  = K_i;
    poles(:,i) = eig(At - Bt*K_i);

    fprintf('\n--- %s ---\n', labels(i));
    fprintf('diag(Q) = [%s],  R = %.4f\n', num2str(diag(Q)', '%10.4f'), R);
    fprintf('K~ = [K ki] = [%s]\n', num2str(K_i, '%10.4f'));
    fprintf('ki = %.4f  (check: -sqrt(Q44/R) = %.4f)\n', K_i(end), -sqrt(Q(end,end)/R));
    fprintf('Closed-loop poles:\n'); disp(poles(:,i))
    fprintf('All stable: %d\n', all(real(poles(:,i)) < 0));
end

%% Common settings for all runs

Simulation_Time = 1500;

% Every run has its own (variable-step) time vector, so each result is
% resampled onto this common grid. This lets us plot several runs in one figure.
tGrid = (0:0.5:Simulation_Time).';
nT = numel(tGrid);

pk_all  = zeros(nT, nC);
pkp_all = zeros(nT, nC);
fp_all  = zeros(nT, nC);
fg_all  = zeros(nT, nC);
u_all   = zeros(nT, nC);

%% ===== STUDY: state feedback with integral action, one simulation per weighting =====

for i = 1:nC
    K_tilde = Kall(i,:);      % 1x4 gain [K ki] used by the Matrix Gain block in the model
    K_best  = K_tilde;        % models/plant_state_feedback_int.slx names the gain parameter K_best

    SimOut = sim('plant_state_feedback_int', Simulation_Time);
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
save(fullfile(here, "results", "state_feedback_int.mat"), "tGrid", "labels", "Kall", "poles", ...
     "pk_all", "pkp_all", "fp_all", "fg_all", "u_all");

%% Plots (same style as ex3, reads the results saved above)

if ~isfolder(fullfile(here, "figs"))
    mkdir(fullfile(here, "figs"));
end

% Legend settings: upper right corner, small font
% (use "southeast" if the legend ever covers a curve)
legLoc   = "northeast";
legFs45  = 6;     % legend font size [pt] for the 0.45\linewidth figures
legFs95  = 7;     % legend font size [pt] for the 0.95\linewidth figures

plot_latex(tGrid, pkp_all, ...
    fullfile(here, "figs", "lqr_pkp_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$", ...
    Legend=labels, LegendLocation=legLoc, LegendFontSize=legFs45);

plot_latex(tGrid, fg_all, ...
    fullfile(here, "figs", "lqr_fg_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]", ...
    Legend=labels, LegendLocation=legLoc, LegendFontSize=legFs45);

plot_latex(tGrid, u_all, ...
    fullfile(here, "figs", "lqr_u_45lw.pdf"), 0.45, ...
    XLabel="$t$ [s]", YLabel="Fuel injection $u$ [kg/s]", ...
    Legend=labels, LegendLocation=legLoc, LegendFontSize=legFs45);



plot_latex(tGrid, pkp_all, ...
    fullfile(here, "figs", "lqr_pkp_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="$p_{kp}$", ...
    Legend=labels, LegendLocation=legLoc, LegendFontSize=legFs95);

plot_latex(tGrid, fg_all, ...
    fullfile(here, "figs", "lqr_fg_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="Flow into turbine $f_{g}$ [kg/s]", ...
    Legend=labels, LegendLocation=legLoc, LegendFontSize=legFs95);

plot_latex(tGrid, u_all, ...
    fullfile(here, "figs", "lqr_u_95lw.pdf"), 0.95, ...
    XLabel="$t$ [s]", YLabel="Fuel injection $u$ [kg/s]", ...
    Legend=labels, LegendLocation=legLoc, LegendFontSize=legFs95);