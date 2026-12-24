# Changelog

## 2.2.0 — 2026-12-24

### Changed
- The default `Radius` is now 0.3 times the length of the shorter vector instead of
  a fixed 0.3, so the arc is visible whatever the units. Nothing changes when the
  shorter vector has length 1; otherwise pass `Radius=0.3` for the previous size.
- Angles within 0.001 rad (about 0.06°) of 90° get the right-angle square. The limit
  was 1e-8 rad, so perpendicular vectors rounded to a few decimals got an arc.

### Fixed
- With `Normal`, vectors less than about 1e-9 rad apart now count as the same
  direction, as documented. On one side of `v1` they gave a full circle.
- The arrowhead is drawn on arcs that have markers but no line.
- An error in `LabelProperties` no longer leaves an unlabeled arc behind.
- The warning for vectors in the same direction with `Reflex=true` no longer
  recommends `Normal`, which cannot be combined with `Reflex`.

### Documentation
- How to delete the arc, arrowhead and label together.
- "Upgrading from 1.x" now mentions that the arrowhead of a reflex angle is at `v2`
  and that labels are centered.
- "Open in MATLAB Online" button in the README; it opens the demo script.
- Demo: labels no longer touch the lines. The README figure is redrawn.

### Tests
- 7 new tests (65 in all), one for each change above and one for a legend that
  exists before the arc is drawn.

## 2.1.1 — 2026-12-04

### Fixed
- The arrowhead no longer copies the arc's callbacks (`CreateFcn`, `DeleteFcn`,
  `ButtonDownFcn`), so a `CreateFcn` no longer runs twice. Other line properties,
  including `Tag` and `Visible`, still apply to both.
- `Normal` must be empty or a vector; a matrix is refused up front.

### Documentation
- Version number in the help text.
- Notes on almost-parallel vectors (within about 1e-9 rad), parallel vectors with
  `Reflex=true`, and `NumPoints` on the right-angle square.
- Clearer "Upgrading from 1.x" table.

### Tests
- Tighter arrowhead checks against the exact tangent; checks with a non-zero
  `Origin`, an `hgtransform` parent, `Tag`/`Visible` propagation, and an unchanged
  view and hold state.

## 2.1.0 — 2026-12-03

### Changed
- The arrowhead is now a separate line object, returned as a fourth output
  `hArrow`. It keeps the arc's color and width but is always solid and has no
  markers, so it no longer looks broken on dashed or dotted arcs. It is left out
  of legends. `hArc` now holds only the arc.
- Vectors within about 1e-9 of being collinear are treated as collinear, so they
  get the documented fallback plane and warning instead of a plane computed from
  round-off.

### Fixed
- Line options are now checked against `line` objects (what the function draws)
  rather than `plot` lines. Options that only `plot` lines have, such as
  `XDataSource` (and `SeriesIndex` before R2023b), are refused up front instead of
  crashing inside `line`.
- `XData`, `YData` and `ZData` are refused with a clear error instead of silently
  replacing the arc.
- With `Normal`, the zero-angle warning now says that the projections coincide,
  rather than that the vectors point in the same direction.

### Documentation
- Notes on `axis equal`, log-scale axes, app `UIAxes` and dark figure themes.
- `LabelOffset` for the right-angle square is measured from its outer corner.

### Tests
- 22 new tests (54 in all): arrowhead direction on arcs, squares and reflex angles; default
  arrow size; `Normal` at exactly 90° and near 360°; label types and positions;
  tolerance boundaries; warnings that must not fire; rejected options.

## 2.0.0 — 2026-11-17

Complete rewrite. **The calling syntax has changed**; see
[Upgrading from 1.x](README.md#upgrading-from-1x).

### Changed
- Name-value interface: `plotAngleArc3d(v1, v2, Radius=0.5, Label="\theta", ...)`
  replaces the nine positional inputs.
- `WhichAngle = -1` (concave) is now `Reflex=true`.
- Any line property (`Color`, `LineWidth`, `LineStyle`, `DisplayName`, ...) is
  passed directly instead of an `ArcStyle` cell array.
- Outputs are now `[hArc, hLabel, labelPos]`. The arrowhead is part of the arc's
  line object, so it shares its style and is deleted with it.
- On a reflex angle the arrowhead now points at `v2`, as it does on the minor angle.
- The default arrowhead size is proportional to `Radius`, so it looks the same at
  any scale.
- Drawing uses `line` and `text`: the `hold` state and the view are not changed.
- Requires MATLAB R2021a or later.

### Added
- `Normal` option: sets the direction of rotation, so angles from 0 to 360 degrees
  can be drawn, and settles which side to draw for opposite vectors.
- `Parent` option to draw into specific axes.
- `RightAngleMarker`, `NumPoints`, `ArrowSize`, `LabelOffset` options.
- 2D vectors are accepted.
- Unit tests and a demo script.

### Fixed
- `ArrowedAngle = 0` caused an error.
- With `hold off`, drawing the arrowhead erased the arc.
- The size check accepted vectors with the wrong number of elements.
- Parallel or opposite vectors could leave the angle undefined, and vectors along
  the z-axis gave a degenerate plane.
- A 270-degree angle between perpendicular vectors was drawn as a right-angle square.
- An empty text object was created when no label was given.

## 1.0.1 — 2023

Original release on
[MATLAB File Exchange](https://www.mathworks.com/matlabcentral/fileexchange/127654-plot-any-three-dimensional-3d-angle).
