function [fig, zn] = plot_latex_zn(x, y, savePath, width, opts)
%PLOT_LATEX_ZN  Ziegler-Nichols step-response analysis in a LaTeX-ready figure.
%
%   Finds the steepest tangent of a step response, computes its intercepts with
%   the time axis and the y axis, and plots everything in the same
%   matplotlib-like style as PLOT_LATEX. Also returns the ZN (reaction curve)
%   PID settings.
%
%   plot_latex_zn(x, y)
%   plot_latex_zn(x, y, savePath)
%   plot_latex_zn(x, y, savePath, width)
%   [fig, zn] = plot_latex_zn(x, y, savePath, width, Name=Value, ...)
%
%   x          Time vector.
%   y          Step response (vector, same length as x).
%   savePath   Output file, e.g. "figs/zn.pdf". Folders are created if missing.
%              No extension -> ".pdf". Supported: pdf, eps (vector), png, jpg, tif.
%              Default: "figure.pdf".
%   width      Figure width as a multiple of \linewidth.  Default: 0.5.
%
%   Ziegler-Nichols options
%   -----------------------
%   StepTime   Time at which the input step is applied                (default 0)
%   StepSize   Input step amplitude, used for the plant gain K        (default 1)
%   Y0         Initial value of the response       (default: y at StepTime)
%   YFinal     Final (steady-state) value     (default: mean of last 5 % of y)
%   Window     Length of the sliding window used to estimate the slope, as a
%              fraction of the time span after StepTime. The slope at each
%              sample is a least-squares line fit over this window, so noise
%              spikes and near-duplicate time stamps cannot create a bogus
%              "steepest point". Increase for noisy data, decrease for
%              clean, finely sampled data.                           (default 0.01)
%   Smooth     Optional extra moving-mean window in samples applied to y
%              before the slope is estimated.                         (default 1)
%   Annotate   Draw the L, T and a segments with labels               (default true)
%
%   Plot options (same as plot_latex)
%   ---------------------------------
%   XLabel, YLabel   LaTeX strings, e.g. "$t$ [s]", "$y$"            (default "")
%   Legend           Names for [response, tangent], e.g. ["$y$","tangent"]
%   Title            Title (usually leave empty, use \caption)       (default "")
%   DocWidthCm       Your document's \linewidth in cm                (default 15.5)
%   Aspect           Height / width                                  (default 0.75)
%   FontSize         Font size in pt, match your document           (default 9)
%   LineWidth        Curve width in pt                               (default 1.2)
%   Grid             Show grid                                       (default true)
%   TickDir          "out" (matplotlib default) or "in"              (default "out")
%   XLim, YLim       Axis limits [min max]    (default: x range / data + tangent)
%   Close            Close figure after saving                       (default false)
%
%   Output zn (struct)
%   ------------------
%   All times are relative to StepTime unless noted.
%     Slope        Maximum slope dy/dt (signed)
%     tInflection  Absolute time of the steepest point
%     yInflection  Value of y at the steepest point
%     xIntercept   Absolute time where the tangent crosses y = Y0   (= StepTime + L)
%     yIntercept   Value where the tangent crosses t = StepTime     (= Y0 - Slope*L)
%     tFinal       Absolute time where the tangent reaches YFinal   (= StepTime + L + T)
%     L            Apparent dead time  (x-axis intercept)
%     T            Time constant       (tangent from y = Y0 to y = YFinal)
%     a            |y-axis intercept| = |Slope|*L = K*L/T for a unit step
%     K            Plant gain (YFinal - Y0)/StepSize
%     Y0, YFinal   Values used
%     P, PI, PID   Structs with Kp, Ti, Td (and Ki, Kd) from the ZN table
%
%   Ziegler-Nichols reaction-curve table (K, L, T as above):
%                 Kp            Ti      Td
%       P         T/(K L)        -       -
%       PI        0.9 T/(K L)    L/0.3   -
%       PID       1.2 T/(K L)    2 L     0.5 L
%
%   If called with fewer than two outputs the results are also printed.
%
%   Example
%   -------
%   plot_latex_zn(out.time, out.y, "figs/zn.pdf", 0.6, ...
%                 XLabel="$t$ [s]", YLabel="$y$");
%
%   [fig, zn] = plot_latex_zn(t, y, "figs/zn.pdf", StepTime=1, StepSize=2);
%   Kp = zn.PID.Kp;  Ti = zn.PID.Ti;  Td = zn.PID.Td;
%
%   Notes
%   -----
%   - The method assumes a monotone, S-shaped response (no overshoot).
%   - Duplicate time stamps (typical for variable-step Simulink output) are
%     removed automatically, and the slope is a windowed fit (see Window).
%   - zn.Window holds the window length actually used, in time units.
%   - Requires MATLAB R2020a or later (arguments block, exportgraphics).

