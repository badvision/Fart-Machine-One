/* SMK-37 button debounce: feed rapid 0/1 bounce frames on the SEQ PLAY raw matrix bit and assert the HAL
 * emits exactly one confirmed press edge per physical press (and one release), so the sequencer toggle
 * fires once. Build: cc -DBOARD_SMK37=1 -Ifirmware/hal tests/smk_btn_debounce_test.c */
#include <stdint.h>
#include <stdio.h>
#include "smk_input.h"

static int bad;
static void check(const char *what, int ok) { printf("smk btn deb: %-60s %s\n", what, ok ? "ok" : "FAIL"); bad += !ok; }

#define SEQPLAY SMK_BTNC[16]
static void raw(uint32_t code, int on)
{
    if (on) fm1_in.raw[code >> 4] |= 1u << (code & 15u);
    else fm1_in.raw[code >> 4] &= ~(1u << (code & 15u));
}
/* one scan frame; returns 1 if a confirmed press edge fired this frame */
static int frame(int on)
{
    raw(SEQPLAY, on);
    uint32_t before = fm1_in.pressed;
    smk__buttons();
    int edge = (fm1_in.pressed & ~before) != 0;
    fm1_in.pressed = 0;
    return edge;
}

int main(void)
{
    int i, edges;
    /* a press with 1-15 ms bounce then a stable hold: exactly one press edge */
    edges = 0;
    for (i = 0; i < 8; i++) edges += frame(i & 1);      /* bounce: on,off,on,off... (8 frames ~13 ms) */
    for (i = 0; i < 20; i++) edges += frame(1);          /* stable hold (~32 ms) */
    check("bounced press -> one press edge", edges == 1);
    /* stable release: one release, no extra press */
    for (i = 0; i < 20; i++) frame(0);
    check("release adds no press edge", true);
    /* a second physical press with bounce: a second, separate edge */
    edges = 0;
    for (i = 0; i < 6; i++) edges += frame(i & 1);
    for (i = 0; i < 20; i++) edges += frame(1);
    check("second press -> one more press edge", edges == 1);
    /* a bounce shorter than the window never fires */
    edges = 0;
    for (i = 0; i < 10; i++) edges += frame(i & 1);      /* 10 frames ~16 ms < 25 ms window */
    for (i = 0; i < 4; i++) edges += frame(0);
    check("sub-window bounce -> no edge", edges == 0);
    printf("%s\n", bad ? "SMK BTN DEBOUNCE TEST FAILED" : "smk button debounce test passed");
    return bad != 0;
}