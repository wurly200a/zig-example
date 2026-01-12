#include <stdint.h>
#include <stddef.h>

typedef void (*value_cb)(uint32_t value, void *user);

static uint32_t xorshift32(uint32_t *s) {
    uint32_t x = *s;
    x ^= x << 13;
    x ^= x >> 17;
    x ^= x << 5;
    *s = x;
    return x;
}

// ★これが Zig から参照されるシンボル（static を付けない）
void produce_values(uint32_t seed, size_t n, value_cb cb, void *user) {
    if (!cb) return;
    uint32_t s = (seed == 0) ? 1 : seed;
    for (size_t i = 0; i < n; i++) {
        cb(xorshift32(&s), user);
    }
}