arguments
    x {mustBeNumeric, mustBeVector}
    y {mustBeNumeric, mustBeVector}
    savePath (1,1) string = "figure.pdf"
    width (1,1) double {mustBePositive} = 0.5
    opts.StepTime (1,1) double = 0
    opts.StepSize (1,1) double {mustBeNonzero} = 1
    opts.Y0 (1,1) double = NaN
    opts.YFinal (1,1) double = NaN
    opts.Smooth (1,1) double {mustBeInteger, mustBePositive} = 1
    opts.Window (1,1) double {mustBePositive, mustBeLessThan(opts.Window, 1)} = 0.01
    opts.Annotate (1,1) logical = true
    opts.XLabel (1,1) string = ""
    opts.YLabel (1,1) string = ""
    opts.Title (1,1) string = ""
    opts.Legend (1,:) string = string.empty
    opts.DocWidthCm (1,1) double {mustBePositive} = 15.5
    opts.Aspect (1,1) double {mustBePositive} = 0.75
    opts.FontSize (1,1) double {mustBePositive} = 9
    opts.LineWidth (1,1) double {mustBePositive} = 1.2
    opts.Grid (1,1) logical = true
    opts.TickDir (1,1) string {mustBeMember(opts.TickDir, ["in","out"])} = "out"
    opts.XLim (1,:) double = []
    opts.YLim (1,:) double = []
    opts.Close (1,1) logical = false
end

%% Data clean-up
x = double(x(:));
y = double(y(:));
if numel(x) ~= numel(y)
    error('plot_latex_zn:size', 'x and y must have the same number of elements.');
end
ok = isfinite(x) & isfinite(y);
x = x(ok);  y = y(ok);
[x, iu] = unique(x, 'last');          % sorted, no duplicate time stamps
y = y(iu);
n = numel(x);
if n < 3
    error('plot_latex_zn:tooShort', 'Need at least 3 valid samples.');
end

%% Ziegler-Nichols analysis
t0 = opts.StepTime;

ys = y;
if opts.Smooth > 1
    ys = movmean(y, opts.Smooth);
end

idx = find(x >= t0);                  % only search after the step is applied
if numel(idx) < 3
    error('plot_latex_zn:StepTime', 'Fewer than 3 samples at or after StepTime.');
end

y0 = opts.Y0;
if isnan(y0), y0 = ys(idx(1)); end

yF = opts.YFinal;
if isnan(yF)
    k  = max(1, ceil(0.05*n));
    yF = mean(y(end-k+1:end));
end

dy = yF - y0;
if dy == 0
    error('plot_latex_zn:flat', 'Final value equals initial value; no step response found.');
end
sgn = sign(dy);                       % +1 rising response, -1 falling

% Local least-squares slope over a sliding time window (robust against noise
% and near-duplicate time stamps; works for non-uniform sampling).
w   = opts.Window * (x(end) - t0);    % window length in time units
sp  = x(end) - x(1);
xc  = (x - x(1)) / sp;                % centred/scaled for numerical accuracy
yc  = ys - ys(idx(1));
ii  = (1:n)';
lo  = ceil( interp1(x, ii, x - w/2, 'linear', 1));   % first sample in window
hi  = floor(interp1(x, ii, x + w/2, 'linear', n));   % last sample in window
few = (hi - lo) < 2;                  % always use at least 3 samples
lo(few) = max(1, ii(few) - 1);
hi(few) = min(n, ii(few) + 1);
cs  = @(v) [0; cumsum(v)];            % prefix sums -> O(n) window sums
Sx = cs(xc);  Sy = cs(yc);  Sxy = cs(xc.*yc);  Sxx = cs(xc.^2);
N   = hi - lo + 1;
sx  = Sx(hi+1)  - Sx(lo);
sy  = Sy(hi+1)  - Sy(lo);
sxy = Sxy(hi+1) - Sxy(lo);
sxx = Sxx(hi+1) - Sxx(lo);
dydx = (N.*sxy - sx.*sy) ./ (N.*sxx - sx.^2) / sp;   % dy/dt at every sample

