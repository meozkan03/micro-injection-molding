function [h, W, L, Q] = scaleCavity(h, W, L, Q, S, shape, rule)
%SCALECAVITY  Dimensions and flow rate of cavity B, made from cavity A with scale factor S.
%   shape : 'all' (h, W and L) or 'thickness' (h only)
%   rule  : what is kept the same: 'speed', 'time' or 'flow'
area = W*h;  vol = W*h*L;
h = h*S;
if strcmp(shape, 'all'), W = W*S;  L = L*S; end
if strcmp(rule, 'speed'), Q = Q*(W*h)/area; end
if strcmp(rule, 'time'),  Q = Q*(W*h*L)/vol; end
end
