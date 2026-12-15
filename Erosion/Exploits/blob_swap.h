//
//  blob_swap.h
//  blobswap
//
//  Created by ruter on 12.12.26.
//

#import <Foundation/Foundation.h>

extern int64_t sandbox_extension_consume(const char *token);
extern char *sandbox_extension_issue_file(const char *extension_class, const char *path, uint32_t flags);

bool bs_grant(const char *target);
void bs_set_carrier(NSData *bm);
