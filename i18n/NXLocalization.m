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

#import "NXLocalization.h"
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <objc/runtime.h>

NSString *const NXInterfaceLanguageDidChangeNotification = @"NXInterfaceLanguageDidChangeNotification";
NSString *const NXInterfaceLanguageDefaultsKey = @"NXInterfaceLanguage";

#pragma mark - Preference

static NSString *NXInterfaceLanguageRawValue(NXInterfaceLanguage language)
{
    switch(language)
    {
        case NXInterfaceLanguageEnglish:
            return @"en";
        case NXInterfaceLanguageSimplifiedChinese:
            return @"zh-Hans";
        case NXInterfaceLanguageSystem:
        default:
            return @"system";
    }
}

NXInterfaceLanguage NXInterfaceLanguageCurrent(void)
{
    NSString *raw = [[NSUserDefaults standardUserDefaults] stringForKey:NXInterfaceLanguageDefaultsKey];
    if([raw isEqualToString:@"en"]) return NXInterfaceLanguageEnglish;
    if([raw isEqualToString:@"zh-Hans"]) return NXInterfaceLanguageSimplifiedChinese;
    return NXInterfaceLanguageSystem;
}

void NXInterfaceLanguageSet(NXInterfaceLanguage language)
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:NXInterfaceLanguageRawValue(language) forKey:NXInterfaceLanguageDefaultsKey];

    // AppleLanguages is what CFBundle uses to pick a .lproj at launch, so this
    // is what makes the SwiftUI parts of the interface and the strings that the
    // system itself draws follow the choice as well. Takes effect on restart.
    switch(language)
    {
        case NXInterfaceLanguageEnglish:
            [defaults setObject:@[@"en"] forKey:@"AppleLanguages"];
            break;
        case NXInterfaceLanguageSimplifiedChinese:
            [defaults setObject:@[@"zh-Hans"] forKey:@"AppleLanguages"];
            break;
        case NXInterfaceLanguageSystem:
        default:
            [defaults removeObjectForKey:@"AppleLanguages"];
            break;
    }

    [defaults synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:NXInterfaceLanguageDidChangeNotification
                                                        object:nil];
}

static BOOL NXSystemPrefersChinese(void)
{
    NSString *preferred = [NSLocale preferredLanguages].firstObject;
    if(preferred.length == 0) return NO;
    if([preferred hasPrefix:@"zh-Hans"] || [preferred hasPrefix:@"zh-CN"]) return YES;
    if([preferred isEqualToString:@"zh"]) return YES;
    return NO;
}

BOOL NXInterfaceLanguageIsChinese(void)
{
    switch(NXInterfaceLanguageCurrent())
    {
        case NXInterfaceLanguageEnglish:
            return NO;
        case NXInterfaceLanguageSimplifiedChinese:
            return YES;
        case NXInterfaceLanguageSystem:
        default:
            return NXSystemPrefersChinese();
    }
}

NSString *NXInterfaceLanguageDisplayName(NXInterfaceLanguage language)
{
    switch(language)
    {
        case NXInterfaceLanguageEnglish:
            return @"English";
        case NXInterfaceLanguageSimplifiedChinese:
            return @"简体中文";
        case NXInterfaceLanguageSystem:
        default:
            return NXInterfaceLanguageIsChinese() ? @"跟随系统" : @"Follow System";
    }
}

#pragma mark - Translation table

