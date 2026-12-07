/* ════════════════════════════════════════════════════════════════════
 * btd700 — non-interactive CLI for the Sennheiser BTD 700 dongle
 * NEW: replaces `echo '4\nq\n' | nix run $BTD700` (piping keys into the
 * upstream demo menu). Built on the upstream libbtd700ctl.
 *
 *   btd700 connect [secs]   reconnect the paired headset (HDB 630), wait until up
 *   btd700 disconnect       drop the headset link
 *   btd700 status           one line: dongle state, mode, codec
 *   btd700 info             full device report
 *   btd700 mode hq|gaming|broadcast
 *   btd700 codec sbc|aptx|aptx-adaptive|aptx-lossless|aptx-lite|lc3
 *
 * Exit codes: 0 ok, 1 dongle error / timeout, 2 usage, 3 dongle not plugged in.
 * ════════════════════════════════════════════════════════════════════ */
#include <btd700/btd700_c.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

/* ── Helpers ───────────────────────────────────────────────────────── */
static btd700_driver_t* drv;

static void sleep_ms(long ms) {
    struct timespec ts = { ms / 1000, (ms % 1000) * 1000000L };
    nanosleep(&ts, NULL);
}

static int fail(const char* what, btd700_error_t err) {
    fprintf(stderr, "btd700: %s: %s\n", what, btd700_error_string(err));
    return err == BTD700_ERR_DEVICE_NOT_FOUND ? 3 : 1;
}

static int connected(btd700_dongle_state_t s) {
    return s == BTD700_STATE_CONNECTED || s == BTD700_STATE_STREAMING_AUDIO ||
           s == BTD700_STATE_STREAMING_VOICE;
}

static const char* codec_names[] = {
    "sbc", "aptx", "aptx-adaptive", "aptx-lossless", "aptx-lite", "lc3",
};
#define N_CODECS (int)(sizeof(codec_names) / sizeof(codec_names[0]))

static const char* active_codec(void) {
    uint16_t mask = 0;
    if (btd700_driver_active_codec(drv, &mask) != BTD700_OK) return "?";
    for (int i = 0; i < N_CODECS; i++)
        if (mask & (1u << i)) return btd700_codec_string((btd700_codec_t)i);
    return "none";
}

/* ── Commands ──────────────────────────────────────────────────────── */
static int cmd_status(void) {
    btd700_dongle_state_t st;
    btd700_audio_config_t cfg;
    btd700_error_t err = btd700_driver_state(drv, &st);
    if (err != BTD700_OK) return fail("state", err);
    err = btd700_driver_audio_config(drv, &cfg);
    if (err != BTD700_OK) return fail("audio config", err);
    printf("%s, %s, %s\n", btd700_dongle_state_string(st),
           btd700_audio_mode_string(cfg.mode), active_codec());
    return 0;
}

/* connect: already up → done; else trigger and poll until connected or timeout */
static int cmd_connect(int secs) {
    btd700_dongle_state_t st = BTD700_STATE_NONE;
    btd700_error_t err = btd700_driver_state(drv, &st);
    if (err != BTD700_OK) return fail("state", err);
    if (connected(st)) { printf("already connected\n"); return 0; }

    err = btd700_driver_trigger_connect(drv);
    if (err != BTD700_OK) return fail("connect", err);

    for (int waited = 0; waited < secs * 1000; waited += 250) {
        sleep_ms(250);
        if (btd700_driver_state(drv, &st) == BTD700_OK && connected(st)) {
            printf("connected\n");
            return 0;
        }
    }
    fprintf(stderr, "btd700: headset did not connect within %d s "
                    "(is it on and in range?)\n", secs);
    return 1;
}

static int cmd_disconnect(void) {
    btd700_error_t err = btd700_driver_trigger_disconnect(drv);
    return err == BTD700_OK ? (printf("disconnected\n"), 0) : fail("disconnect", err);
}

