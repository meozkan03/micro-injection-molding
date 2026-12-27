function microInjectionApp()
%MICROINJECTIONAPP  Geometric scaling in (micro-)injection molding, ME455 project 1.3.
%
%   Type  microInjectionApp  in the MATLAB Command Window. Needs R2020b or newer, no toolboxes.
%   All .m files of this folder must stay together.
%
%   Cavity A is conventional. Cavity B is made from A with a scale factor.
%   Physics : cavityModel.m, gatePressure.m, slabTemperature.m, scaleCavity.m
%   Data    : ppData.m (polypropylene, values from the lecture notes)

findModelFiles();                    % the app also works when another folder is open in MATLAB
base = ppData();
A = []; B = [];                      % results of the two cavities
playing = false;
frac = 0.6;                          % animation position, 0..1 (0.6 = end of filling)
NX = 300;  NZ = 60;                  % pixels of the temperature pictures
colA = [0.04 0.36 0.62];  colB = [0.78 0.26 0.04];
cmap = interp1(0:4, [27 42 107; 112 45 128; 212 62 58; 249 139 43; 255 230 130]/255, linspace(0,4,256));

%% ---------------- window ----------------
fig  = uifigure('Name', 'Micro-injection molding: effects of geometric scaling (ME455 1.3)', 'Position', [40 40 1400 800]);
main = uigridlayout(fig, [1 2]);
main.ColumnWidth = {290, '1x'};

% ---- inputs (left)
lg = uigridlayout(main, [23 2]);
place(lg, 1, 1);
lg.ColumnWidth = {'1x', 120};
lg.RowHeight   = [repmat({25}, 1, 21), {45}, {'1x'}];
lg.RowSpacing  = 5;

header(1, 'Demo case');
ddCase = uidropdown(lg, 'Items', {'1. Same melt speed', '2. Same filling time', '3. Case 2, hot mold', '4. Thin wall only'}, ...
    'ValueChangedFcn', @(src,~) loadCase(src.Value));
place(ddCase, 2, [1 2]);

header(3, 'Cavity A, conventional');
eH = field(4, 'Thickness h [mm]',   2,    [0.1 10]);
eW = field(5, 'Width W [mm]',       20,   [1 500]);
eL = field(6, 'Length L [mm]',      60,   [1 1000]);
eQ = field(7, 'Flow rate Q [cm^3/s]', 20, [0.001 1000]);
eTA = field(8, 'Mold temperature [C]', base.Tmold, [0 88]);

header(9, 'Cavity B, micro');
eS = field(10, 'Scale factor B/A',  0.1,  [0.01 1]);
label(11, 'What is scaled?');
ddShape = uidropdown(lg, 'Items', {'h, W and L', 'h only'}, 'ValueChangedFcn', @(~,~) recompute());
place(ddShape, 11, 2);
label(12, 'Kept the same');
ddRule = uidropdown(lg, 'Items', {'melt speed', 'filling time', 'flow rate'}, 'ValueChangedFcn', @(~,~) recompute());
place(ddRule, 12, 2);
eTB = field(13, 'Mold temperature [C]', base.Tmold, [0 88]);

header(14, 'Material (same in A and B)');
eM = field(15, 'Melt viscosity m [Pa.s^n]', base.m, [100 100000]);

header(16, 'Animation');
label(17, 'Clock');
ddClock = uidropdown(lg, 'Items', {'own clock', 'same real time'}, 'ValueChangedFcn', @(~,~) updateFrame());
place(ddClock, 17, 2);
cbDefect = uicheckbox(lg, 'Text', 'Show possible defects (sketch only)', 'Value', false, 'ValueChangedFcn', @(~,~) updateFrame());
place(cbDefect, 18, [1 2]);
btn = uibutton(lg, 'Text', 'Play', 'ButtonPushedFcn', @(~,~) onPlay());
place(btn, 19, [1 2]);
place(uilabel(lg, 'Text', 'Time (drag)'), 21, [1 2]);
sld = uislider(lg, 'Limits', [0 1], 'Value', frac, 'MajorTicks', [0 0.6 1], 'MinorTicks', [], 'MajorTickLabels', {'start', 'filling ends', 'cold'}, ...
    'ValueChangingFcn', @(~,e) onSlide(e.Value), 'ValueChangedFcn', @(src,~) onSlide(src.Value));