// Every key here is a string that the UI assigns to a label, a cell title, a
// navigation title or an alert title/button. Translation happens on display
// only, so no value that the app stores or compares is ever modified.
static NSDictionary<NSString *, NSString *> *NXEnglishToChinese(void)
{
    static NSDictionary<NSString *, NSString *> *table = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        table = @{
            // MARK: Generic actions
            @"Cancel" : @"取消",
            @"Close" : @"关闭",
            @"Done" : @"完成",
            @"Save" : @"保存",
            @"Save File" : @"保存文件",
            @"Delete" : @"删除",
            @"Remove" : @"移除",
            @"Copy" : @"拷贝",
            @"Move" : @"移动",
            @"Rename" : @"重命名",
            @"Share" : @"共享",
            @"Import" : @"导入",
            @"Export" : @"导出",
            @"Select" : @"选择",
            @"New" : @"新建",
            @"Paste" : @"粘贴",
            @"Submit" : @"提交",
            @"Proceed" : @"继续",
            @"Continue" : @"继续",
            @"Complete" : @"完成",
            @"Reboot" : @"重启",
            @"Power Off" : @"关机",
            @"Install" : @"安装",
            @"Run" : @"运行",
            @"Open" : @"打开",
            @"Add" : @"添加",
            @"Later" : @"稍后",
            @"Note" : @"备注",
            @"Warning" : @"警告",
            @"Error" : @"错误",

            // MARK: Tabs, root screens
            @"Projects" : @"项目",
            @"Settings" : @"设置",
            @"Switcher" : @"切换器",
            @"Development" : @"开发版",
            @"Native Performance" : @"原生性能",
            @"Applications" : @"应用",
            @"Utilities" : @"实用工具",
            @"Kernel Extensions" : @"内核扩展",
            @"kernel extension" : @"内核扩展",
            @"Product Name" : @"产品名称",
            @"Empty Editor" : @"空编辑器",
            @"Contains no messages" : @"没有消息",
            @"Issue Navigator" : @"问题导航器",
            @"Internal" : @"内部",
            @"Linker" : @"链接器",

            // MARK: Projects / templates
            @"App" : @"应用",
            @"UI app for iPhone & iPad" : @"适用于 iPhone 与 iPad 的界面应用",
            @"Command Line Tool" : @"命令行工具",
            @"Headless iOS app" : @"无界面的 iOS 应用",
            @"Library" : @"库",
            @"Library project" : @"库项目",
            @"Ksurface Kernel Extension" : @"Ksurface 内核扩展",
            @"Extend the ksurface microkernel your self" : @"自行扩展 ksurface 微内核",

            // MARK: File browser
            @"Project" : @"项目",
            @"Browse SDK" : @"浏览 SDK",
            @"Browse Cache" : @"浏览缓存",
            @"Configure" : @"配置",
            @"Get Info" : @"显示简介",
            @"Filename" : @"文件名",
            @"This action cannot be undone." : @"此操作无法撤销。",
            @"Folder" : @"文件夹",
            @"Alias" : @"别名",

            // MARK: File info
            @"Name" : @"名称",
            @"Kind" : @"种类",
            @"Size" : @"大小",
            @"On Disk" : @"占用空间",
            @"Target" : @"目标",
            @"Where" : @"位置",
            @"General" : @"通用",
            @"Created" : @"创建时间",
            @"Modified" : @"修改时间",
            @"Dates" : @"日期",
            @"Owner" : @"所有者",
            @"Group" : @"群组",
            @"Permissions" : @"权限",
            @"Protection" : @"保护",
            @"Ownership" : @"所有权",
            @"Type" : @"类型",
            @"Inode" : @"索引节点",
            @"Hard Links" : @"硬链接",
            @"Flags" : @"标志",
            @"Advanced" : @"高级",
            @"Extended Attributes" : @"扩展属性",
            @"Regular File" : @"普通文件",
            @"Directory" : @"目录",
            @"Symbolic Link" : @"符号链接",
            @"Socket" : @"套接字",
            @"Character Device" : @"字符设备",
            @"Block Device" : @"块设备",
            @"Unknown" : @"未知",
            @"None" : @"无",
            @"Complete Unless Open" : @"打开期间完整保护",
            @"Until First Unlock" : @"首次解锁前",

            // MARK: Project configuration
            @"Clang Flags" : @"Clang 编译标志",
            @"Swift Flags" : @"Swift 编译标志",
            @"Other Linker Flags" : @"其他链接器标志",
            @"Add Flag…" : @"添加标志…",
            @"Add Flag" : @"添加标志",
            @"Edit Flag" : @"编辑标志",
            @"Deployment" : @"部署",
            @"Build Flags" : @"编译标志",
            @"Display Name" : @"显示名称",
            @"Executable" : @"可执行文件",
            @"Bundle Identifier" : @"套装标识符",
            @"Bundle Version" : @"套装版本",
            @"Bundle Short Version" : @"套装短版本",
            @"Deployment Target" : @"部署目标",
            @"Not Set" : @"未设置",
            @"Hello" : @"你好",

            // MARK: Settings root
            @"Toolchain" : @"工具链",
            @"Management" : @"管理",
            @"Customization" : @"自定义",
            @"Credits" : @"致谢",
            @"Language" : @"语言",

            // MARK: Toolchain
            @"Features" : @"功能",
            @"Actions" : @"操作",
            @"Incremental Build" : @"增量编译",
            @"Remote Compilation Daemon" : @"远程编译守护进程",
            @"Threads" : @"线程",
            @"Clear Module Cache" : @"清除模块缓存",
            @"Clear Project Cache" : @"清除项目缓存",
            @"An incremental build compiles only the parts of the code that have changed, reducing build times by avoiding a full rebuild of the entire project." : @"增量编译只编译代码中发生改动的部分，避免整个项目全部重新编译，从而缩短编译时间。",
            @"Using a remote daemon process means that Nyxian does not compile the code directly, it hands it over to a remote daemon process that still runs on your device, which means that if LLVM crashes it will not take Nyxian with it and also it would gurantee that the memory is destroyed after compilation and no broken LLVM state is still present." : @"使用远程守护进程意味着 Nyxian 不直接编译代码，而是交给仍运行在你设备上的远程守护进程处理：这样即使 LLVM 崩溃也不会连带 Nyxian，并且能保证编译结束后内存被释放，不残留损坏的 LLVM 状态。",
            @"Threading in compilation refers to the compiler's ability to perform tasks in parallel like parsing, code generation, and optimization across multiple CPU threads to speed up the build process." : @"编译线程化指编译器能够跨多个 CPU 线程并行执行解析、代码生成和优化等任务，以加快编译速度。",
            @"This clears caches that were created for performance." : @"这会清除为提高性能而创建的缓存。",

            // MARK: Management
            @"Browse Virtual File System" : @"浏览虚拟文件系统",
            @"Installed Root Certificate Authorities" : @"已安装的根证书颁发机构",
            @"Installed Applications" : @"已安装的应用",
            @"Installed KEXTs" : @"已安装的 KEXT",
            @"Clear IconCache" : @"清除图标缓存",
            @"Userspace Reboot" : @"用户空间重启",
            @"Reload Daemons" : @"重新载入守护进程",
            @"Clear Application Caches" : @"清除应用缓存",
            @"Restore Virtual Environment" : @"恢复虚拟环境",
            @"Restore Everything" : @"恢复全部内容",
            @"Clearing Application Caches" : @"正在清除应用缓存",
            @"Clearing Application Caches failed" : @"清除应用缓存失败",
            @"Keep Caches" : @"保留缓存",
            @"Restoring" : @"正在恢复",
            @"Restore failed" : @"恢复失败",
            @"Keep Data" : @"保留数据",
            @"All application caches will be wiped, this can have consequences, but it will result in less data being in use. (Some people like that for performance reasons)" : @"所有应用缓存都将被清除。这可能会产生影响，但会减少占用的数据量。（有些人出于性能考虑喜欢这样做）",
            @"All apps, kexts, binaries and data containers in the virtual environment will be wiped." : @"虚拟环境中的所有应用、kext、二进制文件和数据容器都将被清除。",
            @"All projects, configurations, kexts, apps, binaries and data containers in the virtual environment will be wiped." : @"虚拟环境中的所有项目、配置、kext、应用、二进制文件和数据容器都将被清除。",

            // MARK: Customization
            @"Credentials" : @"凭据",
            @"Themes" : @"主题",
            @"Theme" : @"主题",
            @"Icons" : @"图标",
            @"Username" : @"用户名",
            @"Anonym" : @"匿名",
            @"Hostname" : @"主机名",
            @"Font Size" : @"字号",
            @"Show Line Numbers" : @"显示行号",
            @"Show Spaces" : @"显示空格",
            @"Wrap Lines" : @"自动换行",
            @"Show Line Breaks" : @"显示换行符",
            @"Autoindent" : @"自动缩进",

            // MARK: Credits
            @"Team" : @"团队",
            @"Security Researchers" : @"安全研究人员",
            @"Contributors" : @"贡献者",
            @"Design & Icons" : @"设计与图标",
            @"Open Source Projects" : @"开源项目",
            @"Externals" : @"外部项目",

            // MARK: Signing
            @"Certificate password" : @"证书密码",
            @"Validating certificate…" : @"正在验证证书…",
            @"Validate and Continue" : @"验证并继续",
            @"Certificate Selected" : @"已选择证书",
            @"Select Certificate" : @"选择证书",
            @"PKCS#12 certificate (.p12 or .pfx)" : @"PKCS#12 证书（.p12 或 .pfx）",
            @"Extension Not Found" : @"未找到扩展",
            @"Unsupported Provisioning Profile" : @"不受支持的描述文件",
            @"Signing Isn't Set Up" : @"尚未配置签名",
            @"Nyxian needs a signing certificate to install and launch the apps you build. Without one you can still write and compile code, but you won't be able to run it on this device." : @"Nyxian 需要签名证书才能安装并启动你构建的应用。没有证书你仍然可以编写和编译代码，但无法在本设备上运行。",
            @"Restart Nyxian" : @"重新启动 Nyxian",

            // MARK: Applications management
            @"Clear Data Container" : @"清除数据容器",
            @"Browse Bundle" : @"浏览应用包",
            @"Browse Container" : @"浏览容器",
            @"Validating" : @"正在验证",
            @"Installing" : @"正在安装",

            // MARK: Editor
            @"No Definition Found" : @"未找到定义",
            @"Could not find a definition for the symbol at the cursor." : @"无法找到光标处符号的定义。",
            @"Jump To Definition" : @"跳转到定义",

            // MARK: Boot / recovery configuration
            @"Load kexts at boot" : @"启动时载入 kext",
            @"Obfuscate Log" : @"混淆日志",
            @"Filesystem Sandbox" : @"文件系统沙盒",
            @"Verbose Boot" : @"详细启动信息",
            @"Enforcing" : @"强制",
            @"Permissive" : @"宽松",
            @"Disabled" : @"已禁用",
            @"Enforce" : @"强制",
            @"Allow Permissive" : @"允许宽松模式",
            @"Disable Checks" : @"禁用检查",
            @"Every entitlement check runs. A process without the entitlement for an action is denied. Recommended." : @"每一项权限检查都会执行。没有相应权限的进程会被拒绝。推荐使用。",
            @"Every entitlement check runs and denials are logged, but nothing is blocked. For finding the entitlements a program is missing." : @"执行每一项权限检查并记录被拒绝的请求，但不阻止任何操作。用于排查程序缺少哪些权限。",
            @"No entitlement checks run. Every process is allowed everything the kernel surface offers." : @"不执行任何权限检查。每个进程都可以使用内核提供的全部能力。",
            @"Processes will no longer be stopped from doing what they have no entitlement for. Denials are only logged." : @"进程不会再因为缺少权限而被阻止，只会记录被拒绝的操作。",
            @"Entitlement checks will not run at all. Every process, untrusted ones included, gets every privilege." : @"完全不再执行权限检查。包括不受信任的进程在内，每个进程都获得全部特权。",
            @"Use 24-hour clock" : @"使用 24 小时制",
            @"Import Recovery Theme…" : @"导入恢复模式主题…",
            @"Use Stock Recovery Theme" : @"使用内置恢复模式主题",
            @"Restore Defaults" : @"恢复默认设置",
            @"Boot failed" : @"启动失败",
            @"Recovery" : @"恢复模式",
            @"System" : @"系统",
            @"Data" : @"数据",
            @"Cache" : @"缓存",
            @"Internal Storage" : @"内部存储",
            @"Allow rollback" : @"允许回滚",
            @"Advanced Wipe" : @"高级清除",
            @"Format Data" : @"格式化 Data 分区",
            @"Factory Reset" : @"恢复出厂设置",
            @"Wipe" : @"清除",
            @"Repair or Change File System" : @"修复或更改文件系统",
            @"Type yes to continue" : @"输入 yes 继续",
            @"Force remove (skip uninstaller)" : @"强制移除（跳过卸载程序）",
            @"Flash ROM" : @"刷入 ROM",
            @"Unflash ROM" : @"取消刷入 ROM",
            @"Nyxian Files" : @"Nyxian 文件",
            @"Terminal" : @"终端",
            @"System Files" : @"系统文件",
            @"Reload Theme" : @"重新载入主题",
            @"Update TrustStore" : @"更新信任存储",
            @"Update Nyxian" : @"更新 Nyxian",
            @"no trusted keys: no TrustStore it accepts yet (missing, too old or tampered with), it needs the online one" : @"没有可信密钥：尚无它接受的 TrustStore（缺失、过于陈旧或被篡改），需要联网获取。",
            @"no TSS key" : @"没有 TSS 密钥",
            @"unknown dyld error" : @"未知的 dyld 错误",
            @"Couldn't get remote compilation daemon instance." : @"无法获取远程编译守护进程实例。",
            @"Couldn't keep connection with remote compilation service instance." : @"无法与远程编译服务保持连接。",

            // MARK: Signals (crash report helper)
            @"SIGHUP: Hangup detected on controlling terminal" : @"SIGHUP：控制终端挂断",
            @"SIGINT: Interrupt from keyboard" : @"SIGINT：来自键盘的中断",
            @"SIGQUIT: Quit from keyboard" : @"SIGQUIT：来自键盘的退出",
            @"SIGILL: Illegal Instruction" : @"SIGILL：非法指令",
            @"SIGTRAP: Trace/breakpoint trap" : @"SIGTRAP：跟踪/断点陷阱",
            @"SIGABRT: Abort signal" : @"SIGABRT：中止信号",
            @"SIGBUS: Bus error (bad memory access)" : @"SIGBUS：总线错误（内存访问异常）",
            @"SIGFPE: Floating-point exception" : @"SIGFPE：浮点异常",
            @"SIGKILL: Kill signal (forced termination)" : @"SIGKILL：强制终止信号",
            @"SIGUSR1: User-defined signal 1" : @"SIGUSR1：用户自定义信号 1",
            @"SIGSEGV: Segmentation fault (invalid memory reference)" : @"SIGSEGV：段错误（无效的内存引用）",
            @"SIGUSR2: User-defined signal 2" : @"SIGUSR2：用户自定义信号 2",
            @"SIGPIPE: Broken pipe" : @"SIGPIPE：管道破裂",
            @"SIGALRM: Timer signal from alarm()" : @"SIGALRM：alarm() 定时器信号",
            @"SIGTERM: Termination signal" : @"SIGTERM：终止信号",
            @"SIGCHLD: Child process stopped or terminated" : @"SIGCHLD：子进程停止或终止",
            @"SIGCONT: Continue if stopped" : @"SIGCONT：继续执行已停止的进程",
            @"SIGSTOP: Stop process" : @"SIGSTOP：停止进程",
            @"SIGTSTP: Stop typed at terminal" : @"SIGTSTP：终端输入的停止",
            @"SIGTTIN: Terminal input for background process" : @"SIGTTIN：后台进程请求终端输入",
            @"SIGTTOU: Terminal output for background process" : @"SIGTTOU：后台进程请求终端输出",
            @"SIGURG: Urgent condition on socket" : @"SIGURG：套接字出现紧急状况",
            @"SIGXCPU: CPU time limit exceeded" : @"SIGXCPU：超出 CPU 时间限制",
            @"SIGXFSZ: File size limit exceeded" : @"SIGXFSZ：超出文件大小限制",
            @"SIGVTALRM: Virtual alarm clock" : @"SIGVTALRM：虚拟定时器信号",
            @"SIGPROF: Profiling timer expired" : @"SIGPROF：性能分析计时器到期",
            @"SIGWINCH: Window resize signal" : @"SIGWINCH：窗口尺寸变化信号",
            @"SIGSYS: Bad system call" : @"SIGSYS：错误的系统调用",

            // MARK: Language picker
            @"Interface Language" : @"界面语言",
            @"Follow System" : @"跟随系统",
            @"Follow System Language" : @"跟随系统语言",
            @"Restart Required" : @"需要重新启动",
            @"The interface language will change after Nyxian restarts." : @"界面语言将在 Nyxian 重新启动后生效。",
            @"Restart Now" : @"立即重启",
            @"Nyxian will restart to apply the language." : @"Nyxian 将重新启动以应用该语言。",
        };
    });
    return table;
}

