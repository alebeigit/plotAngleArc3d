function tests = plotAngleArc3dTest
%PLOTANGLEARC3DTEST  Unit tests for plotAngleArc3d.
%   Run from the repository root with:  runtests("tests")
tests = functiontests(localfunctions);
end

% ---- Fixtures ------------------------------------------------------------
function setupOnce(tc)
repoRoot = fileparts(fileparts(mfilename("fullpath")));
tc.applyFixture(matlab.unittest.fixtures.PathFixture(repoRoot));
end

function setup(tc)
tc.TestData.fig = figure("Visible", "off");
tc.TestData.ax  = axes(tc.TestData.fig);
end

function teardown(tc)
close(tc.TestData.fig);
end

% ---- Helpers -------------------------------------------------------------
function P = arcPoints(h)
% Arc vertices as a 3xN matrix.
P = [h.XData; h.YData; h.ZData];
end

function [tip, barbs, travel] = arrowGeometry(hArc, hArrow)
% Arrowhead tip, its two barb ends, and the arc's direction of travel at
% its end (from the last segment: exact for the square, within half a
% step of the tangent for an arc).
H      = arcPoints(hArrow);
tip    = H(:, 2);
barbs  = H(:, [1 3]);
P      = arcPoints(hArc);
travel = unit(P(:, end) - P(:, end-1));
end

function verifyArrowShape(tc, tip, barbs, L, tangent)
% Barbs of length L, symmetric about the exact end tangent, trailing it.
tangent = unit(tangent);
tc.verifyEqual(vecnorm(barbs - tip), [L L], AbsTol=1e-12);
tc.verifyEqual(sum(barbs - tip, 2), -2*L*cosd(27)*tangent, AbsTol=1e-12);
tc.verifyEqual(norm(barbs(:, 1) - barbs(:, 2)), 2*L*sind(27), AbsTol=1e-12);
end

function [msg, id] = lastWarningOf(f)
% Run f and return the last warning it issued. The warning stays enabled
% (so LASTWARN records it); EVALC keeps it out of the test log.
lastwarn("");
evalc("f();");
[msg, id] = lastwarn;
end

function L = polylineLength(P)
L = sum(vecnorm(diff(P, 1, 2)));
end

function u = unit(v)
u = v(:) / norm(v);
end

% ---- Geometry ------------------------------------------------------------
function testEndpointsLieOnVectors(tc)
v1 = [1 2 3]; v2 = [-1 0.5 2]; o = [1; -1; 2]; R = 0.7;
h = plotAngleArc3d(v1, v2, Origin=o, Radius=R, Parent=tc.TestData.ax);
P = arcPoints(h);
tc.verifyEqual(P(:, 1),   o + R*unit(v1), AbsTol=1e-12);
tc.verifyEqual(P(:, end), o + R*unit(v2), AbsTol=1e-12);
end

