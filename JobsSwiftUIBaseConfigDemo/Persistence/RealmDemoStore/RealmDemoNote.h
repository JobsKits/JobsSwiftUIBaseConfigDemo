//
//  RealmDemoNote.h
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月25日，星期三.
//

#import <Realm/Realm.h>

NS_ASSUME_NONNULL_BEGIN

@interface JobsSwiftUIRealmDemoNote : RLMObject

@property (nonatomic, copy) NSString *recordID;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, strong) NSDate *createdAt;

@end

NS_ASSUME_NONNULL_END