#pragma mark - Lookup

static NSString *NXApplyPatternRules(NSString *string)
{
    // "<name> Info" -> "<name> 信息"  (FileInfoViewController title)
    if([string hasSuffix:@" Info"] && string.length > 5)
    {
        return [[string substringToIndex:string.length - 5] stringByAppendingString:@" 信息"];
    }

    if([string hasSuffix:@"?"])
    {
        // 'Are you sure you want to remove "X"?' -> '确定要移除 "X" 吗？'
        NSString *const removePrefix = @"Are you sure you want to remove ";
        if([string hasPrefix:removePrefix] && string.length > removePrefix.length + 1)
        {
            NSString *name = [string substringWithRange:NSMakeRange(removePrefix.length,
                                        string.length - removePrefix.length - 1)];
            return [NSString stringWithFormat:@"确定要移除 %@ 吗？", name];
        }

        // 'Install "X"?' -> '确定要安装 "X" 吗？'
        NSString *const installPrefix = @"Install ";
        if([string hasPrefix:installPrefix] && string.length > installPrefix.length + 1)
        {
            NSString *name = [string substringWithRange:NSMakeRange(installPrefix.length,
                                        string.length - installPrefix.length - 1)];
            return [NSString stringWithFormat:@"确定要安装 %@ 吗？", name];
        }
    }

    return nil;
}