function testPointsOnCircleAndInPlane(tc)
v1 = [1 2 3]; v2 = [-1 0.5 2]; o = [1; -1; 2]; R = 0.7;
h = plotAngleArc3d(v1, v2, Origin=o, Radius=R, Parent=tc.TestData.ax);
D = arcPoints(h) - o;
tc.verifyEqual(vecnorm(D), R*ones(1, size(D, 2)), AbsTol=1e-12);
tc.verifyEqual(unit(cross(v1, v2))' * D, zeros(1, size(D, 2)), AbsTol=1e-12);
end

function testMinorAngleLength(tc)
v1 = [1 2 3]; v2 = [-1 0.5 2]; R = 0.7;
theta = acos(dot(unit(v1), unit(v2)));
h = plotAngleArc3d(v1, v2, Radius=R, Parent=tc.TestData.ax);
tc.verifyEqual(polylineLength(arcPoints(h)), R*theta, RelTol=1e-3);
tc.verifyNumElements(h.XData, 101);
end

function testLabelPositionOnBisector(tc)
v1 = [1 0 0]; v2 = [1 1 1]; R = 0.5;
[~, ~, pos] = plotAngleArc3d(v1, v2, Radius=R, LabelOffset=2, Parent=tc.TestData.ax);
tc.verifyEqual(pos, 2*R*unit(unit(v1) + unit(v2)), AbsTol=1e-12);
end

function testReflexAngle(tc)
v1 = [1 2 3]; v2 = [-1 0.5 2]; R = 0.7;
theta = acos(dot(unit(v1), unit(v2)));
[h, ~, pos] = plotAngleArc3d(v1, v2, Radius=R, Reflex=true, Parent=tc.TestData.ax);
P = arcPoints(h);
tc.verifyEqual(P(:, 1),   R*unit(v1), AbsTol=1e-12);
tc.verifyEqual(P(:, end), R*unit(v2), AbsTol=1e-12);
tc.verifyEqual(polylineLength(P), R*(2*pi - theta), RelTol=1e-3);
% The middle of a reflex arc lies opposite the bisector of the minor angle.
tc.verifyEqual(unit(pos), -unit(unit(v1) + unit(v2)), AbsTol=1e-12);
end

function testRowAndColumnInputsAgree(tc)
h1 = plotAngleArc3d([1 2 3],  [3 -1 0],  Origin=[1 1 1],  Parent=tc.TestData.ax);
h2 = plotAngleArc3d([1;2;3],  [3;-1;0],  Origin=[1;1;1],  Parent=tc.TestData.ax);
tc.verifyEqual(arcPoints(h1), arcPoints(h2));
end

function testTwoDimensionalInput(tc)
h = plotAngleArc3d([1 0], [1 1], Origin=[2 3], Parent=tc.TestData.ax);
tc.verifyEqual(h.ZData, zeros(size(h.ZData)));
P = arcPoints(h);
tc.verifyEqual(P(:, end), [2; 3; 0] + 0.3*unit([1 1 0]), AbsTol=1e-12);
end

function testDefaultRadiusFollowsShorterVector(tc)
% 0.3 times the shorter vector (length 5 here), whichever comes first.
ax = tc.TestData.ax;
h = plotAngleArc3d([3 4 0], [20 0 0], Parent=ax);
P = arcPoints(h);
tc.verifyEqual(P(:, 1), 1.5*[0.6; 0.8; 0], AbsTol=1e-12);
h = plotAngleArc3d([20 0 0], int32([3 4 0]), Radius=[], Parent=ax);
P = arcPoints(h);
tc.verifyEqual(P(:, 1), [1.5; 0; 0], AbsTol=1e-12);
end

% ---- Right angle -----------------------------------------------------------
function testRightAngleSquare(tc)
R = 0.4;
h = plotAngleArc3d([2 0 0], [0 0 5], Radius=R, Parent=tc.TestData.ax);
tc.verifyEqual(arcPoints(h), R*[1 1 0; 0 0 0; 0 1 1], AbsTol=1e-12);
end

function testRightAngleMarkerOff(tc)
R = 0.3;
h = plotAngleArc3d([1 0 0], [0 1 0], RightAngleMarker=false, Parent=tc.TestData.ax);
tc.verifyNumElements(h.XData, 101);
tc.verifyEqual(polylineLength(arcPoints(h)), R*pi/2, RelTol=1e-3);
end

function testReflexRightAngleIsArc(tc)
% 270 degrees is not a right angle: draw an arc.
R = 0.3;
h = plotAngleArc3d([1 0 0], [0 1 0], Reflex=true, NumPoints=50, Parent=tc.TestData.ax);
tc.verifyNumElements(h.XData, 50);
tc.verifyEqual(polylineLength(arcPoints(h)), R*3*pi/2, RelTol=1e-3);
end

function testJustOutsideRightAngleToleranceIsArc(tc)
h = plotAngleArc3d([1 0 0], [2e-3 1 0], Parent=tc.TestData.ax);
tc.verifyNumElements(h.XData, 101);
end

function testRoundedRightAngleIsSquare(tc)
% Perpendicular vectors rounded to 3 decimals: 2.2e-5 rad off 90 degrees.
h = plotAngleArc3d([0.866 0.5 0], [0.433 -0.75 0.5], Parent=tc.TestData.ax);
tc.verifyNumElements(h.XData, 3);
end

function testSquareLabelGoesPastOuterCorner(tc)
[~, ~, pos] = plotAngleArc3d([1 0 0], [0 1 0], Radius=0.4, LabelOffset=2, ...
    Parent=tc.TestData.ax);
tc.verifyEqual(pos, [0.8; 0.8; 0], AbsTol=1e-12);
end

function testTwoPointArc(tc)
R = 0.3;
h = plotAngleArc3d([1 0 0], [1 1 0], NumPoints=2, Arrow=true, Parent=tc.TestData.ax);
tc.verifyEqual(arcPoints(h), R*[[1; 0; 0], unit([1 1 0])], AbsTol=1e-12);
end

% ---- Normal option -------------------------------------------------------
function testNormalSetsRotationSense(tc)
% Seen from -z, going from +x to +y counter-clockwise takes 270 degrees.
R = 1;
[h, ~, pos] = plotAngleArc3d([1 0 0], [0 1 0], Normal=[0 0 -1], Radius=R, ...
    LabelOffset=1, Parent=tc.TestData.ax);
P = arcPoints(h);
tc.verifyEqual(polylineLength(P), R*3*pi/2, RelTol=1e-3);
tc.verifyEqual(pos, R*unit([-1 -1 0]), AbsTol=1e-12);
end

function testNormalProjectsVectors(tc)
R = 1;
h = plotAngleArc3d([1 0 1], [-1 1 5], Normal=[0 0 2], Radius=R, Parent=tc.TestData.ax);
P = arcPoints(h);
tc.verifyEqual(P(3, :), zeros(1, size(P, 2)), AbsTol=1e-12);
tc.verifyEqual(P(:, 1),   R*[1; 0; 0],          AbsTol=1e-12);
tc.verifyEqual(P(:, end), R*unit([-1 1 0]),     AbsTol=1e-12);
% 135 degrees counter-clockwise, not 225 clockwise.
tc.verifyEqual(polylineLength(P), R*3*pi/4, RelTol=1e-3);
end

function testNormalRightAngleIsSquare(tc)
% Seen from -z, +y to +x counter-clockwise is 90 degrees.
h = plotAngleArc3d([0 1 0], [1 0 0], Normal=[0 0 -1], Radius=0.4, ...
    Parent=tc.TestData.ax);
tc.verifyEqual(arcPoints(h), 0.4*[0 1 1; 1 1 0; 0 0 0], AbsTol=1e-12);
% The other way round it is 270 degrees: an arc.
h = plotAngleArc3d([0 1 0], [1 0 0], Normal=[0 0 1], Parent=tc.TestData.ax);
tc.verifyNumElements(h.XData, 101);
end

function testNormalSameProjectionWarnsAndReturnsLabelPos(tc)
f = @() plotAngleArc3d([1 0 0], [1 0 1], Normal=[0 0 1], Parent=tc.TestData.ax);
[h, hl, pos, ha] = tc.verifyWarning(f, "plotAngleArc3d:zeroAngle");
tc.verifyEmpty(h);
tc.verifyEmpty(hl);
tc.verifyEmpty(ha);
tc.verifyEqual(pos, 1.25*0.3*[1; 0; 0], AbsTol=1e-12);
% The message talks about the projections, not the vectors themselves.
msg = lastWarningOf(f);
tc.verifySubstring(msg, "projected");
end

function testNormalNear360IsZeroAngle(tc)
h = tc.verifyWarning(@() plotAngleArc3d([1 0 0], [1 -1e-14 0], ...
    Normal=[0 0 1], Parent=tc.TestData.ax), "plotAngleArc3d:zeroAngle");
tc.verifyEmpty(h);
end

function testNormalAlmostSameDirectionIsZeroAngle(tc)
% 1e-10 rad to either side of V1: no invisible arc, no full circle.
for dy = [-1e-10, 1e-10]
    h = tc.verifyWarning(@() plotAngleArc3d([1 0 0], [1 dy 0], ...
        Normal=[0 0 1], Parent=tc.TestData.ax), "plotAngleArc3d:zeroAngle");
    tc.verifyEmpty(h);
end
end

function testNormalResolvesAntiparallel(tc)
% No warning: Normal tells which half-circle to draw.
R = 0.3;
h = tc.verifyWarningFree(@() plotAngleArc3d([1 0 0], [-1 0 0], ...
    Normal=[0 1 0], Parent=tc.TestData.ax));
P = arcPoints(h);
% Counter-clockwise about +y from +x goes through -z.
tc.verifyLessThan(P(3, 51), 0);
tc.verifyEqual(P(:, end), R*[-1; 0; 0], AbsTol=1e-12);
tc.verifyEqual(polylineLength(P), R*pi, RelTol=1e-3);
end

% ---- Arrowhead -----------------------------------------------------------
function testArrowhead(tc)
L = 0.05;
[h, ~, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, ArrowSize=L, ...
    Parent=tc.TestData.ax);
tc.verifyClass(ha, "matlab.graphics.primitive.Line");
tc.verifyNumElements(h.XData, 101);           % the arc holds only the arc
tc.verifyFalse(any(isnan(h.XData)));
[tip, barbs] = arrowGeometry(h, ha);
P = arcPoints(h);
tc.verifyEqual(tip, P(:, end), AbsTol=1e-12);
tc.verifyEqual(vecnorm(barbs - tip), [L L], AbsTol=1e-12);
H = arcPoints(ha);
tc.verifyEqual(H(3, :), [0 0 0], AbsTol=1e-12);   % stays in the plane z = 0
end

function testArrowPointsAlongTravel(tc)
% Against the exact end tangent: a backward arrow, or both barbs on the
% same side, would fail this.
L = 0.05;
[h, ~, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, ArrowSize=L, ...
    Parent=tc.TestData.ax);
[tip, barbs] = arrowGeometry(h, ha);
verifyArrowShape(tc, tip, barbs, L, unit([-1 1 0]));
end

function testArrowOnRightAngleSquare(tc)
% Default size on the square is 0.2*Radius; travel at the end is -V1.
R = 0.5;
[h, ~, ~, ha] = plotAngleArc3d([1 0 0], [0 1 0], Arrow=true, Radius=R, ...
    Parent=tc.TestData.ax);
[tip, barbs, travel] = arrowGeometry(h, ha);
tc.verifyEqual(tip, [0; R; 0], AbsTol=1e-12);
tc.verifyEqual(travel, [-1; 0; 0], AbsTol=1e-12);
verifyArrowShape(tc, tip, barbs, 0.2*R, [-1; 0; 0]);
end

function testArrowOnReflexFollowsLongWay(tc)
v1 = [1 2 3]; v2 = [-1 0.5 2]; R = 0.3;
[h, ~, ~, ha] = plotAngleArc3d(v1, v2, Reflex=true, Arrow=true, Radius=R, ...
    Parent=tc.TestData.ax);
[tip, barbs] = arrowGeometry(h, ha);
tc.verifyEqual(tip, R*unit(v2), AbsTol=1e-12);
% The minor arc arrives at V2 traveling along n x u2; the reflex one
% arrives from the other side, along -(n x u2).
n = unit(cross(v1, v2));
L = R*0.2;                                % default size on a large arc
verifyArrowShape(tc, tip, barbs, L, -unit(cross(n, unit(v2))));
end

function testArrowAndLabelFollowOrigin(tc)
o = [1; -2; 3]; R = 0.5; v2 = [1 1 1];
[~, ~, pos, ha] = plotAngleArc3d([1 0 0], v2, Origin=o, Radius=R, ...
    LabelOffset=2, Arrow=true, Parent=tc.TestData.ax);
tc.verifyEqual(pos, o + 2*R*unit([1; 0; 0] + unit(v2)), AbsTol=1e-12);
H = arcPoints(ha);
tc.verifyEqual(H(:, 2), o + R*unit(v2), AbsTol=1e-12);
% The zero-angle early return also offsets labelPos by Origin.
[~, ~, pos] = tc.verifyWarning(@() plotAngleArc3d([1 0 0], [2 0 0], Origin=o, ...
    Parent=tc.TestData.ax), "plotAngleArc3d:zeroAngle");
tc.verifyEqual(pos, o + 1.25*0.3*[1; 0; 0], AbsTol=1e-12);
end

function testDefaultArrowSizeOnSmallAngle(tc)
% Capped at half the arc length: 0.5*0.1 rad*R.
[h, ~, ~, ha] = plotAngleArc3d([1 0 0], [cos(0.1) sin(0.1) 0], Arrow=true, ...
    Radius=1, Parent=tc.TestData.ax);
[tip, barbs] = arrowGeometry(h, ha);
tc.verifyEqual(vecnorm(barbs - tip), [0.05 0.05], AbsTol=1e-12);
end

function testArrowIsSolidAndOutOfLegend(tc)
[h, ~, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, LineStyle=":", ...
    Marker="o", Color="r", LineWidth=2, DisplayName="angle", Parent=tc.TestData.ax);
tc.verifyEqual(char(ha.LineStyle), '-');
tc.verifyEqual(char(ha.Marker), 'none');
tc.verifyEqual(ha.Color, h.Color);
tc.verifyEqual(ha.LineWidth, h.LineWidth);
lgd = legend(tc.TestData.ax);
tc.verifyEqual(string(lgd.String), "angle");
end

function testArrowHiddenWithHiddenArc(tc)
[~, ~, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, LineStyle="none", ...
    Parent=tc.TestData.ax);
tc.verifyEqual(char(ha.LineStyle), 'none');
end

function testArrowShownOnMarkerOnlyArc(tc)
[~, ~, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, LineStyle="none", ...
    Marker=".", Parent=tc.TestData.ax);
tc.verifyEqual(char(ha.LineStyle), '-');
tc.verifyEqual(char(ha.Marker), 'none');
end

function testArrowStaysOutOfExistingLegend(tc)
% The legend is there first and updates itself when the arc is added.
ax = tc.TestData.ax;
line(ax, [0 1], [0 1], [0 1], DisplayName="data");
lgd = legend(ax);
drawnow
plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, DisplayName="angle", Parent=ax);
drawnow
tc.verifyEqual(string(lgd.String), ["data", "angle"]);
end

