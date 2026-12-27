function P = gatePressure(r, t)
%GATEPRESSURE  Pressure at the gate [Pa] at time t during filling.
%   The filled length is cut into 200 slices. In each slice
%     age    = time since the front passed that slice
%     delta  = C*sqrt(alpha*age)      frozen layer on each wall        Ch. 6b, slides 11-12
%     dp     = 2*tau/h * dx * [h/(h-2*delta)]^(2n+1)                   Ch. 6b, slides 5 and 11
p     = r.p;
N     = 200;
age   = t*((1:N)-0.5)/N;
open  = 1 - 2*p.C*sqrt(p.alpha*age)/r.h;         % open part of the gap
if any(open <= 0), P = Inf; return; end
dx    = r.v*t/N;
P     = sum(2*r.tau/r.h*dx * open.^(-(2*p.n+1)));
end
