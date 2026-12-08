function fig = plot_latex(x, y, savePath, width, opts)
%PLOT_LATEX  Make a LaTeX-ready, matplotlib-styled figure and save it in one call.
%
%   plot_latex(x, y)
%   plot_latex(x, y, savePath)
%   plot_latex(x, y, savePath, width)
%   plot_latex(x, y, savePath, width, Name=Value, ...)
%
%   x          Vector (e.g. time).
%   y          Vector, or matrix with one curve per column (plotted against x).
%   savePath   Output file, e.g. "figs/pkp.pdf". Folders are created if missing.
%              No extension -> ".pdf". Supported: pdf, eps (vector), png, jpg, tif.
%              Default: "figure.pdf".
%   width      Figure width as a multiple of \linewidth (0.5 = 0.5\linewidth).
%              Default: 0.5.
%
%   Name-value options
%   ------------------
%   XLabel, YLabel   LaTeX strings, e.g. "$t$ [s]", "$p_{kp}$"      (default "")
%   Legend           String array of curve names, e.g. ["a","b"]     (default none)
%   LegendLocation   e.g. "best", "northeast", "southeast", "eastoutside" (default "best")
%   LegendFontSize   Legend font size in pt; the legend box scales with it
%                    (default FontSize-1)
%   Title            Title (usually leave empty, use \caption)       (default "")
%   DocWidthCm       Your document's \linewidth in cm                (default 15.5)
%   Aspect           Height / width                                  (default 0.75)
%   FontSize         Font size in pt, match your document           (default 9)
%   LineWidth        Curve width in pt                               (default 1.2)
%   Grid             Show grid                                       (default true)
%   TickDir          "out" (matplotlib default) or "in"              (default "out")
%   XLim, YLim       Axis limits [min max]                           (default auto)
%   Close            Close figure after saving                       (default false)
%
%   fig = plot_latex(...) returns the figure handle.
%
%   Examples
%   --------
%   plot_latex(SimOut.time, SimOut.pkp, "figs/pkp.pdf", 0.5, ...
%              XLabel="$t$ [s]", YLabel="$p_{kp}$");
%
%   plot_latex(t, [a b], "figs/two.pdf", 0.75, Legend=["$a$","$b$"]);
%
%   LaTeX:  \includegraphics[width=0.5\linewidth]{figs/pkp.pdf}
%
%   Tip: find your \linewidth by putting \showthe\linewidth in the document.
%   Convert pt to cm with  cm = pt * 2.54 / 72.27.
%   Requires MATLAB R2020a or later (arguments block, exportgraphics).

arguments
    x {mustBeNumeric}
    y {mustBeNumeric}
    savePath (1,1) string = "figure.pdf"
    width (1,1) double {mustBePositive} = 0.5
    opts.XLabel (1,1) string = ""
    opts.YLabel (1,1) string = ""
    opts.Title (1,1) string = ""
    opts.Legend (1,:) string = string.empty
    opts.LegendLocation (1,1) string = "best"
    opts.LegendFontSize (1,:) double = []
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

%% Data shape: one curve per column of y
x = double(x(:));
y = double(y);
if isvector(y)
    y = y(:);
elseif size(y,1) ~= numel(x) && size(y,2) == numel(x)
    y = y.';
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
for k = 1:size(y,2)
    plot(ax, x, y(:,k), 'Color', C(mod(k-1,size(C,1))+1,:), ...
         'LineWidth', opts.LineWidth);
end
hold(ax,'off');

set(ax, 'Color','w', ...
        'XColor',txt, 'YColor',txt, ...
        'Box','on', ...
        'TickDir',char(opts.TickDir), ...
        'LineWidth',0.8, ...
        'FontSize',fs, ...
        'TickLabelInterpreter','latex', ...
        'Layer','bottom');
if opts.Grid
    set(ax, 'XGrid','on', 'YGrid','on', ...
            'GridColor',gridc, 'GridAlpha',1, 'GridLineStyle','-');
end
if ~isempty(opts.XLim), xlim(ax, opts.XLim); end
if ~isempty(opts.YLim), ylim(ax, opts.YLim); end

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
    if isempty(opts.LegendFontSize)
        lfs = fs-1;
    else
        lfs = opts.LegendFontSize(1);
    end
    lg = legend(ax, cellstr(opts.Legend), 'Interpreter','latex', ...
                'FontSize',lfs, 'Location',char(opts.LegendLocation));
    set(lg, 'TextColor',txt, 'Color','w', 'EdgeColor',[0.8 0.8 0.8], ...
            'ItemTokenSize',[12 8]*lfs/(fs-1));   % short line sample, scales with legend font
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
    clear fig
end
end