function testNoArrowByDefault(tc)
[~, ~, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Parent=tc.TestData.ax);
tc.verifyEmpty(ha);
tc.verifyNumElements(findobj(tc.TestData.ax, "Type", "line"), 1);
end

% ---- Label ---------------------------------------------------------------
function testLabel(tc)
[~, hl, pos] = plotAngleArc3d([1 0 0], [1 1 0], Label="\alpha", ...
    LabelProperties={'FontSize', 15}, Parent=tc.TestData.ax);
tc.verifyClass(hl, "matlab.graphics.primitive.Text");
tc.verifyEqual(string(hl.String), "\alpha");
tc.verifyEqual(hl.FontSize, 15);
tc.verifyEqual(hl.Position(:), pos, AbsTol=1e-12);
end

function testNoLabelByDefault(tc)
[~, hl] = plotAngleArc3d([1 0 0], [1 1 0], Parent=tc.TestData.ax);
tc.verifyEmpty(hl);
tc.verifyEmpty(findobj(tc.TestData.ax, "Type", "text"));
end

function testCharAndCellLabels(tc)
[~, hl] = plotAngleArc3d([1 0 0], [1 1 0], Label='ab', Parent=tc.TestData.ax);
tc.verifyEqual(string(hl.String), "ab");
[~, hl] = plotAngleArc3d([1 0 0], [1 1 0], Label={'a', 'b'}, Parent=tc.TestData.ax);
tc.verifyEqual(numel(string(hl.String)), 2);       % two-line label
end

