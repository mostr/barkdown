#import <AppKit/AppKit.h>
#include <crt_externs.h>
#include <fcntl.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <poll.h>
#include <spawn.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

// Starts this program anew with `args`, apart from whatever started this one.
// AppKit cannot live in a fork, so it is a fresh start in the same folder.
static pid_t start_apart(char *const *args);

// Set for a process that is apart already.
static const char *const DETACHED = "BARKDOWN_DETACHED";

// Started from a terminal, a script or an agent, the app goes on in a process of
// its own, so the command comes back and the window does not close with whatever
// started it. True when that worked and this process should end.
bool barkdown_detach(void) {
    bool done = getenv(DETACHED) != NULL;
    unsetenv(DETACHED);
    // Finder, the Dock and `open` have macOS itself start it, which is process 1,
    // in a group of its own. It sends the files to that very process, so that one
    // has to stay. Process 1 also takes over what a shell left behind in the
    // background, but that is still in the group of the shell.
    bool by_macos = getppid() == 1 && getpgrp() == getpid();
    if (done || by_macos) return false;
    setenv(DETACHED, "1", 1);
    pid_t pid = start_apart(*_NSGetArgv());
    unsetenv(DETACHED);
    return pid > 0;
}

// Starts Barkdown for the file at `path`, for a command that goes on itself.
bool barkdown_start_for(const uint8_t *path, size_t len) {
    char file[PATH_MAX];
    if (len >= sizeof file) return false;
    memcpy(file, path, len);
    file[len] = 0;
    char *args[] = { (*_NSGetArgv())[0], file, NULL };
    // That one starts the window apart and ends. So the window is nobody's child,
    // and stays when everything that the agent started is stopped.
    pid_t pid = start_apart(args);
    int status = 0;
    return pid > 0 && waitpid(pid, &status, 0) == pid && WIFEXITED(status) && WEXITSTATUS(status) == 0;
}

// Waits `ms`. False when nobody can read any more what this process prints,
// because the program that started it is gone.
bool barkdown_wait(uint32_t ms) {
    usleep(ms * 1000);
    struct pollfd out = { .fd = STDOUT_FILENO, .events = POLLOUT };
    return poll(&out, 1, 0) <= 0 || !(out.revents & (POLLHUP | POLLERR | POLLNVAL));
}

static pid_t start_apart(char *const *args) {
    char path[4096];
    uint32_t size = sizeof path;
    if (_NSGetExecutablePath(path, &size) != 0) return 0;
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
    if (posix_spawn_file_actions_init(&files) != 0) return 0;
    if (posix_spawnattr_init(&attr) != 0) {
        posix_spawn_file_actions_destroy(&files);
        return 0;
    }
    // Nobody waits for the end of what the new process could print.
    int bad = posix_spawn_file_actions_addopen(&files, STDIN_FILENO, "/dev/null", O_RDONLY, 0);
    bad |= posix_spawn_file_actions_addopen(&files, STDOUT_FILENO, "/dev/null", O_WRONLY, 0);
    bad |= posix_spawn_file_actions_addopen(&files, STDERR_FILENO, "/dev/null", O_WRONLY, 0);
    bad |= posix_spawnattr_setflags(&attr, POSIX_SPAWN_SETSID | POSIX_SPAWN_CLOEXEC_DEFAULT);
    pid_t pid = 0;
    bool ok = bad == 0 && posix_spawn(&pid, path, &files, &attr, args, *_NSGetEnviron()) == 0;
    posix_spawnattr_destroy(&attr);
    posix_spawn_file_actions_destroy(&files);
    return ok ? pid : 0;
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

// Paths given to later launches or by Finder, NUL after each, until the loop
// takes them.
static NSMutableData *handed;
static bool was_called;

// The loop sleeps until something happens in the window.
static void wake_loop(void) {
    [NSApp postEvent:[NSEvent otherEventWithType:NSEventTypeApplicationDefined location:NSZeroPoint modifierFlags:0
        timestamp:0 windowNumber:0 context:nil subtype:0 data1:0 data2:0] atStart:NO];
}

static void take_in(NSData *paths) {
    if (!handed) handed = [NSMutableData data];
    if (paths) [handed appendData:paths];
    was_called = true;
    wake_loop();
}

static NSData *packed(NSArray<NSURL *> *files) {
    NSMutableData *paths = [NSMutableData data];
    for (NSURL *file in files) {
        const char *path = file.fileSystemRepresentation;
        [paths appendBytes:path length:strlen(path) + 1];
    }
    return paths;
}

static CFDataRef on_handed(CFMessagePortRef port, SInt32 kind, CFDataRef data, void *info) {
    (void)port; (void)kind; (void)info;
    take_in((__bridge NSData *)data);
    return NULL;
}

// Finder names files in an event, not as arguments, also when it starts the app
// for them.
@interface BarkdownFinder : NSObject
@end
@implementation BarkdownFinder
- (void)open:(NSAppleEventDescriptor *)event reply:(NSAppleEventDescriptor *)reply {
    (void)reply;
    NSAppleEventDescriptor *files = [event paramDescriptorForKeyword:keyDirectObject];
    NSMutableArray<NSURL *> *urls = [NSMutableArray array];
    for (NSInteger i = 1; i <= files.numberOfItems; i++) {
        NSURL *url = [files descriptorAtIndex:i].fileURLValue;
        if (url) [urls addObject:url];
    }
    take_in(packed(urls));
}
@end

// AppKit sets a handler of its own while it starts, so this one comes after.
static void listen_to_finder(void) {
    static BarkdownFinder *finder;
    finder = [BarkdownFinder new];
    [NSNotificationCenter.defaultCenter addObserverForName:NSApplicationWillFinishLaunchingNotification object:nil queue:nil usingBlock:^(NSNotification *n) {
        (void)n;
        [NSAppleEventManager.sharedAppleEventManager setEventHandler:finder andSelector:@selector(open:reply:) forEventClass:kCoreEventClass andEventID:kAEOpenDocuments];
    }];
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
        if (len == 0 && NSBundle.mainBundle.bundleIdentifier) {
            // Maybe Finder started this one for a file, while the one that is
            // running came from the terminal: the file has to go along.
            listen_to_finder();
            [NSApplication sharedApplication];
            [NSApp finishLaunching];
            NSDate *until = [NSDate dateWithTimeIntervalSinceNow:0.5];
            while (!handed && until.timeIntervalSinceNow > 0) {
                NSEvent *e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:until inMode:NSDefaultRunLoopMode dequeue:YES];
                if (e) [NSApp sendEvent:e];
            }
            if (handed) data = handed;
        }
        SInt32 sent = CFMessagePortSendRequest(port, 1, (__bridge CFDataRef)data, 5.0, 5.0, kCFRunLoopDefaultMode, NULL);
        CFRelease(port);
        return sent == kCFMessagePortSuccess;
    }
}

