# Pipeline: run slopes on 1 m lidar

Rebuilds OpenSkiMap's slope colouring for a ski run on USGS 3DEP 1 m bare-earth lidar,
and puts it beside OpenSkiMap's own result.

## Colour scale (the rule for this project)

Grade is drop ÷ horizontal distance.

| Colour | Grade | Roughly |
|---|---|---|
| Grey | under 5% | under 3° |
| Green | 5–25% | 3–14° |
| Blue | 25–40% | 14–22° |
| Black | 40–75% | 22–37° |
| **Red** | **75% and over** | **37° and steeper** |

This is OpenSkiMap's North American downhill scale with one change: anything at 75% or more
is Red. OpenSkiMap itself keeps Black up to 100% and uses Orange above that; the "OpenSkiMap"
panel still uses OpenSkiMap's own scale so it matches openskimap.org. The rule lives in
`UPDATED_SCALE` in `build_area.py` and `build_run.py`.

## Method

- **OpenSkiMap panel**: the run's stored elevation profile from
  `api.openskimap.org/features/openskimap/<id>.geojson`, graded the way openskimap.org does it
  (`openskimap_method.py`): one grade per ~25 m step, then neighbouring steps merged in pairs,
  keeping the harder grade, until at most 50 remain.
- **Updated panel, default**: a 25 m window sliding 1 m at a time (`WINDOW` in `build_area.py`). Each metre of the run is
  graded by the drop across the 25 m centred on it (clamped to a full 25 m at both ends),
  with elevation read from the raw 1 m lidar along OpenSkiMap's run line. No merging.
- **Fall line at the line**: slope magnitude of the lidar after a Gaussian blur (σ 2.5 m),
  every 5 m along the line.
- **Steepest within 12 m**: slope magnitude (σ 1.5 m blur), the maximum of 13 points across
  a 24 m band centred on the line, every 5 m. An upper bound, not where people ski.

## One run on its own (`build_run.py`)

```bash
curl -s -o data/osk/<id>.geojson https://api.openskimap.org/features/openskimap/<id>.geojson
```

```bash
python3 pipeline/build_run.py data <id> <slug> "<label>" out
```

Needs `numpy scipy rasterio pyproj shapely pillow`. The lidar tiles come from
`prd-tnm.s3.amazonaws.com` (USGS project `CO_Central_Western_2016`, the newest USGS survey
over Breckenridge); other resorts need their own 3DEP project name in `build_run.py` and `build_area.py`.
The lidar is cached as `data/*.tif` (git-ignored) and re-downloaded when missing.

## Whole-resort trail map (`build_area.py`)

The site at the repo root (`index.html`) is a clickable trail map of every downhill run,
drawn on lidar relief. Clicking a run opens the OpenSkiMap-vs-lidar comparison. Inputs live in
`data/` and are committed: `data/ov_breck.json` (run and lift lines) and
`data/osk/all/*.geojson` (OpenSkiMap records). To refresh them and rebuild, from the repo root:

1. List run and lift lines from Overture Maps (OSM data) inside the resort's box:

   ```bash
   python3 pipeline/fetch_overture.py data/ov_breck.json
   ```

2. Fetch each run's OpenSkiMap record by OSM way (skips ones already in `data/osk/all/`):

   ```bash
   pipeline/fetch_openskimap.sh data
   ```

3. Rebuild the map image, run index and per-run chart data at the repo root:

   ```bash
   python3 pipeline/build_area.py data .
   ```

Runs west of `WEST_LIMIT` (Copper Mountain) are left out. Runs that OpenSkiMap does not link to
the ski area are kept and flagged. Area runs (polygons) have no OpenSkiMap profile, so the site
shows the lidar slope distribution over the area instead.