NSString *NXLocalized(NSString *string)
{
    if(![string isKindOfClass:[NSString class]] || string.length == 0) return string;
    if(!NXInterfaceLanguageIsChinese()) return string;

    NSString *translated = NXEnglishToChinese()[string];
    if(translated != nil) return translated;

    translated = NXApplyPatternRules(string);
    if(translated != nil) return translated;

    return string;
}

#pragma mark - Restart

BOOL NXRestartApplication(void)
{
    typedef void (*NXRestartFunction)(void);
    static NXRestartFunction restart = NULL;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        restart = (NXRestartFunction)dlsym(RTLD_DEFAULT, "PERestartSelf");
    });
    if(restart == NULL) return NO;
    restart();
    return YES;
}

#pragma mark - UIKit swizzling

// The whole interface is built from localised-free literals, so instead of
// rewriting hundreds of call sites the display path is intercepted once here.
// Only the rendered text is touched; the values the app keeps are untouched.

@interface UILabel (NyxianI18n)
- (void)nx_setText:(NSString *)text;
@end

@implementation UILabel (NyxianI18n)
- (void)nx_setText:(NSString *)text
{
    [self nx_setText:NXLocalized(text)];
}
@end

@interface UITextField (NyxianI18n)
- (void)nx_setPlaceholder:(NSString *)placeholder;
@end

