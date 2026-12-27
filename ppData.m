function p = ppData()
%PPDATA  Polypropylene (PP) and process data. All values are from the ME455 lecture notes.
p.name   = 'Polypropylene (PP)';
p.m      = 4300;     % Pa.s^n  viscosity constant at 230 C        Ch. 6b, slide 8
p.n      = 0.38;     % -       power-law index                    Ch. 6b, slide 8
p.alpha  = 1.0e-7;   % m^2/s   thermal diffusivity                Ch. 6 Part 1, slide 11
p.Tmelt  = 230;      % C       melt temperature                   Ch. 6 Part 1, slide 11
p.Tmold  = 30;       % C       mold wall temperature              Ch. 6 Part 1, slide 11
p.Teject = 90;       % C       mean temperature at ejection       Ch. 6 Part 1, slide 11
p.C      = 0.5;      % -       frozen layer constant (example)    Ch. 6b, slide 12
p.Pmax   = 120e6;    % Pa      machine pressure limit (example)   Ch. 6b, slide 3
end
