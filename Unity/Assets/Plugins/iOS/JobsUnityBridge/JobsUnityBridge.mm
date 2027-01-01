//
//  JobsUnityBridge.mm
//  UnityFramework
//
//  Created by Jobs on 2026年12月31日，星期四.
//

#import <Foundation/Foundation.h>

/// 只随 UnityFramework 构建，不要求宿主导出 C 符号。
extern "C" void JobsUnityBridgeReady(void) {
    [NSNotificationCenter.defaultCenter postNotificationName:@"JobsUnityBridgeReady"
                                                      object:nil];
}

extern "C" void JobsUnityBridgeReply(const char *value) {
    NSString *text = value ? [NSString stringWithUTF8String:value] : nil;
    if (text.length == 0) {
        return;
    }
    [NSNotificationCenter.defaultCenter postNotificationName:@"JobsUnityBridgeReply"
                                                      object:text];
}
