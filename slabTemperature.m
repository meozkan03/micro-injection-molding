function T = slabTemperature(z, age, h, p)
%SLABTEMPERATURE  Melt between two cold walls, 1-D conduction (Ch. 6 Part 1, slide 9).
%   z   : column vector, height in the cavity, 0..h [m]
%   age : row vector, time since the melt arrived [s]; negative = not filled yet (gives NaN)
a  = max(age, 0);
th = zeros(numel(z), numel(age));
for k = 1:2:159
    th = th + 4/(k*pi) * sin(k*pi*z(:)/h) * exp(-(k*pi)^2*p.alpha*a(:)'/h^2);
end
T = p.Tmold + (p.Tmelt-p.Tmold)*min(1, max(0, th));
T(:, age < 0) = NaN;
end
