# Better Slopes

https://better-slopes.github.io/

A clickable trail map of Breckenridge. Every downhill run is drawn on USGS 1 m lidar relief;
click one to compare OpenSkiMap's slope colours with the same elevation data graded with a
10 m window that slides 1 m at a time.

Colour scale (grade = drop ÷ distance): Grey under 5% · Green 5–25% · Blue 25–40% ·
Black 40–75% · Red 75% and over.

## Layout

- Repo root: the published site (`index.html`, `map.webp`, `index.json`, `runs_*.json`), served by GitHub Pages from `main`.
- `pipeline/`: the scripts that build it; see [pipeline/README.md](pipeline/README.md).
- `data/`: inputs: run and lift lines from Overture Maps and OpenSkiMap's run records. The lidar mosaic is downloaded from USGS on demand and not committed.

## Data and licences

- Elevation: USGS 3DEP 1 m DEM (project CO_Central_Western_2016), public domain.
- Runs and lifts: © OpenStreetMap contributors, via api.openskimap.org and Overture Maps.
  The data files here (`index.json`, `runs_*.json`, `data/`) are derived from OpenStreetMap and are
  available under the [Open Database License](https://opendatacommons.org/licenses/odbl/).
