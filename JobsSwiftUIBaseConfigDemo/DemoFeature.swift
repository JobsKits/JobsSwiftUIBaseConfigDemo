//
//  DemoFeature.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年6月30日，星期二.
//

import SwiftUI
#if DEBUG
import JobsSwiftUIDebugPanel
#endif

/// Demo 的单一数据源：一个枚举值同时提供标题、说明、图标和目标页面。
/// `CaseIterable` 会为这种不带关联值的枚举自动生成 `allCases`，用于遍历全部 Demo。
/// `Identifiable` 要求每项提供稳定且唯一的 `id`，让 ForEach 能识别插入、删除、移动的是哪一项。
enum DemoFeature: String, CaseIterable, Identifiable {
    case textImage
    case buttonMenu
    case inputFields
    case controlValues
    case pickers
    case voicePlayback
    case progressGauge
    case listForm
    case messageList
    case contactIndex
    case avatarHistory
    case mediaGrid
    case moments
    case appDoor
    case cellContextMenu
    case navigation
    case directionalPush
    case alertDialog
    case presentation
    case layout
    case tabPage
    case disclosureOutline
    case asyncLinkShare
    case externalURL
    case flutterBridge
    case unityBridge
    case webBridge
    case webSocket
    case pdfPreview
    case traitChange
    case animation
    case constraintAnimations
    case timer
    case countdownButton = "countdown-button"
    case fmdb
    case realm
    case coreData
    case jobsMobileDB
    case rustOCR
    case jobsRemoteKits
    case appJump
#if DEBUG
    case debugPanel
#endif
    
    /// rawValue 对每个 case 唯一且稳定，适合作为视图身份和持久化值。
    var id: String { rawValue }

    static let databaseFeatures: [DemoFeature] = [.fmdb,
                                                  .realm,
                                                  .coreData,
                                                  .jobsMobileDB]

    /// Swift 允许只含一个表达式的分支省略 `return`。
    var title: String {
        switch self {
        /// 文本与图片 Demo 的列表标题。
        case .textImage: "Text / Label / Image"
        /// 按钮与菜单 Demo 的列表标题。
        case .buttonMenu: "Button / Menu / ControlGroup"
        /// 输入控件 Demo 的列表标题。
        case .inputFields: "TextField / SecureField / TextEditor"
        /// 数值控件 Demo 的列表标题。
        case .controlValues: "Toggle / Slider / Stepper"
        /// 选择控件 Demo 的列表标题。
        case .pickers: "Picker / DatePicker / ColorPicker"
        /// 语音播放 Demo 的列表标题。
        case .voicePlayback: AppText.text("语音消息与倍速播放")
        /// 进度与仪表盘 Demo 的列表标题。
        case .progressGauge: "ProgressView / Gauge"
        /// 列表与表单 Demo 的列表标题。
        case .listForm: "List / Form / Section"
        case .messageList: AppText.text("消息")
        case .contactIndex: AppText.text("联系人字母索引")
        /// 演示下拉放大与历史媒体头像。
        case .avatarHistory: AppText.text("下拉头像为轮播图")
        case .mediaGrid: AppText.text("九宫格")
        case .moments: AppText.text("朋友圈")
        case .appDoor: AppText.text("登录与注册")
        case .cellContextMenu: AppText.text("长按 Cell 菜单")
        /// 导航 Demo 的列表标题。
        case .navigation: "NavigationStack / Toolbar"
        /// 自定义方向 Push Demo 的列表标题。
        case .directionalPush: "Directional Push VC"
        /// 弹窗 Demo 的列表标题。
        case .alertDialog: "Alert / ConfirmationDialog"
        /// 模态展示 Demo 的列表标题。
        case .presentation: "Sheet / Popover / FullScreenCover"
        /// 布局 Demo 的列表标题。
        case .layout: "ScrollView / LazyVGrid / Grid"
        /// 分页 Demo 的列表标题。
        case .tabPage: AppText.text("TabView 分页")
        /// 折叠树 Demo 的列表标题。
        case .disclosureOutline: "DisclosureGroup / OutlineGroup"
        /// 异步图片、链接与分享 Demo 的列表标题。
        case .asyncLinkShare: "AsyncImage / Link / ShareLink"
        case .externalURL: AppText.text("打开外部 URL")
        case .flutterBridge: AppText.text("Flutter 双向通信")
        case .unityBridge: "Unity as a Library"
        case .webBridge: "SwiftUI ↔ JavaScript"
        /// 局域网 WebSocket 文本通信。
        case .webSocket: AppText.text("WebSocket 双向通信")
        case .pdfPreview: AppText.text("PDF 预览")
        case .traitChange: AppText.text("界面环境变化")
        /// 动画 Demo 的列表标题。
        case .animation: "Animation / Transition"
        case .constraintAnimations: AppText.text("约束动画")
        /// 计时器 Demo 的列表标题。
        case .timer: AppText.text("Timer 定时器")
        case .countdownButton: AppText.text("倒计时按钮")
        case .fmdb: AppText.text("FMDB 本地数据库")
        case .realm: AppText.text("Realm 本地数据库")
        /// 使用实际 SQLite 存储的 Core Data 教学入口。
        case .coreData: AppText.text("Core Data 本地数据库")
        case .jobsMobileDB: "JobsMobileDB"
        case .jobsRemoteKits: "JobsRemoteKits"
        case .rustOCR: AppText.text("Rust OCR 离线识别")
        case .appJump: AppText.text("应用间跳转")
#if DEBUG
        /// Debug 专属的独立 SwiftUI 调试框架。
        case .debugPanel: AppText.text("SwiftUI Debug 调试面板")
#endif
        }
    }