function testEmptyLabelsDrawNoText(tc)
[~, hl1] = plotAngleArc3d([1 0 0], [1 1 0], Label='', Parent=tc.TestData.ax);
[~, hl2] = plotAngleArc3d([1 0 0], [1 1 0], Label={}, Parent=tc.TestData.ax);
tc.verifyEmpty(hl1);
tc.verifyEmpty(hl2);
tc.verifyEmpty(findobj(tc.TestData.ax, "Type", "text"));
end

function testLabelPropertiesOverrideDefaults(tc)
[~, hl] = plotAngleArc3d([1 0 0], [1 1 0], Label="x", ...
    LabelProperties={'HorizontalAlignment', 'left'}, Parent=tc.TestData.ax);
tc.verifyEqual(char(hl.HorizontalAlignment), 'left');
end

% ---- Graphics behavior ---------------------------------------------------
function testDefaultColorIsBlack(tc)
h = plotAngleArc3d([1 0 0], [1 1 0], Parent=tc.TestData.ax);
tc.verifyEqual(h.Color, [0 0 0]);
end

function testLinePropertiesPassThrough(tc)
h = plotAngleArc3d([1 0 0], [1 1 0], Color="r", LineWidth=2.5, ...
    LineStyle=":", Tag="myArc", Parent=tc.TestData.ax);
