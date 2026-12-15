//
//  bookmark.h
//  blobswap
//
//  Created by ruter on 12.12.26.
//

#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

bool bm_replace_fpid(const uint8_t *bm, size_t bm_len, const char *fpid, uint8_t **out_bm, size_t *out_len);
