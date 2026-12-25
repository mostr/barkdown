#import <AppKit/AppKit.h>
#include <crt_externs.h>
#include <fcntl.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <spawn.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

// Started from a terminal, the app goes on in a process of its own, so the
// prompt comes back and closing the terminal does not close the window. AppKit
// cannot live in a fork: the program is started anew, with the same arguments
// and folder. True when that worked and this process should end.
bool barkdown_detach(void) {
    if (!isatty(STDIN_FILENO) && !isatty(STDOUT_FILENO) && !isatty(STDERR_FILENO)) return false;
    char path[4096];
    uint32_t size = sizeof path;
    if (_NSGetExecutablePath(path, &size) != 0) return false;
    // macOS names a program without a bundle by its file: the Dock and the app
    // switcher as it is on disk, which is why it is built as "Barkdown", others
    // as it was started, which users type in lowercase or through a link. Disks
    // normally do not tell the cases apart; on one that does the name stays.
    char real[PATH_MAX];
    if (realpath(path, real)) {
        char *name = strrchr(real, '/') + 1;
        if (strcmp(name, "barkdown") == 0) {
            name[0] = 'B';
            if (access(real, X_OK) != 0) name[0] = 'b';
        }
        strlcpy(path, real, sizeof path);
    }
    posix_spawn_file_actions_t files;
    posix_spawnattr_t attr;
    if (posix_spawn_file_actions_init(&files) != 0) return false;
    if (posix_spawnattr_init(&attr) != 0) {
        posix_spawn_file_actions_destroy(&files);
        return false;
    }
    // Without a terminal on any of these the new process does not do this again.
    int bad = posix_spawn_file_actions_addopen(&files, STDIN_FILENO, "/dev/null", O_RDONLY, 0);
    bad |= posix_spawn_file_actions_addopen(&files, STDOUT_FILENO, "/dev/null", O_WRONLY, 0);
    bad |= posix_spawn_file_actions_addopen(&files, STDERR_FILENO, "/dev/null", O_WRONLY, 0);
    bad |= posix_spawnattr_setflags(&attr, POSIX_SPAWN_SETSID);
    pid_t pid = 0;
    bool ok = bad == 0 && posix_spawn(&pid, path, &files, &attr, *_NSGetArgv(), *_NSGetEnviron()) == 0;
    posix_spawnattr_destroy(&attr);
    posix_spawn_file_actions_destroy(&files);
    return ok;
}

// Goes to where the assets are, beside the program or in its bundle: they are
// looked up from the current folder, and that is wherever the user typed the
// command.
void barkdown_find_assets(void) {
    @autoreleasepool {
        NSString *dir = NSBundle.mainBundle.executablePath.stringByResolvingSymlinksInPath.stringByDeletingLastPathComponent;
        NSString *resources = [dir.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"Resources"];
        for (NSString *place in @[dir, resources]) {
            if (![NSFileManager.defaultManager fileExistsAtPath:[place stringByAppendingPathComponent:@"assets/fonts"]]) continue;
            (void)chdir(place.fileSystemRepresentation);
            return;
        }
    }
}

// The bundle has its icon from its Info.plist. The bare program, as it is
// started from a terminal, would show a blank one in the Dock.
void barkdown_show_icon(void) {
    if (NSBundle.mainBundle.bundleIdentifier) return;
    NSImage *icon = [[NSImage alloc] initWithContentsOfFile:@"assets/Barkdown.icns"];
    if (icon) NSApp.applicationIconImage = icon;
}

// --- One window for all files -------------------------------------------------

// Paths given to later launches, NUL after each, until the loop takes them.
static NSMutableData *handed;
static bool was_called;

static CFDataRef on_handed(CFMessagePortRef port, SInt32 kind, CFDataRef data, void *info) {
    (void)port; (void)kind; (void)info;
    if (!handed) handed = [NSMutableData data];
    if (data) [handed appendData:(__bridge NSData *)data];
    was_called = true;
    // The loop sleeps until something happens in the window.
    [NSApp postEvent:[NSEvent otherEventWithType:NSEventTypeApplicationDefined location:NSZeroPoint modifierFlags:0
        timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0] atStart:NO];
    return NULL;
}

static NSString *port_name(const uint8_t *name, size_t len) {
    return [[NSString alloc] initWithBytes:name length:len encoding:NSUTF8StringEncoding];
}

