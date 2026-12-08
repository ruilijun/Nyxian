/*
  SPDX-License-Identifier: LicenseRef-EPSL-1.1

  Copyright (C) 2025 - 2026 emexlab

  This file is part of Nyxian.

  Licensed under the emexLab Public Source License, version 1.1
  (EPSL 1.1).

  Private use and modification are permitted under the license.
  Redistribution of source or binaries, modified or unmodified,
  requires prior written permission from emexLabs.

  External deployment is subject to the source-availability
  requirements and other conditions of the license.

  Provided "AS IS", without warranty, to the extent permitted by law.

  See LICENSE for the full license terms.
*/

/*
  Adds the "Language" row to Nyxian's settings table at runtime.

  The source patch edits NXSettingsTableViewController directly, which needs
  the whole IDE to be rebuilt.  Injected as a dylib there is no build to do,
  so the row is grafted onto the existing controller instead: one extra row
  is appended, it is answered locally, and a tap pushes the language picker.
*/

#import "NXLocalization.h"
#import "NXLanguageViewController.h"
#import <UIKit/UIKit.h>
#import <objc/runtime.h>

@interface NXSettingsTableViewController : UITableViewController
@end

static BOOL NXSettingsHookInstalled = NO;

static void NXExchange(Class cls, SEL original, SEL replacement)
{
    Method a = class_getInstanceMethod(cls, original);
    Method b = class_getInstanceMethod(cls, replacement);
    if(a != NULL && b != NULL)
    {
        method_exchangeImplementations(a, b);
    }
}

@implementation NXSettingsTableViewController (NyxianI18n)

- (CFIndex)nx_tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [self nx_tableView:tableView numberOfRowsInSection:section] + 1;
}

- (UITableViewCell *)nx_tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CFIndex originalRows = [self nx_tableView:tableView numberOfRowsInSection:indexPath.section] - 1;
    if(indexPath.row >= originalRows)
    {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        cell.imageView.image = [UIImage systemImageNamed:@"globe"];
        cell.textLabel.text = @"Language";
        return cell;
    }
    return [self nx_tableView:tableView cellForRowAtIndexPath:indexPath];
}

- (void)nx_tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    CFIndex originalRows = [self nx_tableView:tableView numberOfRowsInSection:indexPath.section] - 1;
    if(indexPath.row >= originalRows)
    {
        [tableView deselectRowAtIndexPath:indexPath animated:YES];
        NXLanguageViewController *controller = [[NXLanguageViewController alloc] init];
        [self.navigationController pushViewController:controller animated:YES];
        return;
    }
    [self nx_tableView:tableView didSelectRowAtIndexPath:indexPath];
}

@end

static void NXInstallSettingsHook(void)
{
    Class cls = NSClassFromString(@"NXSettingsTableViewController");
    if(cls == Nil || NXSettingsHookInstalled)
    {
        return;
    }
    NXExchange(cls, @selector(tableView:numberOfRowsInSection:), @selector(nx_tableView:numberOfRowsInSection:));
    NXExchange(cls, @selector(tableView:cellForRowAtIndexPath:), @selector(nx_tableView:cellForRowAtIndexPath:));
    NXExchange(cls, @selector(tableView:didSelectRowAtIndexPath:), @selector(nx_tableView:didSelectRowAtIndexPath:));
    NXSettingsHookInstalled = YES;
    NSLog(@"[nyxian-i18n] language row installed on %@", NSStringFromClass(cls));
}

static void NXScheduleSettingsHook(int attempt)
{
    if(NXSettingsHookInstalled || attempt > 30)
    {
        return;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        NXInstallSettingsHook();
        NXScheduleSettingsHook(attempt + 1);
    });
}

__attribute__((constructor)) static void NXSettingsHookLoad(void)
{
    NXScheduleSettingsHook(0);
}