tc.verifyEqual(h.Color, [1 0 0]);
tc.verifyEqual(h.LineWidth, 2.5);
tc.verifyEqual(char(h.LineStyle), ':');
tc.verifyEqual(char(h.Tag), 'myArc');
end

function testArrowGetsTagAndVisibleButNotCallbacks(tc)
ax = tc.TestData.ax;
counter = 0;
    function count(~, ~)
        counter = counter + 1;
    end
[~, ~, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, Tag="a1", ...
    Visible="off", CreateFcn=@count, Parent=ax);
tc.verifyEqual(char(ha.Tag), 'a1');
tc.verifyEqual(char(ha.Visible), 'off');
tc.verifyNumElements(findobj(ax, "Tag", "a1"), 2);   % one findobj removes both
tc.verifyEqual(counter, 1);                          % CreateFcn ran for the arc only
tc.verifyEmpty(ha.CreateFcn);
end

function testDoesNotClearAxesOrChangeView(tc)
ax = tc.TestData.ax;
hold(ax, "off");
p = plot3(ax, [0 1], [0 1], [0 1]);
v = ax.View;
np = ax.NextPlot;
plotAngleArc3d([1 0 0], [0 1 1], Arrow=true, Label="x", Parent=ax);
tc.verifyTrue(isvalid(p));
tc.verifyEqual(ax.View, v);
tc.verifyEqual(ax.NextPlot, np);
end