bool barkdown_is_running(const uint8_t *name, size_t name_len) {
    @autoreleasepool {
        CFMessagePortRef port = CFMessagePortCreateRemote(NULL, (__bridge CFStringRef)port_name(name, name_len));
        if (!port) return false;
        bool is_there = CFMessagePortIsValid(port);
        CFRelease(port);
        return is_there;
    }
}

// Takes files from later launches and from Finder from now on. False when another process
// already does under this name.
bool barkdown_listen(const uint8_t *name, size_t name_len) {
    @autoreleasepool {
        CFMessagePortRef port = CFMessagePortCreateLocal(NULL, (__bridge CFStringRef)port_name(name, name_len), on_handed, NULL, NULL);
        if (!port) return false;
        CFRunLoopSourceRef source = CFMessagePortCreateRunLoopSource(NULL, port, 0);
        CFRunLoopAddSource(CFRunLoopGetMain(), source, kCFRunLoopCommonModes);
        CFRelease(source);
        listen_to_finder();
        return true;
    }
}

// Lies over the page, unseen, and takes text files that are dropped on it.
// Clicks go through to what is below.
@interface BarkdownDrop : NSView
@end
@implementation BarkdownDrop
- (NSView *)hitTest:(NSPoint)point { (void)point; return nil; }
- (NSArray<NSURL *> *)filesIn:(id<NSDraggingInfo>)drag {
    return [drag.draggingPasteboard readObjectsForClasses:@[NSURL.class] options:@{
        NSPasteboardURLReadingFileURLsOnlyKey: @YES, NSPasteboardURLReadingContentsConformToTypesKey: @[@"public.text"] }];
}
- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)drag { return [self filesIn:drag].count ? NSDragOperationCopy : NSDragOperationNone; }
- (BOOL)performDragOperation:(id<NSDraggingInfo>)drag {
    NSArray<NSURL *> *files = [self filesIn:drag];
    if (files.count) take_in(packed(files));
    return files.count > 0;
}
@end

void barkdown_accept_drops(void) {
    for (NSWindow *w in NSApp.windows) {
        if (!w.titlebarAppearsTransparent) continue;
        BarkdownDrop *drop = [[BarkdownDrop alloc] initWithFrame:w.contentView.bounds];
        drop.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        [drop registerForDraggedTypes:@[NSPasteboardTypeFileURL]];
        [w.contentView addSubview:drop];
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

// How the user wants scrollbars in all apps, see `Mac.scrollbar_wish`. Asked for
// every turn, so it is only looked up again once macOS says that it changed.
uint32_t barkdown_scrollbar_wish(void) {
    static uint32_t wish;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        void (^look)(NSNotification *) = ^(NSNotification *n) {
            (void)n;
            NSWorkspace *ws = NSWorkspace.sharedWorkspace;
            wish = (NSScroller.preferredScrollerStyle == NSScrollerStyleLegacy ? 1 : 0)
                 | (ws.accessibilityDisplayShouldReduceMotion ? 2 : 0)
                 | (ws.accessibilityDisplayShouldIncreaseContrast ? 4 : 0);
        };
        look(nil);
        [NSNotificationCenter.defaultCenter addObserverForName:NSPreferredScrollerStyleDidChangeNotification object:nil queue:nil usingBlock:look];
        [NSWorkspace.sharedWorkspace.notificationCenter addObserverForName:NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification object:nil queue:nil usingBlock:look];
    });
    return wish;
}