[~, j] = max(sgn * dydx(idx));        % steepest slope in the direction of the step
iS = idx(j);
tS = x(iS);
yS = ys(iS);
m  = dydx(iS);
if sgn*m <= 0
    error('plot_latex_zn:noSlope', 'Could not find a slope in the direction of the step.');
end

tL = tS - (yS - y0)/m;                % tangent crosses y = Y0 (time axis)
L  = tL - t0;                         % apparent dead time
yI = y0 - m*L;                        % tangent crosses t = StepTime (y axis)
T  = dy/m;                            % time constant
tF = tL + T;                          % tangent reaches the final value
a  = abs(m)*L;                        % |y-axis intercept|, relative to Y0
K  = dy/opts.StepSize;                % plant gain

if L <= 0
    warning('plot_latex_zn:negativeL', ...
        ['Dead time L = %.4g <= 0: the tangent crosses the time axis before the ' ...
         'step. Check StepTime / Y0; the ZN gains are not valid.'], L);
end

zn = struct('Slope',m, 'tInflection',tS, 'yInflection',yS, ...
            'xIntercept',tL, 'yIntercept',yI, 'tFinal',tF, ...
            'L',L, 'T',T, 'a',a, 'K',K, 'Y0',y0, 'YFinal',yF, 'Window',w);
zn.P   = zn_gains(T/(K*L),       Inf,   0);
zn.PI  = zn_gains(0.9*T/(K*L),   L/0.3, 0);
zn.PID = zn_gains(1.2*T/(K*L),   2*L,   0.5*L);

if nargout < 2
    fprintf('Ziegler-Nichols step response\n');
    fprintf('  max slope  = %.6g  at t = %.6g, y = %.6g\n', m, tS, yS);
    fprintf('  x-intercept: t = %.6g   (L = %.6g)\n', tL, L);
    fprintf('  y-intercept: y = %.6g   (a = %.6g)\n', yI, a);
    fprintf('  T = %.6g,  K = %.6g\n', T, K);
    fprintf('  P   : Kp = %.6g\n', zn.P.Kp);
    fprintf('  PI  : Kp = %.6g, Ti = %.6g\n', zn.PI.Kp, zn.PI.Ti);
    fprintf('  PID : Kp = %.6g, Ti = %.6g, Td = %.6g\n', ...
            zn.PID.Kp, zn.PID.Ti, zn.PID.Td);
end

%% Style (matplotlib-like)
fs    = opts.FontSize;
txt   = [0 0 0];
gridc = [176 176 176]/255;                 % matplotlib grid gray
C = [ 31 119 180;                          % matplotlib tab10 colour cycle
     255 127  14;
      44 160  44;
     214  39  40;
     148 103 189;
     140  86  75;
     227 119 194;
     127 127 127;
     188 189  34;
      23 190 207] / 255;
guide = [0.25 0.25 0.25];

%% Figure at exactly width * \linewidth
figW = width * opts.DocWidthCm;
figH = opts.Aspect * figW;

fig = figure('Units','centimeters', ...
             'Position',[5 5 figW figH], ...
             'PaperUnits','centimeters', ...
             'PaperSize',[figW figH], ...
             'Color','w');
try, theme(fig,'light'); end %#ok<TRYNC>  % R2025a+: force light theme

tl = tiledlayout(fig,1,1,'Padding','tight','TileSpacing','tight');
ax = nexttile(tl);
hold(ax,'on');

set(ax, 'Color','w', ...
        'XColor',txt, 'YColor',txt, ...
        'Box','on', ...
        'TickDir',char(opts.TickDir), ...
        'LineWidth',0.8, ...
        'FontSize',fs, ...
        'TickLabelInterpreter','latex', ...
        'Layer','bottom');

% Axis limits first, so annotations can be placed relative to them
if isempty(opts.XLim)
    xl = [min(x(1), t0), x(end)];
else
    xl = opts.XLim;
end
if isempty(opts.YLim)
    lo  = min([y; yI; y0]);
    hi  = max([y; yI; yF]);
    pad = 0.05*(hi - lo);
    yl  = [lo - pad, hi + pad];
