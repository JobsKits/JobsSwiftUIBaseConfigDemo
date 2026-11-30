//
//  JobsIndexedContactsViewController.m
//  JobsContactIndex
//
//  Created by Jobs on 2026年11月28日，星期六.
//

#import "JobsIndexedContactsViewController.h"
#import "JobsContactIndexView.h"

@interface JobsIndexedContactCell : UITableViewCell

- (void)showName:(NSString *)name;

@end

@implementation JobsIndexedContactCell {
    UILabel *_avatar;
    UILabel *_nameLabel;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (!self) {
        return nil;
    }
    const CGFloat avatarSize = 38;
    _avatar = [[UILabel alloc] init];
    _avatar.textAlignment = NSTextAlignmentCenter;
    _avatar.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    _avatar.adjustsFontForContentSizeCategory = YES;
    _avatar.adjustsFontSizeToFitWidth = YES;
    _avatar.minimumScaleFactor = 0.5;
    _avatar.layer.cornerRadius = avatarSize / 2;
    _avatar.clipsToBounds = YES;
    _avatar.isAccessibilityElement = NO;
    _avatar.textColor = UIColor.whiteColor;

    _nameLabel = [[UILabel alloc] init];
    _nameLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    _nameLabel.adjustsFontForContentSizeCategory = YES;
    _nameLabel.numberOfLines = 0;

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[_avatar, _nameLabel]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.alignment = UIStackViewAlignmentCenter;
    row.spacing = 12;
    [self.contentView addSubview:row];
    UILayoutGuide *margins = self.contentView.layoutMarginsGuide;
    [NSLayoutConstraint activateConstraints:@[
        [_avatar.widthAnchor constraintEqualToConstant:avatarSize],
        [_avatar.heightAnchor constraintEqualToAnchor:_avatar.widthAnchor],
        [row.leadingAnchor constraintEqualToAnchor:margins.leadingAnchor],
        [row.trailingAnchor constraintEqualToAnchor:margins.trailingAnchor],
        [row.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:9],
        [row.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-9],
    ]];
    return self;
}

- (void)showName:(NSString *)name {
    _avatar.text = [JobsContactIndexView avatarTextForName:name];
    _avatar.backgroundColor = [JobsContactIndexView avatarBackgroundColorForName:name];
    _nameLabel.text = name;
}

@end

@interface JobsIndexedContactsViewController () <UITableViewDataSource, UITableViewDelegate>
@end

@implementation JobsIndexedContactsViewController {
    NSArray<NSString *> *_contacts;
    NSArray<NSString *> *_keys;
    NSDictionary<NSString *, NSArray<NSString *> *> *_groups;
    JobsContactIndexView *_indexView;
    UITableView *_table;
}

- (instancetype)initWithContacts:(NSArray<NSString *> *)contacts {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _contacts = [contacts copy];
        _keys = JobsContactIndexView.standardKeys;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    if (@available(iOS 13.0, *)) {
        self.view.backgroundColor = UIColor.systemBackgroundColor;
    } else {
        self.view.backgroundColor = UIColor.whiteColor;
    }

    NSMutableDictionary<NSString *, NSMutableArray<NSString *> *> *groups = [NSMutableDictionary dictionary];
    NSArray<NSString *> *sorted = [_contacts sortedArrayUsingSelector:@selector(localizedStandardCompare:)];
    for (NSString *name in sorted) {
        NSString *key = [JobsContactIndexView sectionKeyForName:name];
        if (!groups[key]) {
            groups[key] = [NSMutableArray array];
        }
        [groups[key] addObject:name];
    }
    _groups = [groups copy];

    _table = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _table.translatesAutoresizingMaskIntoConstraints = NO;
    _table.dataSource = self;
    _table.delegate = self;
    _table.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    _table.rowHeight = UITableViewAutomaticDimension;
    _table.estimatedRowHeight = 56;
    [_table registerClass:JobsIndexedContactCell.class forCellReuseIdentifier:@"contact"];
    _table.accessibilityIdentifier = @"indexedContacts.list";
    [self.view addSubview:_table];

    __weak typeof(self) weakSelf = self;
    _indexView = [[JobsContactIndexView alloc] initWithKeys:_keys selectionHandler:^(NSInteger index) {
        [weakSelf showSection:index];
    }];
    _indexView.translatesAutoresizingMaskIntoConstraints = NO;
    _indexView.accessibilityLabel = NSLocalizedString(@"Contact index", nil);
    _indexView.accessibilityIdentifier = @"indexedContacts.index";
    [_indexView setIndicatorAccessibilityIdentifier:@"indexedContacts.indicator"];
    NSIndexSet *available = [_keys indexesOfObjectsPassingTest:^BOOL(NSString *key, NSUInteger index, BOOL *stop) {
        return groups[key].count > 0;
    }];
    [_indexView updateAvailable:available];
    _indexView.hidden = available.count == 0;
    [self.view addSubview:_indexView];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    NSLayoutConstraint *railHeight = [_indexView.heightAnchor constraintEqualToConstant:_indexView.preferredHeight];
    railHeight.priority = UILayoutPriorityRequired - 1;
    [NSLayoutConstraint activateConstraints:@[
        [_table.topAnchor constraintEqualToAnchor:safe.topAnchor],
        [_table.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor],
        [_table.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
        [_table.trailingAnchor constraintEqualToAnchor:_indexView.leadingAnchor],
        [_indexView.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-6],
        [_indexView.centerYAnchor constraintEqualToAnchor:safe.centerYAnchor],
        [_indexView.topAnchor constraintGreaterThanOrEqualToAnchor:safe.topAnchor],
        [_indexView.bottomAnchor constraintLessThanOrEqualToAnchor:safe.bottomAnchor],
        railHeight,
        [_indexView.widthAnchor constraintEqualToConstant:28],
    ]];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return _keys.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _groups[_keys[section]].count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return _groups[_keys[section]].count > 0 ? _keys[section] : nil;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return _groups[_keys[section]].count > 0 ? UITableViewAutomaticDimension : CGFLOAT_MIN;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    JobsIndexedContactCell *cell = [tableView dequeueReusableCellWithIdentifier:@"contact" forIndexPath:indexPath];
    [cell showName:_groups[_keys[indexPath.section]][indexPath.row]];
    cell.selectionStyle = self.contactSelectionHandler ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (self.contactSelectionHandler) {
        self.contactSelectionHandler(_groups[_keys[indexPath.section]][indexPath.row]);
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if (!scrollView.isDragging && !scrollView.isDecelerating) {
        return;
    }
    NSIndexPath *first = _table.indexPathsForVisibleRows.firstObject;
    [_indexView showSelection:first ? first.section : NSNotFound];
}

- (void)showSection:(NSInteger)section {
    if (section < 0 || section >= (NSInteger)_keys.count || _groups[_keys[section]].count == 0) {
        return;
    }
    NSIndexPath *first = [NSIndexPath indexPathForRow:0 inSection:section];
    [_table scrollToRowAtIndexPath:first atScrollPosition:UITableViewScrollPositionTop animated:NO];
}

@end