@implementation UITextField (NyxianI18n)
- (void)nx_setPlaceholder:(NSString *)placeholder
{
    [self nx_setPlaceholder:NXLocalized(placeholder)];
}
@end

@interface UISearchBar (NyxianI18n)
- (void)nx_setPlaceholder:(NSString *)placeholder;
@end

@implementation UISearchBar (NyxianI18n)
- (void)nx_setPlaceholder:(NSString *)placeholder
{
    [self nx_setPlaceholder:NXLocalized(placeholder)];
}
@end

@interface UIButton (NyxianI18n)
- (void)nx_setTitle:(NSString *)title forState:(UIControlState)state;
@end

@implementation UIButton (NyxianI18n)
- (void)nx_setTitle:(NSString *)title forState:(UIControlState)state
{
    [self nx_setTitle:NXLocalized(title) forState:state];
}
@end

@interface UIViewController (NyxianI18n)
- (void)nx_setTitle:(NSString *)title;
@end

@implementation UIViewController (NyxianI18n)
- (void)nx_setTitle:(NSString *)title
{
    [self nx_setTitle:NXLocalized(title)];
}
@end

@interface UINavigationItem (NyxianI18n)
- (void)nx_setTitle:(NSString *)title;
- (instancetype)nx_initWithTitle:(NSString *)title;
@end

