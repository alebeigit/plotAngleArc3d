%EXPORTSOCIALPREVIEW  Draw the repository's social preview on GitHub.
%   Run from anywhere:  run("examples/exportSocialPreview.m")
%   Writes images/social-preview.png, 2560 x 1280 px (2:1).

root = fileparts(fileparts(mfilename("fullpath")));
addpath(root);

ink    = [0.13 0.16 0.20];
gray   = [0.55 0.58 0.62];
teal   = [42 103 136] / 255;
orange = [214 120 86] / 255;
green  = [92 158 112] / 255;
plum   = [122 84 140] / 255;

fig = figure(Visible="off", Units="pixels", Position=[0 0 1280 640], Color="w");

%% Text
T = axes(fig, Position=[0 0 1 1], Visible="off", XLim=[0 1], YLim=[0 1]);
write = @(x, y, str, sz, color) text(T, x, y, str, Interpreter="latex", FontSize=sz, Color=color);
write(0.06, 0.845, "plotAngleArc3d", 54, ink);
write(0.06, 0.725, "Mark the angle between two vectors in 3D", 22, ink);
line(T, [0.06 0.52], [0.655 0.655], Color=gray, LineWidth=2.5);  % survives the shrinking to a link card
write(0.06, 0.565, "\texttt{plotAngleArc3d(v1, v2, Arrow=true, ...}", 18, teal);
write(0.06, 0.500, "\texttt{\ \ \ \ Label=""\char92theta"")}", 18, teal);
features = ["Minor, reflex and $0$--$360^\circ$ angles"
            "Arrowheads and \LaTeX\ labels"
            "Automatic right-angle squares"
            "Rotates, zooms and exports with the plot"];
for k = 1:numel(features)
    y = 0.385 - (k - 1) * 0.068;
    line(T, 0.066, y, Marker="o", MarkerSize=6, MarkerFaceColor=gray, MarkerEdgeColor="none");
    write(0.085, y, features(k), 19, ink);
end
write(0.06, 0.06, "github.com/alebeigit/plotAngleArc3d", 15, teal);

%% Orbital elements, as in demo_plotAngleArc3d.m
inc = 35; RAAN = 60; argp = 50; nu = 70;                % degrees
N = [cosd(RAAN); sind(RAAN); 0];                        % ascending node
h = [sind(RAAN)*sind(inc); -cosd(RAAN)*sind(inc); cosd(inc)];  % orbit normal
M = cross(h, N);                                        % in-plane, 90 deg ahead of N
e = cosd(argp)*N + sind(argp)*M;                        % periapsis
r = cosd(argp + nu)*N + sind(argp + nu)*M;              % spacecraft

ax = axes(fig, Position=[0.54 0.01 0.45 0.98]);
hold(ax, "on"); axis(ax, "equal", "off"); view(ax, 125, 22);
t = linspace(0, 2*pi, 361);
orbit = N*cos(t) + M*sin(t);
patch(ax, orbit(1, :), orbit(2, :), orbit(3, :), teal, FaceAlpha=0.07, EdgeColor="none");
plot3(ax, cos(t), sin(t), 0*t, ":", Color=gray, LineWidth=1.5);           % equator
plot3(ax, orbit(1, :), orbit(2, :), orbit(3, :), Color=ink, LineWidth=2); % orbit

% Arrows with flat heads that face the camera; each label past the tip.
camera = [sind(125)*cosd(22); -cosd(125)*cosd(22); sind(22)];
vectors = {[1.65; 0; 0], ink, "$\hat{\mathbf{x}}$"
           [0; 1.3; 0], ink, "$\hat{\mathbf{y}}$"
           [0; 0; 1.3], ink, "$\hat{\mathbf{z}}$"
           1.3*h,  teal,   "$\hat{\mathbf{h}}$"
           1.3*N,  orange, "$\hat{\mathbf{N}}$"
           e,      green,  "$\hat{\mathbf{e}}$"
           r,      plum,   "$\mathbf{r}$"};
for k = 1:height(vectors)
    [v, color, name] = vectors{k, :};
    u = v / norm(v);
    side = cross(u, camera);
    len = 0.09 / norm(side);                            % same length on the page
    side = 0.03 * side / norm(side);
    tail = v - len*u;
    plot3(ax, [0 tail(1)], [0 tail(2)], [0 tail(3)], Color=color, LineWidth=2);
    head = [v, tail + side, tail - side];
    patch(ax, head(1, :), head(2, :), head(3, :), color, EdgeColor="none");
    p = v + 0.13*u / norm(cross(u, camera));
    text(ax, p(1), p(2), p(3), name, Interpreter="latex", FontSize=26, Color=color, ...
        HorizontalAlignment="center");
end

arc = @(a, b, normal, radius, offset, color, name) plotAngleArc3d(a, b, Parent=ax, ...
    Normal=normal, Radius=radius, Arrow=true, Color=color, LineWidth=2.5, Label=name, ...
    LabelOffset=offset, LabelProperties={'Interpreter', 'latex', 'FontSize', 28, 'Color', color});
arc([1 0 0], N, [0 0 1], 0.45, 1.72, orange, "$\Omega$");
arc([0 0 1], h, cross([0 0 1], h), 0.6, 1.2, teal, "$i$");
arc(N, e, h, 0.55, 1.3, green, "$\omega$");
arc(e, r, h, 0.55, 1.28, plum, "$\nu$");
camzoom(ax, 1.3);

%% Save at twice the size
file = fullfile(root, "images", "social-preview.png");
set(fig, InvertHardcopy="off", PaperUnits="inches", PaperPositionMode="manual", ...
    PaperPosition=[0 0 1280 640] / 96, PaperSize=[1280 640] / 96);
print(fig, file, "-dpng", "-r192");
close(fig);
fprintf("Wrote %s\n", file);
