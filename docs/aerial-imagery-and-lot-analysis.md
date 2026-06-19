# Aerial Imagery & Lot Analysis

## Status: Under-explored — needs visual review

## Purpose

For each property, use satellite/aerial imagery to assess:
- What borders the lot (forest, other houses, commercial, vacant land, school, park?)
- Lot shape, grading, and drainage patterns
- Sun exposure and orientation (which direction does the house face?)
- Neighbouring property condition and density
- Access roads, paths, trails
- Any visible issues (standing water, erosion, large trees near foundation)

## Data Sources

### Regional District Orthophotos (High Resolution)
- Most BC regional districts publish a public ArcGIS map viewer with an orthophoto
  layer (and often a download app) — find your regional district's GIS portal.
- These commonly include: 1m DEM, hillshade, LiDAR `.las` files, 1m contours, and
  high-res orthophotos.
- *Example (Columbia Shuswap Regional District):* `https://apps.csrd.bc.ca/maps/public`
  — toggle the orthophoto layer. Substitute your own regional district's portal.

### ParcelMap BC
- **URL:** https://parcelmapbc.ltsa.ca/
- Parcel boundaries overlaid on imagery. Good for seeing exactly where lot lines fall.

### Google Earth
- Historical imagery (see changes over time — useful for seeing what renovations/changes have been made)
- Street View (where available)
- 3D terrain view for grading/slope assessment

### iMapBC
- **URL:** https://www2.gov.bc.ca/gov/content/data/geographic-data-services/web-based-mapping/imapbc
- Multiple data layers overlaid on imagery: parcels, contours, ALR, flood zones, etc.

### Google Maps Street View
- Check for: driveway condition, street condition, visible exterior condition, neighbouring properties, traffic levels
- Historical Street View shows changes over time

## Per-Property Checklist

- [ ] View lot boundaries on ParcelMap BC — confirm lot size and shape
- [ ] Check regional-district orthophoto for rear boundary — what's behind the property?
- [ ] View on Google Earth with historical imagery slider — any changes to the lot or neighbours?
- [ ] Check Google Street View (and historical views if available)
- [ ] Review regional-district contour/DEM data — is the lot flat, sloped, or in a low area?
- [ ] Check sun orientation — which way does the house face? South-facing yard?
- [ ] Look at neighbouring lots — OCP/zoning designation for surrounding properties
- [ ] Check if any adjacent land is designated for future development in the OCP