@implementation UINavigationItem (NyxianI18n)
- (void)nx_setTitle:(NSString *)title
{
    [self nx_setTitle:NXLocalized(title)];
}
- (instancetype)nx_initWithTitle:(NSString *)title
{
    return [self nx_initWithTitle:NXLocalized(title)];
}
@end

@interface UIBarButtonItem (NyxianI18n)
- (void)nx_setTitle:(NSString *)title;
- (instancetype)nx_initWithTitle:(NSString *)title
                           style:(UIBarButtonItemStyle)style
                          target:(id)target
                          action:(SEL)action;
@end

@implementation UIBarButtonItem (NyxianI18n)
- (void)nx_setTitle:(NSString *)title
{
    [self nx_setTitle:NXLocalized(title)];
}
- (instancetype)nx_initWithTitle:(NSString *)title
                           style:(UIBarButtonItemStyle)style
                          target:(id)target
                          action:(SEL)action
{
    return [self nx_initWithTitle:NXLocalized(title) style:style target:target action:action];
}
@end

@interface UITabBarItem (NyxianI18n)
- (void)nx_setTitle:(NSString *)title;
- (instancetype)nx_initWithTitle:(NSString *)title
                           image:(UIImage *)image
                             tag:(NSInteger)tag;
- (instancetype)nx_initWithTitle:(NSString *)title
                           image:(UIImage *)image
                   selectedImage:(UIImage *)selectedImage;