function testUsesCurrentAxesByDefault(tc)
h = plotAngleArc3d([1 0 0], [1 1 0]);
tc.verifyEqual(h.Parent, tc.TestData.ax);
end

function testParentOption(tc)
other = axes(figure("Visible", "off"));
cleanup = onCleanup(@() close(other.Parent));
% Make the fixture axes current without making its figure visible.
set(groot, "CurrentFigure", tc.TestData.fig);
tc.TestData.fig.CurrentAxes = tc.TestData.ax;
[h, hl, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Label="a", Arrow=true, ...
    Parent=other);
tc.verifyEqual(h.Parent, other);
tc.verifyEqual(hl.Parent, other);
tc.verifyEqual(ha.Parent, other);
tc.verifyEmpty(tc.TestData.ax.Children);
end

function testHgtransformParent(tc)
g = hgtransform(tc.TestData.ax);
[h, hl, ~, ha] = plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, Label="a", Parent=g);
tc.verifySameHandle(h.Parent, g);
tc.verifySameHandle(hl.Parent, g);
tc.verifySameHandle(ha.Parent, g);
delete(g);                       % removes arc, arrowhead and label together
tc.verifyEmpty(tc.TestData.ax.Children);
end

% ---- Degenerate cases ----------------------------------------------------
function testAntiparallelWarnsAndDrawsHalfCircle(tc)
R = 0.3;
h = tc.verifyWarning(@() plotAngleArc3d([1 0 0], [-2 0 0], Parent=tc.TestData.ax), ...
    "plotAngleArc3d:undefinedPlane");