    var subtitle: String {
        switch self {
        /// 概括文本和图片页面的能力。
        case .textImage: AppText.text("文本、Label、SF Symbols 与基础图片展示")
        /// 概括按钮和菜单页面的能力。
        case .buttonMenu: AppText.text("按钮样式、菜单、按钮组和角色按钮")
        /// 概括输入页面的能力。
        case .inputFields: AppText.text("单行输入、密码输入、多行文本和键盘焦点")
        /// 概括数值控件页面的能力。
        case .controlValues: AppText.text("开关、滑杆、步进器等数值交互")
        /// 概括选择控件页面的能力。
        case .pickers: AppText.text("分段选择、滚轮选择、日期和颜色选择")
        /// 概括语音消息控件和倍速选择。
        case .voicePlayback: AppText.text("录制、拖动波形、播放和倍速")
        /// 概括进度页面的能力。
        case .progressGauge: AppText.text("进度条、加载指示器和仪表盘")
        /// 概括列表和表单页面的能力。
        case .listForm: AppText.text("列表、表单、分组和只读信息行")
        case .messageList: AppText.text("普通列表与高级消息列表")
        case .contactIndex: AppText.text("按字母快速定位联系人")
        /// 概括选择历史项及媒体预览。
        case .avatarHistory: AppText.text("下拉放大、横滑、静音播放和设置历史头像")
        case .mediaGrid: AppText.text("添加、换位、拖删和全屏阅览")
        case .moments: AppText.text("图文动态与点赞评论")
        case .appDoor: AppText.text("登录、注册和忘记密码")
        case .cellContextMenu: AppText.text("长按列表项显示对应操作")
        /// 概括导航页面的能力。
        case .navigation: AppText.text("导航推出、工具栏按钮和层级页面")
        /// 概括方向 Push 页面及其 UIKit 互操作能力。
        case .directionalPush: AppText.text("从上、下、左、右四个方向按百分比 Push 页面")
        /// 概括系统弹窗页面的能力。
        case .alertDialog: AppText.text("系统弹窗、确认弹窗和破坏性操作")
        /// 概括模态展示页面的能力。
        case .presentation: AppText.text("模态页面、浮层和全屏展示")
        /// 概括布局页面的能力。
        case .layout: AppText.text("滚动容器、自适应网格和新式 Grid")
        /// 概括分页页面的能力。
        case .tabPage: AppText.text("分页 TabView 和索引切换")
        /// 概括折叠树页面的能力。
        case .disclosureOutline: AppText.text("折叠分组和树形结构")
        /// 概括异步与系统服务页面的能力。
        case .asyncLinkShare: AppText.text("远程图片、外链打开和系统分享")
        case .externalURL: AppText.text("通过系统打开官网或自定义网页地址")
        case .flutterBridge: AppText.text("向 Flutter 发送文本并接收回传")
        case .unityBridge: AppText.text("检查运行环境，启动 Unity 并与场景通信")
        case .webBridge: AppText.text("向本地网页发送消息，点网页按钮回传结果")
        /// 使用同一个连接在设备和终端之间收发消息。
        case .webSocket: AppText.text("在同一局域网内与终端互发文本消息")
        case .pdfPreview: AppText.text("加载本地文档并滚动阅读")
        case .traitChange: AppText.text("主题、布局与动态字体实时变化")
        /// 概括动画页面的能力。
        case .animation: AppText.text("状态驱动动画、转场和显隐")
        case .constraintAnimations: AppText.text("位置移动、尺寸变化和对齐切换")
        /// 概括 Combine 计时器页面的能力。
        case .timer: AppText.text("非 UI 控件：Timer 发布器与计时器")
        case .countdownButton: AppText.text("自定义起止秒数、前缀和后缀")
        /// 概括持久化的完整增删改查。
        case .fmdb, .realm, .coreData: AppText.text("新增、查询、修改和删除，重启后保留数据")
        case .jobsMobileDB: JobsMobileDBDemoView.text("send") + " · " + JobsMobileDBDemoView.text("ack")
        case .jobsRemoteKits: "Rust · WebAssembly"
        case .rustOCR: AppText.text("同一 Rust 核心，图片识别完全离线")
        case .appJump: AppText.text("打开同一设备上的其他 Demo 应用")
#if DEBUG
        /// 环境配置、工具导航与真实网络回退示例。
        case .debugPanel: AppText.text("圆形悬浮入口、环境切换、顺序动作与真实 GET /get")
#endif
        }
    }

