#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <mach-o/dyld.h>
#include <dlfcn.h>
#include <stdint.h>
#include <string.h>

static void (*originalHeader)(id, SEL, id, id);

static void header(id self, SEL cmd, id value, id field) {
    if ([field isKindOfClass:[NSString class]] && [value isKindOfClass:[NSString class]]) {
        NSString *key = [field lowercaseString];
        if ([key isEqual:@"client-version"] || [key isEqual:@"user-agent"]) {
            value = [[value stringByReplacingOccurrencesOfString:@"5.16.202508041621"
                                                     withString:@"5.76.202608261200"]
                      stringByReplacingOccurrencesOfString:@"5.16.0" withString:@"5.76.1"];
        }
    }
    originalHeader(self, cmd, value, field);
}

// Swiftの短い文字列は、2つの64ビット値で返す。
typedef struct { uintptr_t first, second; } VersionString;
static VersionString __attribute__((swiftcall)) noticeVersion(
    void *context __attribute__((swift_context))) {
    // 「5.76.1」のUTF-8と、長さ6の短い文字列を示す値。
    VersionString version = {0x312e36372e35ULL, 0xe600000000000000ULL};
    return version;
}

static id supportedOSVersion(id self, SEL cmd) { return @"15.0.0"; }

__attribute__((constructor)) static void initialize(void) {
    @autoreleasepool {
        NSBundle *bundle = [NSBundle mainBundle];
        if (![[bundle bundleIdentifier] isEqual:@"jp.pay2.app.ios"] ||
            ![[bundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"] isEqual:@"5.16.0"])
            return;

        Method method = class_getInstanceMethod([NSMutableURLRequest class],
                                                @selector(setValue:forHTTPHeaderField:));
        if (method) originalHeader = (void *)method_setImplementation(method, (IMP)header);

        Method os = class_getInstanceMethod(NSClassFromString(@"AppPlatformAppSetting"),
                                            NSSelectorFromString(@"lastSupportedOSVersion"));
        if (os) method_setImplementation(os, (IMP)supportedOSVersion);

        unsigned char *base = NULL;
        for (uint32_t i = 0; i < _dyld_image_count(); ++i) {
            const char *name = _dyld_get_image_name(i);
            if (name && strstr(name, "/PaypayApp.app/PaypayApp") && !strstr(name, ".appex/")) {
                base = (unsigned char *)_dyld_get_image_header(i);
                break;
            }
        }
        if (!base) return;

        // PayPay 5.16.0の案内専用ストレージが返すアプリ版をそろえる。
        const unsigned char expected[] = {244, 79, 190, 169, 253, 123, 1, 169,
                                          253, 67, 0, 145, 136, 2, 64, 249};
        void *address = base + 0x50f498;
        if (memcmp(address, expected, sizeof(expected))) return;
        void *library = dlopen("/var/jb/usr/lib/libsubstrate.dylib", RTLD_NOW);
        if (!library) return;
        void (*hook)(void *, void *, void **) = dlsym(library, "MSHookFunction");
        if (hook) {
            void *original;
            hook(address, (void *)noticeVersion, &original);
        }
    }
}
