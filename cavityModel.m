function r = cavityModel(h, W, L, Q, p)
%CAVITYMODEL  Filling and cooling of a thin rectangular cavity.
%   h, W, L : thickness, width, length [m]      Q : flow rate [m^3/s]
%   p       : material and process data, see ppData.m
%
%   The front stops (short shot) when
%     1) the melt at the gate has cooled to the ejection temperature: it is solid, or
%     2) the gate pressure reaches the machine limit.
r.h = h;  r.W = W;  r.L = L;  r.Q = Q;  r.p = p;

r.v     = Q/(W*h);                               % front speed                    Ch. 6b, slide 5
r.tFill = W*L*h/Q;                               % filling time                   Ch. 6b, slide 5
r.rate  = 2*(2*p.n+1)/p.n * Q/(W*h^2);           % wall shear rate, power law     Ch. 6b, slide 5
r.tau   = p.m*r.rate^p.n;                        % wall shear stress              Ch. 6b, slide 5
r.eta   = r.tau/r.rate;                          % viscosity at the wall
r.Piso  = 2*L/h*r.tau;                           % full cavity, no frozen layer   Ch. 6b, slide 5

% cooling time: MEAN temperature falls to the ejection temperature                Ch. 6 Part 1, slide 9
r.tCool = h^2/(pi^2*p.alpha) * log(8/pi^2*(p.Tmelt-p.Tmold)/(p.Teject-p.Tmold));

r.tEnd = min(r.tFill, r.tCool);
r.why  = '';
if r.tCool < r.tFill, r.why = 'solid'; end
if gatePressure(r, r.tEnd) > p.Pmax              % find the time when the limit is reached
    a = 0;  b = r.tEnd;
    for i = 1:50
        t = (a+b)/2;
        if gatePressure(r, t) > p.Pmax, b = t; else, a = t; end
    end
    r.tEnd = a;  r.why = 'pressure';
end
r.isShort = ~isempty(r.why);
r.filled  = min(1, r.tEnd/r.tFill);              % filled part of the length
r.P       = gatePressure(r, r.tEnd);             % highest gate pressure
r.layer   = min(1, 2*p.C*sqrt(p.alpha*r.tEnd)/h);% frozen part of the gap at the gate
r.race    = r.tFill/r.tCool;                     % > 1 : solid before it is full
end