    var symbol: String {
        switch self {
        /// 文本和图片使用文字格式图标。
        case .textImage: "textformat"
        /// 按钮和菜单使用点按图标。
        case .buttonMenu: "hand.tap"
        /// 输入控件使用键盘图标。
        case .inputFields: "keyboard"
        /// 数值控件使用滑杆图标。
        case .controlValues: "slider.horizontal.3"
        /// 选择控件使用日期时间图标。
        case .pickers: "calendar.badge.clock"
        /// 语音播放使用声波图标。
        case .voicePlayback: "waveform"
        /// 进度页面使用仪表盘图标。
        case .progressGauge: "gauge.with.dots.needle.67percent"
        /// 列表和表单使用列表图标。
        case .listForm: "list.bullet.rectangle"
        case .messageList: "envelope"
        case .contactIndex: "textformat.abc"
        /// 头像轮播使用叠放照片图标。
        case .avatarHistory: "photo.on.rectangle.angled"
        case .mediaGrid: "square.grid.3x3"
        case .moments: "rectangle.stack"
        case .appDoor: "person.crop.circle.badge.checkmark"
        case .cellContextMenu: "hand.point.up.left"
        /// 导航页面使用前进路径图标。
        case .navigation: "point.forward.to.point.capsulepath"
        /// 方向 Push 使用四方向图标。
        case .directionalPush: "arrow.up.and.down.and.arrow.left.and.right"
        /// 弹窗页面使用警告气泡图标。
        case .alertDialog: "exclamationmark.bubble"
        /// 模态页面使用层叠矩形图标。
        case .presentation: "rectangle.on.rectangle"
        /// 布局页面使用网格图标。
        case .layout: "square.grid.3x3"
        /// 分页页面使用分栏图标。
        case .tabPage: "rectangle.split.3x1"
        /// 折叠树页面使用树形列表图标。
        case .disclosureOutline: "list.triangle"
        /// 异步与链接页面使用网络图标。
        case .asyncLinkShare: "network"
        case .externalURL: "safari"
        case .flutterBridge: "arrow.left.arrow.right.square"
        case .unityBridge: "cube"
        case .webBridge: "globe"
        /// 双向箭头表示在同一连接上收发。
        case .webSocket: "arrow.left.arrow.right.circle"
        case .pdfPreview: "doc.richtext"
        case .traitChange: "circle.lefthalf.filled"
        /// 动画页面使用闪光图标。
        case .animation: "sparkles"
        case .constraintAnimations: "rectangle.expand.vertical"
        /// 计时器页面使用计时器图标。
        case .timer: "timer"
        case .countdownButton: "timer"
        case .fmdb: "cylinder"
        case .realm: "square.stack.3d.up"
        /// 数据库使用独立打包的 iconfont 矢量资源。
        case .coreData: ""
        case .jobsMobileDB: "externaldrive.badge.checkmark"
        case .jobsRemoteKits: "rectangle.on.rectangle"
        case .rustOCR: "doc.text.viewfinder"
        case .appJump: "arrow.up.right.square"
#if DEBUG
        /// 此入口实际图标通过 icon 使用已打包圆形背景图。
        case .debugPanel: ""
#endif
        }
    }

