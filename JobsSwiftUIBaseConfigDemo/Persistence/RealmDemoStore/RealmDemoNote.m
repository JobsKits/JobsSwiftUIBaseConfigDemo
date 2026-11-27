//
//  RealmDemoNote.m
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月25日，星期三.
//

#import "RealmDemoNote.h"

@implementation JobsSwiftUIRealmDemoNote

+ (NSString *)primaryKey {
    return @"recordID";
}

+ (NSArray<NSString *> *)requiredProperties {
    return @[@"recordID", @"title", @"createdAt"];
}

@end