place(sld, 22, [1 2]);

% ---- tabs (right)
tabs = uitabgroup(main);
place(tabs, 1, 2);

% tab 1: the two temperature pictures, one above the other
tab1 = uitab(tabs, 'Title', 'Flow and temperature');
g1 = uigridlayout(tab1, [3 1]);
g1.RowHeight = {'1x', '1x', 45};
axA = uiaxes(g1);  place(axA, 1, 1);
axB = uiaxes(g1);  place(axB, 2, 1);
note = uilabel(g1, 'Text', '', 'WordWrap', 'on');
place(note, 3, 1);
PA = initPicture(axA);
PB = initPicture(axB);

% tab 2: indicators and graphs
tab2 = uitab(tabs, 'Title', 'Results and scaling');
g2 = uigridlayout(tab2, [2 2]);
tbl = uitable(g2, 'ColumnName', {'Quantity', 'A', 'B', 'B / A'}, 'RowName', {}, 'ColumnWidth', {235, 85, 85, 70});
place(tbl, 1, 1);
axR = uiaxes(g2);  place(axR, 1, 2);
axF = uiaxes(g2);  place(axF, 2, 1);
axP = uiaxes(g2);  place(axP, 2, 2);

% tab 3: equations, assumptions, references
tab3 = uitab(tabs, 'Title', 'Model and references');
g3 = uigridlayout(tab3, [1 1]);
place(uitextarea(g3, 'Editable', 'off', 'FontSize', 14, 'Value', modelText()), 1, 1);

recompute();

