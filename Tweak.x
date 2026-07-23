#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

// Cookie 保存路径
#define COOKIE_FILE @"/var/mobile/Documents/jd_cookie.txt"
#define LOG_PREFIX @"[JDCookieGrabber]"

// 保存 Cookie 到文件
static void saveCookiesToFile() {
    @autoreleasepool {
        NSHTTPCookieStorage *storage = [NSHTTPCookieStorage sharedHTTPCookieStorage];
        NSMutableDictionary *cookieDict = [NSMutableDictionary dictionary];
        
        // 抓取所有京东域名的 Cookie
        for (NSHTTPCookie *cookie in storage.cookies) {
            if ([cookie.domain containsString:@"jd.com"] ||
                [cookie.domain containsString:@"360buy.com"] ||
                [cookie.domain containsString:@"jd.hk"]) {
                cookieDict[cookie.name] = cookie.value;
            }
        }
        
        if (cookieDict.count > 0) {
            // 格式化输出
            NSMutableString *output = [NSMutableString string];
            [output appendFormat:@"=== Captured at %@ ===\n", [NSDate date]];
            
            // Cookie 键值对
            [cookieDict enumerateKeysAndObjectsUsingBlock:^(NSString *key, NSString *value, BOOL *stop) {
                [output appendFormat:@"%@=%@\n", key, value];
            }];
            
            // 标准 Cookie 字符串格式
            NSMutableArray *pairs = [NSMutableArray array];
            for (NSString *key in cookieDict) {
                [pairs addObject:[NSString stringWithFormat:@"%@=%@", key, cookieDict[key]]];
            }
            [output appendFormat:@"\nCookie: %@\n\n", [pairs componentsJoinedByString:@"; "]];
            
            // 写入文件
            NSError *error = nil;
            [output writeToFile:COOKIE_FILE atomically:YES encoding:NSUTF8StringEncoding error:&error];
            
            if (error) {
                NSLog(@"%@ Failed to write: %@", LOG_PREFIX, error);
            } else {
                NSLog(@"%@ Saved %lu cookies to %@", LOG_PREFIX, (unsigned long)cookieDict.count, COOKIE_FILE);
            }
        }
    }
}

// Hook NSHTTPCookieStorage - 主要抓取点
%hook NSHTTPCookieStorage

- (void)setCookie:(NSHTTPCookie *)cookie {
    %orig;
    
    if (cookie && [cookie.domain containsString:@"jd.com"]) {
        NSLog(@"%@ Cookie set: %@ = %@", LOG_PREFIX, cookie.name, cookie.value);
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_BACKGROUND, 0), ^{
            saveCookiesToFile();
        });
    }
}

- (void)setCookies:(NSArray<NSHTTPCookie *> *)cookies forURL:(NSURL *)URL mainDocumentURL:(NSURL *)mainDocumentURL {
    %orig;
    
    BOOL hasJDCookie = NO;
    for (NSHTTPCookie *cookie in cookies) {
        if ([cookie.domain containsString:@"jd.com"]) {
            hasJDCookie = YES;
            break;
        }
    }
    
    if (hasJDCookie) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_BACKGROUND, 0), ^{
            saveCookiesToFile();
        });
    }
}

%end

// Hook NSURLSession - 备用抓取（从请求头）
%hook NSURLSession

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    NSString *host = request.URL.host;
    
    if (host && [host containsString:@"jd.com"]) {
        NSString *cookieHeader = [request valueForHTTPHeaderField:@"Cookie"];
        if (cookieHeader && cookieHeader.length > 0) {
            NSLog(@"%@ Request to %@ with Cookie", LOG_PREFIX, host);
            
            // 异步记录（避免阻塞网络请求）
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_BACKGROUND, 0), ^{
                saveCookiesToFile();
            });
        }
    }
    
    return %orig;
}

%end

// Hook WKWebView - 抓取 WebView 中的 Cookie
%hook WKWebView

- (instancetype)initWithFrame:(CGRect)frame configuration:(WKWebViewConfiguration *)configuration {
    WKWebView *webView = %orig;
    
    if (webView) {
        // 监听 Cookie 变化
        WKHTTPCookieStore *cookieStore = webView.configuration.websiteDataStore.httpCookieStore;
        [cookieStore getAllCookies:^(NSArray<NSHTTPCookie *> *cookies) {
            BOOL hasJDCookie = NO;
            for (NSHTTPCookie *cookie in cookies) {
                if ([cookie.domain containsString:@"jd.com"]) {
                    hasJDCookie = YES;
                    break;
                }
            }
            if (hasJDCookie) {
                saveCookiesToFile();
            }
        }];
    }
    
    return webView;
}

%end

// 构造函数 - Tweak 加载时执行
%ctor {
    NSLog(@"%@ Loaded into process: %@", LOG_PREFIX, [[NSProcessInfo processInfo] processName]);
    
    // 确保目录存在
    NSFileManager *fm = [NSFileManager defaultManager];
    NSString *dir = [COOKIE_FILE stringByDeletingLastPathComponent];
    if (![fm fileExistsAtPath:dir]) {
        [fm createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
    }
    
    // 初始保存一次（如果已有 Cookie）
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        saveCookiesToFile();
    });
}
