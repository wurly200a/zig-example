#pragma once
#include <stdint.h>

typedef struct hello_ctx hello_ctx;   // 中身は隠す（opaque）

hello_ctx* hello_create(uint32_t seed);
void       hello_destroy(hello_ctx* ctx);
uint32_t   hello_next(hello_ctx* ctx);
