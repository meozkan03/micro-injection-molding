function runCases()
%RUNCASES  Runs the demo cases without the app and writes results.csv.
p = ppData();  hot = p;  hot.Tmold = 85;
h = 2e-3; W = 20e-3; L = 60e-3; Q = 20e-6;
[h1,W1,L1,Q1] = scaleCavity(h, W, L, Q, 0.1,  'all', 'speed');
[h2,W2,L2,Q2] = scaleCavity(h, W, L, Q, 0.1,  'all', 'time');
[h4,W4,L4,Q4] = scaleCavity(h, W, L, Q, 0.25, 'thickness', 'flow');
names = {'A conventional', 'B1 same melt speed', 'B2 same filling time', 'B3 as B2 with 85 C mold', 'B4 thickness only x 0.25'};
R = {cavityModel(h,W,L,Q,p), cavityModel(h1,W1,L1,Q1,p), cavityModel(h2,W2,L2,Q2,p), cavityModel(h2,W2,L2,Q2,hot), cavityModel(h4,W4,L4,Q4,p)};
f = fopen('results.csv', 'w');
line = 'case,fill_time_ms,cooling_time_ms,result,filled_percent,gate_pressure_MPa,pressure_without_frozen_layer_MPa,wall_shear_rate_1_s';
fprintf(f, '%s\n', line);  fprintf('%s\n', line);
for i = 1:numel(R)
    r = R{i};
    if r.isShort, s = 'short shot'; else, s = 'fills'; end
    line = sprintf('%s,%.1f,%.1f,%s,%.0f,%.1f,%.1f,%.0f', names{i}, r.tFill*1e3, r.tCool*1e3, s, 100*r.filled, r.P/1e6, r.Piso/1e6, r.rate);
    fprintf(f, '%s\n', line);  fprintf('%s\n', line);
end
fclose(f);
end
