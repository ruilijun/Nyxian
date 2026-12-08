/*
  SPDX-License-Identifier: LicenseRef-EPSL-1.1

  Copyright (C) 2025 - 2026 emexlab

  This file is part of Nyxian.

  Licensed under the emexLabs Public Source License, version 1.1
  (EPSL 1.1).

  Private use and modification are permitted under the license.
  Redistribution of source or binaries, modified or unmodified,
  requires prior written permission from emexLabs.

  External deployment is subject to the source-availability
  requirements and other conditions of the license.

  Provided "AS IS", without warranty, to the extent permitted by law.

  See LICENSE for the full license terms.
*/

#import <UI/Localization/NXLanguageViewController.h>
#import <UI/Localization/NXLocalization.h>

static NSArray<NSNumber *> *NXLanguageOptionOrder(void)
{
    return @[@(NXInterfaceLanguageSystem),
             @(NXInterfaceLanguageEnglish),
             @(NXInterfaceLanguageSimplifiedChinese)];
}

@interface NXLanguageViewController ()
{
    NXInterfaceLanguage _pendingLanguage;
}
@end

@implementation NXLanguageViewController

- (instancetype)init
{
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad
{
    [super viewDidLoad];

    _pendingLanguage = NXInterfaceLanguageCurrent();
    self.title = @"Language";
    self.tableView.tableFooterView = [[UIView alloc] init];
}

#pragma mark - Table

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return NXLanguageOptionOrder().count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    return @"Interface Language";
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section
{
    return @"The interface language will change after Nyxian restarts.";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                                   reuseIdentifier:nil];
    NXInterfaceLanguage language = (NXInterfaceLanguage)NXLanguageOptionOrder()[indexPath.row].integerValue;
    cell.textLabel.text = NXInterfaceLanguageDisplayName(language);
    cell.accessoryType = (language == _pendingLanguage) ? UITableViewCellAccessoryCheckmark
                                                        : UITableViewCellAccessoryNone;
    [cell.imageView setImage:[UIImage systemImageNamed:@"globe"]];
    cell.imageView.tintColor = [UIColor secondaryLabelColor];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    NXInterfaceLanguage language = (NXInterfaceLanguage)NXLanguageOptionOrder()[indexPath.row].integerValue;
    if(language == _pendingLanguage) return;
    _pendingLanguage = language;

    NXInterfaceLanguageSet(language);
    [tableView reloadData];

    [self promptForRestart];
}

#pragma mark - Restart

- (void)promptForRestart
{
    UIAlertController *alert =
        [UIAlertController alertControllerWithTitle:@"Restart Required"
                                            message:@"Nyxian will restart to apply the language."
                                     preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:[UIAlertAction actionWithTitle:@"Restart Now"
                                              style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction *action) {
        if(!NXRestartApplication())
        {
            UIAlertController *manual =
                [UIAlertController alertControllerWithTitle:@"Restart Required"
                                                    message:@"Please quit and reopen Nyxian to apply the language."
                                             preferredStyle:UIAlertControllerStyleAlert];
            [manual addAction:[UIAlertAction actionWithTitle:@"Close"
                                                       style:UIAlertActionStyleCancel
                                                     handler:nil]];
            [self presentViewController:manual animated:YES completion:nil];
        }
    }]];

    [alert addAction:[UIAlertAction actionWithTitle:@"Later"
                                              style:UIAlertActionStyleCancel
                                            handler:nil]];

    [self presentViewController:alert animated:YES completion:nil];
}

@end