tc.verifyEqual(polylineLength(arcPoints(h)), R*pi, RelTol=1e-3);
end

function testAntiparallelIn2DStaysInPlane(tc)
h = tc.verifyWarning(@() plotAngleArc3d([1 1], [-1 -1], Parent=tc.TestData.ax), ...
    "plotAngleArc3d:undefinedPlane");
tc.verifyEqual(h.ZData, zeros(size(h.ZData)), AbsTol=1e-12);
end

function testParallelWarnsAndDrawsNothing(tc)
[h, hl] = tc.verifyWarning(@() plotAngleArc3d([1 2 3], [2 4 6], ...
    Label="x", Parent=tc.TestData.ax), "plotAngleArc3d:zeroAngle");
tc.verifyEmpty(h);
tc.verifyEmpty(hl);
tc.verifyEmpty(tc.TestData.ax.Children);
end

function testParallelReflexIsFullCircle(tc)
R = 0.3;
h = tc.verifyWarning(@() plotAngleArc3d([0 0 1], [0 0 3], Reflex=true, ...
    Parent=tc.TestData.ax), "plotAngleArc3d:undefinedPlane");
tc.verifyEqual(polylineLength(arcPoints(h)), 2*pi*R, RelTol=1e-3);
end

function testCollinearWarningAdvice(tc)
% Normal settles opposite vectors, but it cannot help with a full circle.
msg = lastWarningOf(@() plotAngleArc3d([1 0 0], [-1 0 0], Parent=tc.TestData.ax));
tc.verifySubstring(msg, "Normal");
[msg, id] = lastWarningOf(@() plotAngleArc3d([1 0 0], [2 0 0], Reflex=true, ...
    Parent=tc.TestData.ax));
tc.verifyEqual(id, 'plotAngleArc3d:undefinedPlane');
tc.verifyFalse(contains(msg, "Normal"));
end

function testNearlyRightAngleWithinTolerance(tc)
h = plotAngleArc3d([1 0 0], [1e-12 1 0], Parent=tc.TestData.ax);
tc.verifyNumElements(h.XData, 3);
end

function testNearlyAntiparallelUsesFallbackPlane(tc)
% A sine of 1e-11 is round-off territory: use the documented fallback
% plane (+z normal here) instead of a plane made of noise. The tilt in V2
% makes the "noise" plane differ from the fallback: with it, the middle of
% the arc would rise to z = 0.21.
R = 0.3;
h = tc.verifyWarning(@() plotAngleArc3d([1 0 0], [-1 1e-11 1e-11], ...
    Parent=tc.TestData.ax), "plotAngleArc3d:undefinedPlane");
tc.verifyEqual(h.ZData, zeros(size(h.ZData)), AbsTol=1e-15);
tc.verifyEqual(polylineLength(arcPoints(h)), R*pi, RelTol=1e-3);
end

function testNearlyParallelIsZeroAngle(tc)
h = tc.verifyWarning(@() plotAngleArc3d([1 0 0], [1 1e-11 0], ...
    Parent=tc.TestData.ax), "plotAngleArc3d:zeroAngle");
tc.verifyEmpty(h);
end

function testParallelWarnsOnlyZeroAngle(tc)
import matlab.unittest.constraints.IssuesWarnings
tc.verifyThat(@() plotAngleArc3d([1 2 3], [2 4 6], Parent=tc.TestData.ax), ...
    IssuesWarnings({'plotAngleArc3d:zeroAngle'}, "Exactly", true));
