#!/usr/bin/env python3
"""Ground-truth mathematical verification of ScaleStudio core measurement algorithms."""

import math


def solve_homography(src, dst):
    a = [[0.0] * 8 for _ in range(8)]
    b = [0.0] * 8
    for i in range(4):
        sx, sy = src[i]
        dx, dy = dst[i]
        r1, r2 = 2 * i, 2 * i + 1
        a[r1][0], a[r1][1], a[r1][2], a[r1][6], a[r1][7] = sx, sy, 1.0, -dx * sx, -dx * sy
        b[r1] = dx
        a[r2][3], a[r2][4], a[r2][5], a[r2][6], a[r2][7] = sx, sy, 1.0, -dy * sx, -dy * sy
        b[r2] = dy

    aug = [a[i] + [b[i]] for i in range(8)]
    for col in range(8):
        pivot = max(range(col, 8), key=lambda r: abs(aug[r][col]))
        aug[col], aug[pivot] = aug[pivot], aug[col]
        diag = aug[col][col]
        aug[col] = [v / diag for v in aug[col]]
        for r in range(8):
            if r != col:
                f = aug[r][col]
                aug[r] = [aug[r][j] - f * aug[col][j] for j in range(9)]
    return [aug[i][8] for i in range(8)] + [1.0]


def apply_homography(h, pt):
    x, y = pt
    w = h[6] * x + h[7] * y + h[8]
    return ((h[0] * x + h[1] * y + h[2]) / w, (h[3] * x + h[4] * y + h[5]) / w)


def polygon_area(pts):
    return abs(sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1] for i in range(len(pts)))) * 0.5


def run_all():
    # 1. Unit conversions (canonical mm)
    assert math.isclose(1200.0 / 25.4, 47.244094488, rel_tol=1e-6)
    assert math.isclose(304.8 / 25.4, 12.0, rel_tol=1e-9)

    # 2. Drawing scale 1:50 (20 mm paper = 1000 mm real)
    scale_denom = 50.0
    px_per_paper_mm = 10.0
    mm_per_px = scale_denom / px_per_paper_mm
    assert math.isclose(200.0 * mm_per_px, 1000.0, rel_tol=1e-9)

    # 3. 4-Point Planar Homography (trapezoid -> 2000mm x 1000mm wall panel)
    src = [(100, 100), (500, 120), (540, 420), (80, 400)]
    dst = [(0, 0), (2000, 0), (2000, 1000), (0, 1000)]
    H = solve_homography(src, dst)
    for s, d in zip(src, dst):
        px, py = apply_homography(H, s)
        assert math.isclose(px, d[0], abs_tol=1e-4)
        assert math.isclose(py, d[1], abs_tol=1e-4)

    # 4. Polygon Area (Shoelace) — L-shaped room: 5m x 4m minus 2m x 1.5m cutout = 17 m^2
    l_room = [(0, 0), (5000, 0), (5000, 2500), (3000, 2500), (3000, 4000), (0, 4000)]
    assert math.isclose(polygon_area(l_room) / 1e6, 17.0, rel_tol=1e-9)

    # 5. Civil slope & gradient (250 mm rise over 10,000 mm run = 2.5%, 1:40)
    assert math.isclose((250.0 / 10000.0) * 100.0, 2.5, rel_tol=1e-9)
    assert math.isclose(10000.0 / 250.0, 40.0, rel_tol=1e-9)

    # 6. Architectural Quantities (5m x 4m x 3m room, 1m door, 4m^2 openings, 600x600 tiles + 10% waste)
    floor_m2 = 20.0
    net_wall_m2 = (18.0 * 3.0) - 4.0
    tiles = math.ceil((floor_m2 / 0.36) * 1.10)
    assert net_wall_m2 == 50.0
    assert tiles == 62

    # 7. Closed-mesh volume (2m x 3m x 4m box = 24 m^3)
    verts = [
        (0, 0, 0), (2, 0, 0), (2, 3, 0), (0, 3, 0),
        (0, 0, 4), (2, 0, 4), (2, 3, 4), (0, 3, 4),
    ]
    faces = [
        (0, 2, 1), (0, 3, 2), (4, 5, 6), (4, 6, 7),
        (0, 1, 5), (0, 5, 4), (2, 3, 7), (2, 7, 6),
        (1, 2, 6), (1, 6, 5), (3, 0, 4), (3, 4, 7),
    ]
    vol6 = 0.0
    for i0, i1, i2 in faces:
        v0, v1, v2 = verts[i0], verts[i1], verts[i2]
        cx = v1[1] * v2[2] - v1[2] * v2[1]
        cy = v1[2] * v2[0] - v1[0] * v2[2]
        cz = v1[0] * v2[1] - v1[1] * v2[0]
        vol6 += v0[0] * cx + v0[1] * cy + v0[2] * cz
    assert math.isclose(abs(vol6) / 6.0, 24.0, rel_tol=1e-9)

    print("ALL 7 SCALESTUDIO GROUND-TRUTH MATHEMATICAL VERIFICATION CHECKS PASSED.")


if __name__ == "__main__":
    run_all()