%% ---------------- nested functions (share the variables above) ----------------
    function label(row, txt)
        place(uilabel(lg, 'Text', txt), row, 1);
    end

    function header(row, txt)
        place(uilabel(lg, 'Text', txt, 'FontWeight', 'bold'), row, [1 2]);
    end

    function e = field(row, txt, val, lim)
        label(row, txt);
        e = uieditfield(lg, 'numeric', 'Value', val, 'Limits', lim, 'ValueChangedFcn', @(~,~) recompute());
        place(e, row, 2);
    end

    function loadCase(name)
        eH.Value = 2;  eW.Value = 20;  eL.Value = 60;  eQ.Value = 20;
        eTA.Value = base.Tmold;  eTB.Value = base.Tmold;  eM.Value = base.m;
        eS.Value = 0.1;  ddShape.Value = 'h, W and L';  ddRule.Value = 'filling time';
        switch name(1)
            case '1', ddRule.Value = 'melt speed';
            case '3', eTB.Value = 85;
            case '4', ddShape.Value = 'h only';  ddRule.Value = 'flow rate';
        end
        recompute();
    end

    function b = makeB(S)
        % cavity B for scale factor S, with the present settings
        pB = base;  pB.m = eM.Value;  pB.Tmold = eTB.Value;
        shape = 'all';    if strcmp(ddShape.Value, 'h only'), shape = 'thickness'; end
        rule  = 'flow';
        if strcmp(ddRule.Value, 'melt speed'),   rule = 'speed'; end
        if strcmp(ddRule.Value, 'filling time'), rule = 'time';  end
        [h, W, L, Q] = scaleCavity(eH.Value*1e-3, eW.Value*1e-3, eL.Value*1e-3, eQ.Value*1e-6, S, shape, rule);
        b = cavityModel(h, W, L, Q, pB);
    end

    function recompute()
        playing = false;
        pA = base;  pA.m = eM.Value;  pA.Tmold = eTA.Value;
        A = cavityModel(eH.Value*1e-3, eW.Value*1e-3, eL.Value*1e-3, eQ.Value*1e-6, pA);
        B = makeB(eS.Value);
        updateTable();
        updateGraphs();
        updateFrame();
    end

    function onSlide(v)
        playing = false;
        frac = v;
        updateFrame();
    end

    function onPlay()
        if playing, playing = false; return; end       % the button also pauses
        playing = true;
        if frac >= 1, frac = 0; end
        btn.Text = 'Pause';
        while playing && ishghandle(fig)
            frac = min(1, frac + 0.006);
            sld.Value = frac;
            updateFrame();
            drawnow;
            pause(0.02);
            if frac >= 1, playing = false; end
        end
        if ishghandle(fig), btn.Text = 'Play'; end
    end

    function updateFrame()
        [tA, tB] = clockTimes();
        lims = [min(A.p.Tmold, B.p.Tmold), base.Tmelt];
        drawPicture(axA, PA, A, tA, 'A, conventional', lims);
        drawPicture(axB, PB, B, tB, 'B, micro', lims);
        note.Text = ['Calculated: front position, temperature, frozen layer (white dashed line), pressure. ' ...
            'Not calculated: the real front is curved (fountain flow), here it is drawn straight. ' ...
            'Each picture has its own x and thickness scale.'];
    end

    function [tA, tB] = clockTimes()
        lastA = A.tEnd + A.tCool;  lastB = B.tEnd + B.tCool;
        if strcmp(ddClock.Value, 'same real time')      % one time for both, logarithmic
            t0 = 0.03*min(A.tEnd, B.tEnd);
            tA = t0*(max(lastA, lastB)/t0)^frac;
            if frac == 0, tA = 0; end
            tB = tA;
        else                                            % 0..0.6 filling, 0.6..1 cooling
            tA = min(frac/0.6, 1)*A.tEnd + max(0, frac-0.6)/0.4*A.tCool;
            tB = min(frac/0.6, 1)*B.tEnd + max(0, frac-0.6)/0.4*B.tCool;
        end
    end

    function H = initPicture(ax)
        H.img = image(ax, [0 1], [0 1], zeros(NZ, NX, 3));
        hold(ax, 'on');
        H.top = plot(ax, NaN, NaN, 'w--', 'LineWidth', 1.5);
        H.bot = plot(ax, NaN, NaN, 'w--', 'LineWidth', 1.5);
        H.front = plot(ax, NaN, NaN, '-', 'Color', [0 0 0], 'LineWidth', 2);
        H.msg = text(ax, 0, 0, '', 'Color', [1 1 1], 'FontWeight', 'bold', 'FontSize', 13, 'HorizontalAlignment', 'center');
        H.air = plot(ax, NaN, NaN, 'o', 'MarkerSize', 16, 'MarkerFaceColor', [1 1 1], 'MarkerEdgeColor', [0 0 0]);
        H.airTxt = text(ax, 0, 0, '', 'Color', [1 1 1], 'HorizontalAlignment', 'right');
        set(ax, 'YDir', 'normal', 'Color', [0.16 0.18 0.2], 'Box', 'on', 'FontSize', 12);
        colormap(ax, cmap);
        c = colorbar(ax);
        ylabel(c, 'Temperature (C)');
        xlabel(ax, 'Flow direction x (mm)');
        ylabel(ax, 'Thickness z (mm)');
    end

    function drawPicture(ax, H, r, t, name, lims)
        tf  = min(t, r.tEnd);
        xf  = min(r.L, r.v*tf);                          % front position
        x   = ((1:NX)-0.5)/NX*r.L;
        z   = ((1:NZ)'-0.5)/NZ*r.h;
        age = t - x/r.v;                                 % each place starts to cool when the front arrives
        age(x > xf) = -1;
        T = slabTemperature(z, age, r.h, r.p);
        % temperature to colour; the empty part of the cavity is dark grey
        k = round((T-lims(1))/(lims(2)-lims(1))*255) + 1;
        k(isnan(T)) = 257;
        map = [cmap; 0.16 0.18 0.2];
        rgb = reshape(map(k(:), :), NZ, NX, 3);
        dx = r.L/NX/2*1e3;  dz = r.h/NZ/2*1e3;
        set(H.img, 'XData', [dx r.L*1e3-dx], 'YData', [dz r.h*1e3-dz], 'CData', rgb);
        d = min(r.h/2, r.p.C*sqrt(r.p.alpha*max(age, 0)));   % frozen layer
        d(age < 0) = NaN;
        set(H.bot, 'XData', x*1e3, 'YData', d*1e3);
        set(H.top, 'XData', x*1e3, 'YData', (r.h-d)*1e3);
        set(H.front, 'XData', [xf xf]*1e3, 'YData', [0 r.h]*1e3);
        set(ax, 'XLim', [0 r.L*1e3], 'YLim', [0 r.h*1e3], 'CLim', lims);

        set(H.msg, 'String', '');
        if t < r.tEnd
            state = sprintf('%.0f %% full, gate pressure %.1f MPa', 100*xf/r.L, gatePressure(r, tf)/1e6);
        elseif r.isShort
            state = sprintf('SHORT SHOT at %.0f %%', 100*r.filled);
            if r.filled < 0.85
                set(H.msg, 'String', 'not filled (calculated)', 'Position', [(xf+r.L)/2*1e3, r.h/2*1e3, 0]);
            end
        elseif t >= (r.tEnd+r.tCool)*0.999
            state = 'ready to eject';
        else
            state = sprintf('full in %s, cooling', timeText(r.tFill));
        end
        title(ax, sprintf('%s   |   %.3g x %.3g x %.3g mm, mold %.0f C   |   t = %s   |   %s', ...
            name, r.L*1e3, r.W*1e3, r.h*1e3, r.p.Tmold, timeText(t), state));

        % qualitative sketch only: air trapped where the melt arrives last
        if cbDefect.Value && xf < 0.97*r.L
            set(H.air, 'XData', 0.97*r.L*1e3, 'YData', r.h/2*1e3);
            set(H.airTxt, 'String', 'possible trapped air (sketch, not calculated)', 'Position', [0.95*r.L*1e3, 0.15*r.h*1e3, 0]);
        else
            set(H.air, 'XData', NaN, 'YData', NaN);
            set(H.airTxt, 'String', '');
        end
    end

    function updateTable()
        res = {'fills', 'SHORT SHOT'};
        D = {'Result', res{1+A.isShort}, res{1+B.isShort}, ''};
        D = [D; row('Filled length [%]',            100*A.filled, 100*B.filled)];
        D = [D; row('Filling time [ms]',            A.tFill*1e3,  B.tFill*1e3)];
        D = [D; row('Cooling time [ms]',            A.tCool*1e3,  B.tCool*1e3)];
        D = [D; row('Filling time / cooling time',  A.race,       B.race)];
        D = [D; row('Gate pressure at the end [MPa]', A.P/1e6,    B.P/1e6)];
        D = [D; row('Full cavity, no frozen layer [MPa]', A.Piso/1e6, B.Piso/1e6)];
        D = [D; row('Frozen part of gap at gate [%]', 100*A.layer, 100*B.layer)];
        D = [D; row('Melt speed [m/s]',             A.v,          B.v)];
        D = [D; row('Wall shear rate [1/s]',        A.rate,       B.rate)];
        D = [D; row('Viscosity at the wall [Pa.s]', A.eta,        B.eta)];
        tbl.Data = D;
    end

    function updateGraphs()
        S = logspace(0, log10(0.02), 60);
        n = numel(S);
        tF = zeros(1,n);  tC = tF;  P = tF;  P0 = tF;
        for i = 1:n
            b = makeB(S(i));
            tF(i) = b.tFill;  tC(i) = b.tCool;  P0(i) = b.Piso/1e6;
            P(i) = b.P/1e6;
            if b.isShort, P(i) = NaN; end                % no pressure fills this cavity
        end

        % 1. the race: filling time against cooling time
        cla(axR);  hold(axR, 'on');
        l1 = plot(axR, S, tF*1e3, '-',  'Color', colB,    'LineWidth', 2.5);
        l2 = plot(axR, S, tC*1e3, 'k--', 'LineWidth', 2);
        plot(axR, eS.Value, B.tFill*1e3, 'o', 'MarkerFaceColor', colB, 'MarkerEdgeColor', 'k', 'MarkerSize', 9);
        set(axR, 'XScale', 'log', 'YScale', 'log', 'XDir', 'reverse', 'XLim', [0.02 1], 'XTick', [0.02 0.05 0.1 0.2 0.5 1], ...
            'XTickLabel', {'0.02', '0.05', '0.1', '0.2', '0.5', '1'});
        finish(axR, 'Scale factor B/A (smaller cavity to the right)', 'Time (ms)', 'The race: B fills only if filling is shorter than cooling');
        legend(axR, [l1 l2], {'filling time', 'cooling time'}, 'Location', 'southwest');

        % 2. pressure against scale
        cla(axP);  hold(axP, 'on');
        l1 = plot(axP, S, P,  '-',  'Color', colB, 'LineWidth', 2.5);
        l2 = plot(axP, S, P0, 'k:', 'LineWidth', 2);
        l3 = plot(axP, [0.02 1], base.Pmax/1e6*[1 1], '-', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.5);
        if ~B.isShort
            plot(axP, eS.Value, B.P/1e6, 'o', 'MarkerFaceColor', colB, 'MarkerEdgeColor', 'k', 'MarkerSize', 9);
        end
        set(axP, 'XScale', 'log', 'YScale', 'log', 'XDir', 'reverse', 'XLim', [0.02 1], 'XTick', [0.02 0.05 0.1 0.2 0.5 1], ...
            'XTickLabel', {'0.02', '0.05', '0.1', '0.2', '0.5', '1'});
        finish(axP, 'Scale factor B/A (smaller cavity to the right)', 'Gate pressure (MPa)', 'Pressure to fill B (the line ends where B is a short shot)');
        legend(axP, [l1 l2 l3], {'with frozen layer', 'no frozen layer', 'pressure limit'}, 'Location', 'northwest');

        % 3. frozen layer at the gate against time
        cla(axF);  hold(axF, 'on');
        t = logspace(log10(min(A.tEnd, B.tEnd)/100), log10(max(A.tCool, B.tCool)), 120);
        l1 = plot(axF, t*1e3, layerOf(A, t), '-', 'Color', colA, 'LineWidth', 2.5);
        l2 = plot(axF, t*1e3, layerOf(B, t), '-', 'Color', colB, 'LineWidth', 2.5);
        plot(axF, A.tEnd*1e3, 100*A.layer, 'o', 'MarkerFaceColor', colA, 'MarkerEdgeColor', 'k', 'MarkerSize', 9);
        plot(axF, B.tEnd*1e3, 100*B.layer, 'o', 'MarkerFaceColor', colB, 'MarkerEdgeColor', 'k', 'MarkerSize', 9);
        set(axF, 'XScale', 'log', 'YLim', [0 100]);
        finish(axF, 'Time (ms)', 'Frozen part of the gap at the gate (%)', 'Frozen layer growth (dot: filling stops)');
        legend(axF, [l1 l2], {'A', 'B'}, 'Location', 'northwest');
    end
end

%% ---------------- local functions ----------------
function findModelFiles()
% Adds the folder of this app to the MATLAB path and checks that the model files are there.
here = fileparts(mfilename('fullpath'));
files = {'ppData.m', 'cavityModel.m', 'gatePressure.m', 'slabTemperature.m', 'scaleCavity.m'};
for i = 1:numel(files)
    if ~exist(fullfile(here, files{i}), 'file')
        error(['The file %s is missing. If you opened the app inside a zip file, ' ...
            'extract the whole folder first and run microInjectionApp.m from there.'], files{i});
    end
end
addpath(here);
end

function place(h, r, c)
h.Layout.Row = r;
h.Layout.Column = c;
end

function finish(ax, xl, yl, ttl)
grid(ax, 'on');
xlabel(ax, xl);  ylabel(ax, yl);  title(ax, ttl);
end

function y = layerOf(r, t)
y = 100*min(1, 2*r.p.C*sqrt(r.p.alpha*t)/r.h);           % both walls, % of h
y(t > r.tCool) = NaN;                                    % after this the whole section is solid
end

function c = row(name, a, b)
c = {name, sprintf('%.3g', a), sprintf('%.3g', b), sprintf('%.2g', b/a)};
if a >= 1000, c{2} = sprintf('%.0f', a); end
if b >= 1000, c{3} = sprintf('%.0f', b); end
end

function s = timeText(t)
if t >= 1, s = sprintf('%.2f s', t); else, s = sprintf('%.3g ms', t*1e3); end
end

function t = modelText()
t = {
'QUESTION'
'When a cavity gets smaller, flow gets harder and cooling gets faster. Which one decides if the part fills?'
''
'EQUATIONS'
'Wall shear rate:       rate = 2(2n+1)/n * Q/(W h^2)                         [1] Ch. 6b, slide 5'
'Gate pressure:         p = (2x/h) * m * rate^n                              [1] Ch. 6b, slide 5'
'Filling time:          t_fill = W L h / Q                                   [1] Ch. 6b, slide 5'
'Frozen layer:          delta = C * sqrt(alpha t), the gap becomes h - 2 delta     [1] Ch. 6b, slides 11-12'
'Pressure rise:         p / p_iso = [h / (h - 2 delta)]^(2n+1), used in every slice   [1] Ch. 6b, slide 11'
'Temperature:           dT/dt = alpha d2T/dz2, Fourier series                [1] Ch. 6 Part 1, slide 9'
'Cooling time:          t_cool = h^2/(pi^2 alpha) * ln[ (8/pi^2)(Tmelt-Tmold)/(Teject-Tmold) ]   [1] Ch. 6 Part 1, slide 9'
'Short shot:            filling time > cooling time, or gate pressure > pressure limit'
''
'FIXED VALUES, polypropylene [1]'
'n = 0.38, alpha = 1.0e-7 m^2/s, melt 230 C, ejection 90 C (mean), C = 0.5, pressure limit 120 MPa'
''
'CALCULATED BY THE MODEL'
'Front position, temperature, frozen layer, pressure, filling and cooling time, short shot.'
''
'ONLY DESCRIBED OR SKETCHED (qualitative)'
'Trapped air and burn marks: fast filling leaves little time for the air to escape.'
'Hesitation: in a part with thick and thin regions, melt waits at the thin region and freezes there.'
'Orientation and residual stress: stretched chains freeze in the skin.'
'Curved melt front (fountain flow).'
''
'ASSUMPTIONS AND LIMITATIONS'
'- Thin cavity (W much larger than h), melt enters along the whole width, constant flow rate, no slip.'
'- Each place starts to cool when the front arrives. Hot melt that passes later does not warm it again, so the model freezes too early.'
'- Melt is treated as solid when its mean temperature is 90 C. This is our assumption.'
'- When the pressure limit is reached, the front stops. A real machine would slow down and push the melt a little further.'
'- C = 0.5 is an example value from the lecture. It does not change with the mold temperature.'
'- Viscosity does not change with temperature, and there is no shear heating. Above 10^4 1/s the power law is less certain.'
'- Gate, runner, packing, crystallization and venting are not included.'
''
'REFERENCES'
'[1] ME455 lecture notes, Fall 2026: Chapter 6 Part 1, Chapter 6b and Chapter 6c.'
'[2] H. Zhang, H. Liu, N. Zhang, A Review of Microinjection Moulding of Polymeric Micro Devices, Micromachines 13, 1530, 2022. doi:10.3390/mi13091530'
'      Background: small features freeze very fast, so high injection speed and hot molds are used.'
'[3] A. Eladl et al., Effect of Process Parameters on Flow Length and Flash Formation in Injection Moulding of High Aspect Ratio'
'      Polymeric Micro Features, Micromachines 9, 58, 2018. doi:10.3390/mi9020058'
'      Experiments: the flow length is limited in thin features because the melt cools rapidly.'
'[4] H. Janeschitz-Kriegl, Injection moulding of plastics II, Rheologica Acta 18, 693-701, 1979. doi:10.1007/BF01533343'
'      Theory: thickness of the frozen layer along a rectangular cavity. It is not uniform, as in our model.'
};
end