else
    yl = opts.YLim;
end
xlim(ax, xl);  ylim(ax, yl);
dx = 0.015*diff(xl);

% Response and tangent
hD = plot(ax, x, y, 'Color', C(1,:), 'LineWidth', opts.LineWidth);
% Tangent drawn across the full axes width (clipped by the y-limits), so it is
% visible through the steepest point regardless of where it meets y = YFinal.
tt = xl;
hT = plot(ax, tt, yS + m*(tt - tS), '--', 'Color', C(2,:), 'LineWidth', opts.LineWidth);

% Reference level at the final value
plot(ax, xl, [yF yF], ':', 'Color', guide, 'LineWidth', 0.8);

% L, T and a segments
if opts.Annotate
    if sgn > 0, vaL = 'top';    vaT = 'bottom';
    else,       vaL = 'bottom'; vaT = 'top';
    end
    lbl = {'Interpreter','latex', 'FontSize',fs, 'Color',txt};

    plot(ax, [t0 t0], [y0 yI], '-', 'Color', guide, 'LineWidth', 0.8);       % a
    text(ax, t0 + dx, (y0 + yI)/2, '$a$', lbl{:}, ...
         'HorizontalAlignment','left', 'VerticalAlignment','middle');

    plot(ax, [t0 tL], [y0 y0], '-', 'Color', guide, 'LineWidth', 0.8);       % L
    text(ax, (t0 + tL)/2, y0, '$L$', lbl{:}, ...
         'HorizontalAlignment','center', 'VerticalAlignment',vaL);

    if tF <= xl(2) && T > 0.02*diff(xl)      % T (skipped if too short to show)
        plot(ax, [tL tF], [yF yF], '-', 'Color', guide, 'LineWidth', 0.8);
        text(ax, (tL + tF)/2, yF, '$T$', lbl{:}, ...
             'HorizontalAlignment','center', 'VerticalAlignment',vaT);
    end
end

% Points: steepest point (filled), intercepts (open)
plot(ax, tS, yS, 'o', 'MarkerSize',4, 'MarkerFaceColor','k', ...
     'MarkerEdgeColor','k', 'Clipping','off');
plot(ax, [tL t0], [y0 yI], 'o', 'MarkerSize',4, 'MarkerFaceColor','w', ...
     'MarkerEdgeColor','k', 'Clipping','off');

hold(ax,'off');

if opts.Grid
    set(ax, 'XGrid','on', 'YGrid','on', ...
            'GridColor',gridc, 'GridAlpha',1, 'GridLineStyle','-');
end

if opts.XLabel ~= ""
    xlabel(ax, opts.XLabel, 'Interpreter','latex', 'FontSize',fs, 'Color',txt);
end
if opts.YLabel ~= ""
    ylabel(ax, opts.YLabel, 'Interpreter','latex', 'FontSize',fs, 'Color',txt);
end
if opts.Title ~= ""
    title(ax, opts.Title, 'Interpreter','latex', 'FontSize',fs, 'Color',txt);
end
if ~isempty(opts.Legend)
    hh = [hD hT];
    nl = min(numel(opts.Legend), numel(hh));
    lg = legend(ax, hh(1:nl), cellstr(opts.Legend(1:nl)), 'Interpreter','latex', ...
                'FontSize',fs-1, 'Location','best');
    set(lg, 'TextColor',txt, 'Color','w', 'EdgeColor',[0.8 0.8 0.8]);
end

%% Save
[folder, name, ext] = fileparts(savePath);
if ext == "", ext = ".pdf"; end
if folder ~= "" && ~isfolder(folder)
    mkdir(folder);
end
outFile = fullfile(folder, name + ext);

switch lower(ext)
    case {".pdf", ".eps"}
        exportgraphics(fig, outFile, 'ContentType','vector', 'BackgroundColor','white');
    otherwise
        exportgraphics(fig, outFile, 'Resolution',300, 'BackgroundColor','white');
end

if opts.Close
    close(fig);
end
if nargout == 0
    clear fig zn
end
end

function g = zn_gains(Kp, Ti, Td)
%ZN_GAINS  Pack controller settings (parallel gains Ki, Kd derived from Kp, Ti, Td).
g = struct('Kp',Kp, 'Ti',Ti, 'Td',Td, 'Ki',Kp/Ti, 'Kd',Kp*Td);
end