// Link once against the previous static library (-DBASELINE) and once against
// the candidate. The Python driver validates the event stream outside the scan.
#include "BuildHunterFFI.h"
#include <stdio.h>
#include <string.h>
#include <time.h>

static struct timespec start;
static long long elapsed_us(void) {
    struct timespec now;
    clock_gettime(CLOCK_MONOTONIC, &now);
    return (now.tv_sec - start.tv_sec) * 1000000LL + (now.tv_nsec - start.tv_nsec) / 1000;
}

static void event(void *unused, const BHScanEvent *row, uint64_t parent) {
    (void)unused;
    if (row->event_type == 1) {
        printf("%lld D %llu %llu %.*s ", elapsed_us(), (unsigned long long)row->artifact_id,
               (unsigned long long)parent, (int)row->message_len, row->message);
        fwrite(row->path, 1, row->path_len, stdout);
        putchar(0);
    } else if (row->event_type == 2) {
        printf("%lld F %llu %llu %u", elapsed_us(), (unsigned long long)row->artifact_id,
               (unsigned long long)row->bytes, row->partial);
        putchar(0);
    } else if (row->event_type == 3) {
        fprintf(stderr, "Scan warning: %.*s\n", (int)row->message_len, row->message);
    }
}

#ifndef BASELINE
static void sizes(void *unused, const BHSizeUpdate *rows, size_t count) {
    (void)unused;
    long long us = elapsed_us();
    for (size_t i = 0; i < count; ++i) {
        printf("%lld P %llu %llu", us, (unsigned long long)rows[i].artifact_id,
               (unsigned long long)rows[i].bytes);
        putchar(0);
    }
}
#endif

int main(int argc, char **argv) {
    if (argc != 4) return 2;
    void *control = bh_scan_control_create();
    if (!control) return 3;
    bh_scan_control_set_profiling(control, 1);
    const uint8_t *path = (const uint8_t *)argv[1];
    clock_gettime(CLOCK_MONOTONIC, &start);
#ifdef BASELINE
    int result = bh_scan_git_v1(control, path, strlen(argv[1]), event, NULL);
#else
    int result = bh_scan_git_v2(control, path, strlen(argv[1]),
                                argv[2][0] == '1' ? BH_GIT_HYBRID : BH_GIT_DEPTH_FIRST,
                                event, argv[3][0] == '1' ? sizes : NULL, NULL);
#endif
    printf("%lld", elapsed_us());
    bh_scan_control_destroy(control);
    return result;
}