static int cmd_info(void) {
    btd700_device_info_t info;
    btd700_firmware_version_t fw;
    btd700_audio_quality_t q;
    uint16_t supported = 0;
    if (btd700_driver_device_info(drv, &info) == BTD700_OK)
        printf("Device     : %s %s (serial %s)\n", info.manufacturer, info.product, info.serial);
    if (btd700_driver_firmware_version(drv, &fw) == BTD700_OK)
        printf("Firmware   : %u.%u.%u\n", fw.major, fw.minor, fw.build);
    if (btd700_driver_audio_quality(drv, &q) == BTD700_OK)
        printf("Quality    : %s / %s\n", btd700_audio_frequency_string(q.frequency),
               btd700_audio_resolution_string(q.resolution));
    if (btd700_driver_supported_codecs(drv, &supported) == BTD700_OK) {
        printf("Codecs     :");
        for (int i = 0; i < N_CODECS; i++)
            if (supported & (1u << i)) printf(" %s", codec_names[i]);
        printf("\n");
    }
    printf("Status     : ");
    return cmd_status();
}

static int cmd_mode(const char* m) {
    btd700_audio_mode_t mode;
    if      (!strcmp(m, "hq"))        mode = BTD700_AUDIO_MODE_HIGH_QUALITY;
    else if (!strcmp(m, "gaming"))    mode = BTD700_AUDIO_MODE_GAMING;
    else if (!strcmp(m, "broadcast")) mode = BTD700_AUDIO_MODE_BROADCAST;
    else { fprintf(stderr, "btd700: mode must be hq, gaming or broadcast\n"); return 2; }

    btd700_audio_config_t cfg;   /* keep the current transport */
    btd700_error_t err = btd700_driver_audio_config(drv, &cfg);
    if (err != BTD700_OK) return fail("audio config", err);
    err = btd700_driver_set_audio_mode(drv, mode, cfg.transport);
    return err == BTD700_OK ? cmd_status() : fail("set mode", err);
}

static int cmd_codec(const char* name) {
    for (int i = 0; i < N_CODECS; i++) {
        if (strcmp(name, codec_names[i])) continue;
        btd700_error_t err = btd700_driver_set_codec(drv, (btd700_codec_t)i);
        return err == BTD700_OK ? cmd_status() : fail("set codec", err);
    }
    fprintf(stderr, "btd700: unknown codec '%s'\n", name);
    return 2;
}

/* ── Main ──────────────────────────────────────────────────────────── */
static int usage(void) {
    fprintf(stderr,
        "usage: btd700 connect [secs] | disconnect | status | info\n"
        "              mode hq|gaming|broadcast\n"
        "              codec sbc|aptx|aptx-adaptive|aptx-lossless|aptx-lite|lc3\n");
    return 2;
}

int main(int argc, char** argv) {
    if (argc < 2) return usage();
    const char* cmd = argv[1];

    btd700_error_t err = btd700_driver_create(&drv);
    if (err != BTD700_OK) return fail("init", err);
    err = btd700_driver_connect(drv);   /* opens the dongle's HID device */
    if (err != BTD700_OK) { btd700_driver_destroy(drv); return fail("open dongle", err); }

    int rc;
    if      (!strcmp(cmd, "connect"))    rc = cmd_connect(argc > 2 ? atoi(argv[2]) : 15);
    else if (!strcmp(cmd, "disconnect")) rc = cmd_disconnect();
    else if (!strcmp(cmd, "status"))     rc = cmd_status();
    else if (!strcmp(cmd, "info"))       rc = cmd_info();
    else if (!strcmp(cmd, "mode")  && argc > 2) rc = cmd_mode(argv[2]);
    else if (!strcmp(cmd, "codec") && argc > 2) rc = cmd_codec(argv[2]);
    else rc = usage();

    btd700_driver_disconnect(drv);
    btd700_driver_destroy(drv);
    return rc;
}