    @ViewBuilder
    var icon: some View {
        if self == .coreData {
            Image("JobsCoreDataDatabase")
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
        } else {
#if DEBUG
            if self == .debugPanel {
                JobsSwiftUIDebugPanel.buttonImage
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
            } else {
                Image(systemName: symbol)
            }
#else
            Image(systemName: symbol)
#endif
        }
    }

    /// `@ViewBuilder` 允许不同 case 返回不同的具体 View，而对外仍统一表现为 `some View`。
    @MainActor
    @ViewBuilder
    var destination: some View {
        switch self {
        /// 构建文本与图片 Demo。
        case .textImage: TextImageDemoView()
        /// 构建按钮与菜单 Demo。
        case .buttonMenu: ButtonMenuDemoView()
        /// 构建输入控件 Demo。
        case .inputFields: InputFieldsDemoView()
        /// 构建数值控件 Demo。
        case .controlValues: ControlValuesDemoView()
        /// 构建选择控件 Demo。
        case .pickers: PickersDemoView()
        /// 构建共享 SwiftUI 语音播放面板的本地样例。
        case .voicePlayback: JobsVoicePlaybackDemoView()
        /// 构建进度与仪表盘 Demo。
        case .progressGauge: ProgressGaugeDemoView()
        /// 构建列表与表单 Demo。
        case .listForm: ListFormDemoView()
        case .messageList: JobsMessageListDemoView()
        case .contactIndex:
            JobsContactIndexDemoView()
#if DEBUG
                .jobsSwiftUIDebugReserveTrailingArea(110)
#endif
        /// 构建头像历史 Pod 的实际宿主。
        case .avatarHistory: JobsAvatarHistoryDemoView()
        case .mediaGrid: JobsMediaGridDemoView()
        case .moments: JobsMomentsDemoView()
        case .appDoor: JobsAppDoorDemoView()
        case .cellContextMenu: CellContextMenuDemoView()
        /// 构建导航 Demo。
        case .navigation: NavigationDemoView()
        /// 构建自定义方向 Push Demo。
        case .directionalPush: DirectionalPushDemoView()
        /// 构建系统弹窗 Demo。
        case .alertDialog: AlertDialogDemoView()
        /// 构建模态展示 Demo。
        case .presentation: PresentationDemoView()
        /// 构建布局 Demo。
        case .layout: LayoutDemoView()
        /// 构建分页 Demo。
        case .tabPage: TabPageDemoView()
        /// 构建折叠树 Demo。
        case .disclosureOutline: DisclosureOutlineDemoView()
        /// 构建异步图片、链接与分享 Demo。
        case .asyncLinkShare: AsyncLinkShareDemoView()
        case .externalURL: ExternalURLDemoView()
        case .flutterBridge: JobsFlutterDemoView()
        case .unityBridge: JobsUnityDemoView()
        case .webBridge: WebBridgeDemoView()
        /// 构建局域网 WebSocket 联调入口。
        case .webSocket: WebSocketDemoView()
        case .pdfPreview: PDFPreviewDemoView()
        case .traitChange: TraitChangeDemoView()
        /// 构建动画 Demo。
        case .animation: AnimationDemoView()
        case .constraintAnimations: ConstraintAnimationsDemoView()
        /// 构建计时器 Demo。
        case .timer: TimerDemoView()
        case .countdownButton: CountdownButtonDemoView()
        case .fmdb: LocalDatabaseDemoView(store: FMDBDemoStore(), identifier: rawValue)
        case .realm: LocalDatabaseDemoView(store: RealmDemoStore(), identifier: rawValue)
        /// 构建真实模型与本地存储的演示页。
        case .coreData: CoreDataDemoView()
        case .jobsMobileDB: JobsMobileDBDemoView()
        case .jobsRemoteKits: JobsRemoteDemoView()
        case .rustOCR: RustOCRDemoView()
        case .appJump: AppJumpDemoView()
#if DEBUG
        /// 构建 SwiftUI Pod 配套网络与交互示例。
        case .debugPanel: JobsSwiftUIDebugPanelDemoView()
#endif
        }
    }
}