end

function testOrdinaryCallsAreWarningFree(tc)
ax = tc.TestData.ax;
tc.verifyWarningFree(@() plotAngleArc3d([1 0 0], [1 1 0], Parent=ax));
tc.verifyWarningFree(@() plotAngleArc3d([1 0 0], [0 1 0], Reflex=true, Parent=ax));
tc.verifyWarningFree(@() plotAngleArc3d([1 0 0], [0 1 0], Normal=[0 0 -1], ...
    Arrow=true, Label="a", Parent=ax));
end

% ---- Input errors --------------------------------------------------------
function testZeroVectorErrors(tc)
tc.verifyError(@() plotAngleArc3d([0 0 0], [1 0 0], Parent=tc.TestData.ax), ...
    "plotAngleArc3d:zeroVector");
end

function testWrongSizeErrors(tc)
tc.verifyError(@() plotAngleArc3d([1 0 0 0], [1 0 0], Parent=tc.TestData.ax), ...
    "plotAngleArc3d:badSize");
tc.verifyError(@() plotAngleArc3d([1 0 0], [1 1 0], Origin=[1 2 3 4], ...
    Parent=tc.TestData.ax), "plotAngleArc3d:badSize");
end

function testReflexWithNormalErrors(tc)
tc.verifyError(@() plotAngleArc3d([1 0 0], [0 1 0], Reflex=true, Normal=[0 0 1], ...
    Parent=tc.TestData.ax), "plotAngleArc3d:conflictingOptions");
end

function testVectorAlongNormalErrors(tc)
tc.verifyError(@() plotAngleArc3d([0 0 1], [0 1 0], Normal=[0 0 1], ...
    Parent=tc.TestData.ax), "plotAngleArc3d:parallelToNormal");
end

function testInvalidRadiusErrors(tc)
tc.verifyError(@() plotAngleArc3d([1 0 0], [0 1 0], Radius=-1, ...
    Parent=tc.TestData.ax), "MATLAB:validators:mustBePositive");
end

function testNumPointsBelowTwoErrors(tc)
tc.verifyError(@() plotAngleArc3d([1 0 0], [1 1 0], NumPoints=1, ...
    Parent=tc.TestData.ax), "MATLAB:validators:mustBeGreaterThanOrEqual");
end

function testDataPropertiesRejected(tc)
ax = tc.TestData.ax;
tc.verifyError(@() plotAngleArc3d([1 0 0], [1 1 0], XData=[0 1], Parent=ax), ...
    "plotAngleArc3d:dataProperty");
tc.verifyError(@() plotAngleArc3d([1 0 0], [1 1 0], ZData=[0 1], Parent=ax), ...
    "plotAngleArc3d:dataProperty");
tc.verifyEmpty(ax.Children);
end

function testPlotOnlyPropertyRejected(tc)
% XDataSource exists on PLOT lines but not on LINE objects: it is refused
% and nothing is drawn. (This does not prove where it is refused, since
% LINE would also refuse it.)
ax = tc.TestData.ax;
tc.verifyError(@() plotAngleArc3d([1 0 0], [1 1 0], XDataSource="x", Parent=ax), ...
    ?MException);
tc.verifyEmpty(ax.Children);
end

function testWrongLabelPropertyLeavesNothingBehind(tc)
ax = tc.TestData.ax;
tc.verifyError(@() plotAngleArc3d([1 0 0], [1 1 0], Arrow=true, Label="x", ...
    LabelProperties={'FontSze', 14}, Parent=ax), ?MException);
tc.verifyEmpty(ax.Children);
end

function testNormalMustBeEmptyOrVector(tc)
ax = tc.TestData.ax;
tc.verifyError(@() plotAngleArc3d([1 0 0], [0 1 0], Normal=eye(3), Parent=ax), ...
    ?MException);
tc.verifyEmpty(ax.Children);
tc.verifyWarningFree(@() plotAngleArc3d([1 0 0], [0 1 0], Normal=[], Parent=ax));
end
