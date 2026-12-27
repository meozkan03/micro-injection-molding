function verifyModel()
%VERIFYMODEL  Compares the code with worked examples in the ME455 lecture notes.
p = ppData();
q = p; q.Tmelt = 220; q.Tmold = 50; q.Teject = 80;
r = cavityModel(3e-3, 0.02, 0.06, 20e-6, q);
check('Cooling time, PS plate 3 mm [s]   (Part 1, slide 10)', r.tCool, 13.9);
r = cavityModel(2.4e-3, 0.02, 0.06, 20e-6, p);
check('Cooling time, PP lid 2.4 mm [s]   (Part 1, slide 12)', r.tCool, 5.8);
q = p; q.Tmold = 60;
r = cavityModel(2.4e-3, 0.02, 0.06, 20e-6, q);
check('Same lid, 60 C mold [s]           (Ch. 6c, slide 8) ', r.tCool, 8.9);
q = p; q.n = 1; q.m = 100; q.C = 0; q.Pmax = Inf;
r = cavityModel(2e-3, 0.02, 0.06, 20e-6, q);
check('Newtonian: 12 mu L Q/(W h^3) [Pa] (Ch. 6b, slide 5) ', gatePressure(r, r.tFill), 12*100*0.06*20e-6/(0.02*2e-3^3));
r = cavityModel(2e-3, 0.02, 0.06, 20e-6, p);
z = ((1:2000)-0.5)/2000*r.h;
check('Mean temperature at the cooling time [C]            ', mean(slabTemperature(z', r.tCool, r.h, p)), 90);
end

function check(name, value, expected)
ok = abs(value-expected) <= 0.01*abs(expected);
if ok, s = 'PASS'; else, s = 'FAIL'; end
fprintf('%s  %s  model %.4g, expected %.4g\n', s, name, value, expected);
end
