# Better Slopes

Rebuilds OpenSkiMap's slope colouring for ski runs on USGS 3DEP 1 m lidar and publishes a
clickable trail map at https://better-slopes.github.io/ (GitHub Pages, `main`, repo root).
Breckenridge is the first resort. Method and rebuild steps: `pipeline/README.md`.

## Project rules

- Colour scale for our own (lidar) views, by grade = drop ÷ horizontal distance:
  Grey <5% · Green 5–25% · Blue 25–40% · Black 40–75% · **Red ≥75%** (the Red rule is ours).
  Keep it in `UPDATED_SCALE` in `pipeline/build_area.py` and `pipeline/build_run.py`.
- Default lidar grading: a 25 m window sliding 1 m at a time along OpenSkiMap's run line
  (`WINDOW` in `pipeline/build_area.py`; was 10 m until the user chose 25 m), elevation read
  from the raw 1 m DEM. Not fixed steps (leftover end steps mislead).
- The "OpenSkiMap" view must reproduce openskimap.org exactly: use its stored elevation profile
  from api.openskimap.org and the ported method in `pipeline/openskimap_method.py`, on
  OpenSkiMap's own North American scale (Black to 100%, Orange above). Do not apply Red there.

## Facts established so far

- OpenSkiMap's elevation source (Mapterhorn tiles) is built from the same USGS 2016 lidar; its
  stored profiles match the lidar within 2.8 m (1.0 m median) at Breckenridge. Differences
  come from grading (25 m steps, pair merging, along-line only), not from the data.
- USGS project CO_Central_Western_2016 is the newest 1 m survey over Breckenridge. The top of
  Wirepatch was flown 8 Sep 2016 (from LAZ GPS time); other flight dates are unconfirmed.
- About 80 Breckenridge runs (Imperial, Peak 6–10 bowls and chutes) have no ski area in
  OpenSkiMap; the site keeps them and flags them "not linked".

## Working notes

- Hosts the pipeline needs: prd-tnm.s3.amazonaws.com (USGS DEM tiles), api.openskimap.org,
  overturemaps-us-west-2.s3.amazonaws.com; optional tiles.mapterhorn.com and
  rockyweb.usgs.gov (LAZ point clouds; rate-limits bulk downloads with HTTP 429).
- Python deps: numpy scipy rasterio pyproj shapely pillow pyarrow (laspy[lazrs] for LAZ).
- Data files derived from OpenStreetMap are ODbL; keep the attribution and licence notes on
  the page and in README.md.