// Gives `paths` (NUL after each) to the Barkdown running as `name`. False when
// there is none, or it does not answer.
bool barkdown_hand_over(const uint8_t *name, size_t name_len, const uint8_t *paths, size_t len) {
    @autoreleasepool {
        CFMessagePortRef port = CFMessagePortCreateRemote(NULL, (__bridge CFStringRef)port_name(name, name_len));
        if (!port) return false;
        NSData *data = [NSData dataWithBytes:paths length:len];
        SInt32 sent = CFMessagePortSendRequest(port, 1, (__bridge CFDataRef)data, 5.0, 5.0, kCFRunLoopDefaultMode, NULL);
        CFRelease(port);
        return sent == kCFMessagePortSuccess;
    }
}

// Takes files from later launches from now on. False when another process
// already does under this name.
bool barkdown_listen(const uint8_t *name, size_t name_len) {
    @autoreleasepool {
        CFMessagePortRef port = CFMessagePortCreateLocal(NULL, (__bridge CFStringRef)port_name(name, name_len), on_handed, NULL, NULL);
        if (!port) return false;
        CFRunLoopSourceRef source = CFMessagePortCreateRunLoopSource(NULL, port, 0);
        CFRunLoopAddSource(CFRunLoopGetMain(), source, kCFRunLoopCommonModes);
        CFRelease(source);
        return true;
    }
}

// Whether another launch called since the last time, and how long its paths are.
bool barkdown_was_called(uint64_t *len) {
    bool called = was_called;
    was_called = false;
    *len = handed.length;
    return called;
}

void barkdown_take_handed(uint8_t *out, size_t len) {
    [handed getBytes:out length:len];
    [handed replaceBytesInRange:NSMakeRange(0, MIN(len, handed.length)) withBytes:NULL length:0];
}

void barkdown_come_forward(void) {
    for (NSWindow *w in NSApp.windows) {
        if (!w.titlebarAppearsTransparent) continue;
        if (w.miniaturized) [w deminiaturize:nil];
        [w makeKeyAndOrderFront:nil];
    }
    [NSApp unhide:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

// The window's title bar is transparent, and AppKit ignores double clicks on
// those unless told otherwise. With this they do what the user has chosen in
// System Settings, as on any other window. The property is not in the public
// headers, so it is looked up first: without it nothing changes.
void barkdown_title_bar_double_click(void) {
    SEL set = NSSelectorFromString(@"setTitlebarHandlesDoubleClickWhenTransparent:");
    for (NSWindow *w in NSApp.windows) {
        if (w.titlebarAppearsTransparent && [w respondsToSelector:set]) {
            ((void (*)(id, SEL, BOOL))[w methodForSelector:set])(w, set, YES);
        }
    }
}

// --- Where the window is ------------------------------------------------------

// Half of the screen, but wide enough for the text next to the sidebar on a
// small one.
static NSRect first_place(NSRect screen) {
    CGFloat w = MIN(MAX(screen.size.width * 0.5, 1100), screen.size.width * 0.9);
    CGFloat h = screen.size.height * 0.85;
    return NSIntegralRect(NSMakeRect(NSMidX(screen) - w / 2, NSMidY(screen) - h / 2, w, h));
}

// Puts the window where it was the last time and remembers it from now on, in
// the user's macOS preferences under `name`. They have a domain of their own:
// the bare program and the bundle would each use another one. AppKit moves a
// window whose screen is gone to one that is there.
void barkdown_place_window(const uint8_t *name, size_t len) {
    @autoreleasepool {
        NSWindow *win = nil;
        for (NSWindow *w in NSApp.windows) if (w.titlebarAppearsTransparent) win = w;
        if (!win) return;
        NSUserDefaults *kept = [[NSUserDefaults alloc] initWithSuiteName:@"local.barkdown.window"];
        NSString *key = port_name(name, len);
        NSString *place = [kept stringForKey:key];
        NSScreen *screen = win.screen ?: NSScreen.mainScreen;
        if (place) [win setFrameFromString:place];
        else if (screen) [win setFrame:first_place(screen.visibleFrame) display:NO];

        // The size of full screen is not one to come back to, nor are those on
        // the way there and back.
        __block bool full = false;
        NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
        [center addObserverForName:NSWindowWillEnterFullScreenNotification object:win queue:nil usingBlock:^(NSNotification *n) { (void)n; full = true; }];
        [center addObserverForName:NSWindowDidExitFullScreenNotification object:win queue:nil usingBlock:^(NSNotification *n) { (void)n; full = false; }];
        for (NSNotificationName moved in @[NSWindowDidMoveNotification, NSWindowDidResizeNotification]) {
            [center addObserverForName:moved object:win queue:nil usingBlock:^(NSNotification *n) {
                if (!full) [kept setObject:((NSWindow *)n.object).stringWithSavedFrame forKey:key];
            }];
        }
    }
}