@end

@implementation UITabBarItem (NyxianI18n)
- (void)nx_setTitle:(NSString *)title
{
    [self nx_setTitle:NXLocalized(title)];
}
- (instancetype)nx_initWithTitle:(NSString *)title
                           image:(UIImage *)image
                             tag:(NSInteger)tag
{
    return [self nx_initWithTitle:NXLocalized(title) image:image tag:tag];
}
- (instancetype)nx_initWithTitle:(NSString *)title
                           image:(UIImage *)image
                   selectedImage:(UIImage *)selectedImage
{
    return [self nx_initWithTitle:NXLocalized(title) image:image selectedImage:selectedImage];
}
@end

@interface UISegmentedControl (NyxianI18n)
- (void)nx_setTitle:(NSString *)title forSegmentAtIndex:(NSUInteger)segment;
@end

@implementation UISegmentedControl (NyxianI18n)
- (void)nx_setTitle:(NSString *)title forSegmentAtIndex:(NSUInteger)segment
{
    [self nx_setTitle:NXLocalized(title) forSegmentAtIndex:segment];
}
@end

@interface UIAlertAction (NyxianI18n)
+ (instancetype)nx_actionWithTitle:(NSString *)title
                             style:(UIAlertActionStyle)style
                           handler:(void (^)(UIAlertAction *action))handler;
@end

@implementation UIAlertAction (NyxianI18n)
+ (instancetype)nx_actionWithTitle:(NSString *)title
                             style:(UIAlertActionStyle)style
                           handler:(void (^)(UIAlertAction *action))handler
{
    return [self nx_actionWithTitle:NXLocalized(title) style:style handler:handler];
}
@end

@interface UIAlertController (NyxianI18n)
+ (instancetype)nx_alertControllerWithTitle:(NSString *)title
                                   message:(NSString *)message
                            preferredStyle:(UIAlertControllerStyle)preferredStyle;
@end

@implementation UIAlertController (NyxianI18n)
+ (instancetype)nx_alertControllerWithTitle:(NSString *)title
                                   message:(NSString *)message
                            preferredStyle:(UIAlertControllerStyle)preferredStyle
{
    return [self nx_alertControllerWithTitle:NXLocalized(title)
                                    message:NXLocalized(message)
                             preferredStyle:preferredStyle];
}
@end

#pragma mark - Swizzling helpers

// The interface is built from non-localised literals, so instead of rewriting
// hundreds of call sites the display path is intercepted once. Only the rendered
// text is touched; the values the app keeps are untouched.

static void NXSwizzleInstanceMethod(Class cls, SEL original, SEL replacement)
{
    Method source = class_getInstanceMethod(cls, original);
    Method target = class_getInstanceMethod(cls, replacement);
    if(source == NULL || target == NULL) return;
    method_exchangeImplementations(source, target);
}

static void NXSwizzleClassMethod(Class cls, SEL original, SEL replacement)
{
    Method source = class_getClassMethod(cls, original);
    Method target = class_getClassMethod(cls, replacement);
    if(source == NULL || target == NULL) return;
    method_exchangeImplementations(source, target);
}