// --- News of a newer version ---------------------------------------------------

static NSString *const RELEASE = @"https://api.github.com/repos/mostr/barkdown/releases/latest";
static const NSTimeInterval DAY = 24 * 60 * 60, HOUR = 60 * 60;

static bool wants_news, is_looking;
// The name of the newest release, "" when it could not be found out, nil while
// there is no answer that the loop has not taken.
static NSString *news;

static NSString *own_version(void) {
    return NSBundle.mainBundle.bundleIdentifier ? [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"] : nil;
}

// Copies `text` if it fits; answers how long it is then, else 0.
static size_t copy_out(NSString *text, uint8_t *out, size_t room) {
    NSData *raw = [text dataUsingEncoding:NSUTF8StringEncoding];
    if (raw.length > room) return 0;
    [raw getBytes:out length:raw.length];
    return raw.length;
}

@interface BarkdownMenu : NSObject
@end
@implementation BarkdownMenu
- (void)checkForUpdates:(id)sender {
    (void)sender;
    wants_news = true;
    wake_loop();
}
@end

// `ui` makes the menu and has no call to add to it. The bare program has no
// version to compare, so it only gets the first line.
void barkdown_extend_menu(void) {
    static BarkdownMenu *target;
    NSMenu *menu = NSApp.mainMenu.itemArray.firstObject.submenu;
    if (!menu) return;
    // `ui` takes the title of the first window for the app's name, and that has
    // a file in it: "Quit notes.md — Barkdown".
    for (NSMenuItem *item in menu.itemArray) item.title = [item.title stringByReplacingOccurrencesOfString:menu.title withString:@"Barkdown"];
    target = [BarkdownMenu new];
    NSInteger at = 0;
    [menu insertItemWithTitle:@"About Barkdown" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@"" atIndex:at++].target = NSApp;
    if (own_version()) [menu insertItemWithTitle:@"Check for Updates…" action:@selector(checkForUpdates:) keyEquivalent:@"" atIndex:at++].target = target;
    [menu insertItem:NSMenuItem.separatorItem atIndex:at];
}

size_t barkdown_version(uint8_t *out, size_t room) { return copy_out(own_version(), out, room); }

bool barkdown_wants_news(void) {
    bool wanted = wants_news;
    wants_news = false;
    return wanted;
}

// The day counts from the last answer, over restarts. Without one, as when
// offline, the next try is in an hour.
void barkdown_look_for_news(bool asked) {
    static NSDate *next;
    // Asked every turn of the loop, so this comes before anything that costs.
    if (is_looking || (!asked && next.timeIntervalSinceNow > 0) || !own_version()) return;
    @autoreleasepool {
        NSUserDefaults *kept = [[NSUserDefaults alloc] initWithSuiteName:@"local.barkdown.news"];
        if (!next) {
            NSDate *last = [kept objectForKey:@"answered"];
            // One in the future is from a clock that was wrong.
            bool counts = [last isKindOfClass:NSDate.class] && last.timeIntervalSinceNow <= 0;
            next = counts ? [last dateByAddingTimeInterval:DAY] : NSDate.date;
        }
        if (!asked && next.timeIntervalSinceNow > 0) return;
        is_looking = true;
        next = [NSDate dateWithTimeIntervalSinceNow:HOUR];
        NSURLRequest *request = [NSURLRequest requestWithURL:[NSURL URLWithString:RELEASE] cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:15];
        [[NSURLSession.sharedSession dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            NSString *name = @"";
            if (!error && ((NSHTTPURLResponse *)response).statusCode == 200) {
                id release = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
                id tag = [release isKindOfClass:NSDictionary.class] ? release[@"tag_name"] : nil;
                if ([tag isKindOfClass:NSString.class]) name = tag;
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                if (name.length) {
                    next = [NSDate dateWithTimeIntervalSinceNow:DAY];
                    [kept setObject:NSDate.date forKey:@"answered"];
                }
                is_looking = false;
                news = name;
                wake_loop();
            });
        }] resume];
    }
}

int64_t barkdown_take_news(uint8_t *out, size_t room) {
    if (!news) return -1;
    int64_t len = (int64_t)copy_out(news, out, room);
    news = nil;
    return len;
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
