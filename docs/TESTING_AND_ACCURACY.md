# Testing & Measurement Accuracy Validation

- **Automated Unit Tests (`test/`)**: Covers canonical unit conversions, fractional inch formatting, 2-point & 1:50 drawing calibration, 4-point planar homography, Shoelace polygon area, civil slopes, architectural finish quantities, DXF generation, and closed-mesh volume.
- **Ground-Truth Verification (`scripts/verify_algorithms.py`)**: Independently validates core geometric and quantity formulas against exact ground-truth benchmarks.
- **Accuracy Reporting Policy**: Never advertise unvalidated accuracy claims. Photo measurement accuracy depends on planarity and reference span length; live AR accuracy depends on LiDAR vs. ARCore Depth vs. monocular tracking. Every saved measurement stores its `MeasurementProvenance` and optional uncertainty percentage.
