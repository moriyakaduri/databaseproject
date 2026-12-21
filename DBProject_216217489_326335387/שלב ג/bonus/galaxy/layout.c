/* 3D force-directed layout (Fruchterman-Reingold with exact O(n^2) repulsion).
 *
 * usage: layout <input> <output> <iterations> <start temperature> <gravity>
 * input:  "n m", then n lines "x y z", then m lines "i j weight"
 * output: n lines "x y z"
 * The ideal edge length is 1. Positions start where the input puts them, so a
 * second run can continue from the first one (the integration morph).
 */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    if (argc != 6) {
        fprintf(stderr, "usage: %s input output iterations temperature gravity\n", argv[0]);
        return 2;
    }
    FILE *in = fopen(argv[1], "r");
    if (!in) { perror(argv[1]); return 1; }
    int iterations = atoi(argv[3]);
    float t0 = (float)atof(argv[4]), gravity = (float)atof(argv[5]);
    int n, m;
    if (fscanf(in, "%d %d", &n, &m) != 2) return 1;
    float *p = malloc(sizeof(float) * 3 * n), *d = malloc(sizeof(float) * 3 * n);
    int *ea = malloc(sizeof(int) * m), *eb = malloc(sizeof(int) * m);
    float *ew = malloc(sizeof(float) * m);
    for (int i = 0; i < n; i++)
        if (fscanf(in, "%f %f %f", &p[3 * i], &p[3 * i + 1], &p[3 * i + 2]) != 3) return 1;
    for (int e = 0; e < m; e++)
        if (fscanf(in, "%d %d %f", &ea[e], &eb[e], &ew[e]) != 3) return 1;
    fclose(in);

    for (int it = 0; it < iterations; it++) {
        float t = t0 * (1.0f - (float)it / iterations) + 0.002f;
        for (int i = 0; i < 3 * n; i++) d[i] = 0;
        /* repulsion k^2 / r between every pair */
        for (int i = 0; i < n; i++) {
            float xi = p[3 * i], yi = p[3 * i + 1], zi = p[3 * i + 2];
            float dx_i = 0, dy_i = 0, dz_i = 0;
            for (int j = i + 1; j < n; j++) {
                float dx = xi - p[3 * j], dy = yi - p[3 * j + 1], dz = zi - p[3 * j + 2];
                float r2 = dx * dx + dy * dy + dz * dz + 1e-4f;
                float f = 1.0f / r2;              /* (k^2 / r) / r */
                dx_i += dx * f; dy_i += dy * f; dz_i += dz * f;
                d[3 * j] -= dx * f; d[3 * j + 1] -= dy * f; d[3 * j + 2] -= dz * f;
            }
            d[3 * i] += dx_i; d[3 * i + 1] += dy_i; d[3 * i + 2] += dz_i;
        }
        /* attraction r^2 / k along every edge */
        for (int e = 0; e < m; e++) {
            int a = ea[e], b = eb[e];
            float dx = p[3 * a] - p[3 * b], dy = p[3 * a + 1] - p[3 * b + 1], dz = p[3 * a + 2] - p[3 * b + 2];
            float r = sqrtf(dx * dx + dy * dy + dz * dz) + 1e-6f;
            float f = r * ew[e];                  /* (r^2 / k) / r */
            d[3 * a] -= dx * f; d[3 * a + 1] -= dy * f; d[3 * a + 2] -= dz * f;
            d[3 * b] += dx * f; d[3 * b + 1] += dy * f; d[3 * b + 2] += dz * f;
        }
        /* gentle pull to the origin, then move at most t */
        for (int i = 0; i < n; i++) {
            float *q = &p[3 * i], *v = &d[3 * i];
            v[0] -= gravity * q[0]; v[1] -= gravity * q[1]; v[2] -= gravity * q[2];
            float len = sqrtf(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]) + 1e-9f;
            float s = (len < t ? len : t) / len;
            q[0] += v[0] * s; q[1] += v[1] * s; q[2] += v[2] * s;
        }
    }

    FILE *out = fopen(argv[2], "w");
    if (!out) { perror(argv[2]); return 1; }
    for (int i = 0; i < n; i++) fprintf(out, "%.5f %.5f %.5f\n", p[3 * i], p[3 * i + 1], p[3 * i + 2]);
    fclose(out);
    return 0;
}