static void NXInstallSwizzles(void)
{
    static BOOL installed = NO;
    if(installed) return;
    installed = YES;
    @try
    {
        NXSwizzleInstanceMethod([UILabel class], @selector(setText:), @selector(nx_setText:));

        NXSwizzleInstanceMethod([UITextField class], @selector(setPlaceholder:),
                                @selector(nx_setPlaceholder:));
        NXSwizzleInstanceMethod([UISearchBar class], @selector(setPlaceholder:),
                                @selector(nx_setPlaceholder:));

        NXSwizzleInstanceMethod([UIButton class], @selector(setTitle:forState:),
                                @selector(nx_setTitle:forState:));

        NXSwizzleInstanceMethod([UIViewController class], @selector(setTitle:),
                                @selector(nx_setTitle:));

        NXSwizzleInstanceMethod([UINavigationItem class], @selector(setTitle:),
                                @selector(nx_setTitle:));
        NXSwizzleInstanceMethod([UINavigationItem class], @selector(initWithTitle:),
                                @selector(nx_initWithTitle:));

        NXSwizzleInstanceMethod([UIBarButtonItem class], @selector(setTitle:),
                                @selector(nx_setTitle:));
        NXSwizzleInstanceMethod([UIBarButtonItem class],
                                @selector(initWithTitle:style:target:action:),
                                @selector(nx_initWithTitle:style:target:action:));

        NXSwizzleInstanceMethod([UITabBarItem class], @selector(setTitle:),
                                @selector(nx_setTitle:));
        NXSwizzleInstanceMethod([UITabBarItem class], @selector(initWithTitle:image:tag:),
                                @selector(nx_initWithTitle:image:tag:));
        NXSwizzleInstanceMethod([UITabBarItem class],
                                @selector(initWithTitle:image:selectedImage:),
                                @selector(nx_initWithTitle:image:selectedImage:));

        NXSwizzleInstanceMethod([UISegmentedControl class],
                                @selector(setTitle:forSegmentAtIndex:),
                                @selector(nx_setTitle:forSegmentAtIndex:));

        NXSwizzleClassMethod([UIAlertAction class],
                             @selector(actionWithTitle:style:handler:),
                             @selector(nx_actionWithTitle:style:handler:));

        NXSwizzleClassMethod([UIAlertController class],
                             @selector(alertControllerWithTitle:message:preferredStyle:),
                             @selector(nx_alertControllerWithTitle:message:preferredStyle:));

        NSLog(@"[nyxian-i18n] swizzles installed");
    }
    @catch(NSException *exception)
    {
        NSLog(@"[nyxian-i18n] swizzling aborted: %@", exception);
    }
}

#pragma mark - Retranslation pass

// Swizzling only affects text set from that point on, so whatever is already on
// screen is walked once and translated in place. Running this after the interface
// has been built is also what keeps a failure here from taking the app down at
// launch: Nyxian boots in its original state and translation is applied late.

static void NXRetranslateView(UIView *view)
{
    if(view == nil) return;

    @try
    {
        if([view isKindOfClass:[UILabel class]])
        {
            UILabel *label = (UILabel *)view;
            NSString *translated = NXLocalized(label.text);
            if(translated != label.text) label.text = translated;
        }
        else if([view isKindOfClass:[UIButton class]])
        {
            UIButton *button = (UIButton *)view;
            NSString *title = [button titleForState:UIControlStateNormal];
            if(title.length != 0)
            {
                [button setTitle:NXLocalized(title) forState:UIControlStateNormal];
            }
        }
        else if([view isKindOfClass:[UITextField class]])
        {
            UITextField *field = (UITextField *)view;
            if(field.placeholder.length != 0) field.placeholder = NXLocalized(field.placeholder);
        }
        else if([view isKindOfClass:[UISearchBar class]])
        {
            UISearchBar *bar = (UISearchBar *)view;
            if(bar.placeholder.length != 0) bar.placeholder = NXLocalized(bar.placeholder);
        }
        else if([view isKindOfClass:[UISegmentedControl class]])
        {
            UISegmentedControl *control = (UISegmentedControl *)view;
            for(NSUInteger index = 0; index < control.numberOfSegments; index++)
            {
                NSString *title = [control titleForSegmentAtIndex:index];
                if(title.length != 0)
                {
                    [control setTitle:NXLocalized(title) forSegmentAtIndex:index];
                }
            }
        }
    }
    @catch(NSException *exception)
    {
        NSLog(@"[nyxian-i18n] skipped %@: %@", NSStringFromClass([view class]), exception);
    }

    for(UIView *child in view.subviews)
    {
        NXRetranslateView(child);
    }
}

static void NXRetranslateBar(void)
{
    @try
    {
        UIApplication *application = [UIApplication sharedApplication];
        for(UIWindow *window in application.windows)
        {
            NXRetranslateView(window);
            UIViewController *root = window.rootViewController;
            if(root != nil) NXRetranslateView(root.view);
        }
    }
    @catch(NSException *exception)
    {
        NSLog(@"[nyxian-i18n] retranslation aborted: %@", exception);
    }
}

void NXRetranslateHierarchy(void)
{
    NXRetranslateBar();

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        NXRetranslateBar();
    });
}

static void NXStartTranslation(void)
{
    NXInstallSwizzles();
    NXRetranslateHierarchy();
}

__attribute__((constructor)) static void NXLocalizationLoad(void)
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter]
            addObserverForName:UIApplicationDidFinishLaunchingNotification
                        object:nil
                         queue:[NSOperationQueue mainQueue]
                    usingBlock:^(NSNotification *note) {
            NXStartTranslation();
        }];
        NXStartTranslation();
    });
}
