//
//  DemoHomeView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年11月24日，星期二.
//

import UIKit
import SwiftUI
import JobsSwiftUISideDrawer  // SwiftUI 侧边抽屉

enum DemoHomeRoute: Hashable {
    case feature(DemoFeature)
    case search
    case database
    case recent
    case settings
    case about
    case worldClock
}

struct DemoHomeView: View {

    private static let installationDateText: String? = {
        // Documents is created with the app's data container and survives ordinary updates.
        guard let date = (try? URL.documentsDirectory.resourceValues(forKeys: [.creationDateKey]))?.creationDate else {
            return nil
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy.MM.dd HH:mm:ss"
        return formatter.string(from: date)
    }()

    private let showsGallery: Bool

    @EnvironmentObject private var preferences: AppPreferences
    @EnvironmentObject private var recentHistory: DemoRecentHistory
    @AppStorage("JobsSwiftUIBaseConfigDemo.sideDrawerContentMode")
    private var drawerMode: JobsSwiftUISideDrawerContentMode = .following

    @State private var path: [DemoHomeRoute]
    @State private var isDrawerOpen = false
    @State private var pendingDrawerRoute: DemoHomeRoute?
    @State private var pendingDemoReturn = false
    @State private var orderedFeatures = DemoFeature.allCases

    init(showsGallery: Bool = false, initialPath: [DemoHomeRoute] = []) {
        self.showsGallery = showsGallery
        _path = State(initialValue: initialPath)
    }

    private var clockVisible: Bool {
        preferences.showFloatingClock && path.isEmpty && !isDrawerOpen
    }

    var body: some View {
        JobsSwiftUISideDrawer(
            isOpen: $isDrawerOpen,
            configuration: JobsSwiftUISideDrawerConfiguration(
                direction: .left,
                contentMode: drawerMode,
                presentedRatio: 0.5,
                allowsInteractiveTransition: path.isEmpty,
                shouldBeginOpeningGesture: { path.isEmpty && pendingDrawerRoute == nil },
                onDidClose: openPendingDrawerRoute
            ),
            drawer: { drawerMenu },
            content: { navigationContent }
        )
        .background {
            DemoNavigationEdgeBack(active: !path.isEmpty) {
                if !path.isEmpty {
                    path.removeLast()
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .onOpenURL { url in
            if url == JobsSwiftUIWidgetConfiguration.appLaunchURL {
                pendingDrawerRoute = nil
                isDrawerOpen = false
                path.removeAll()
            }
        }
        .onChange(of: isDrawerOpen) { _, open in
            if open {
                pendingDrawerRoute = nil
            }
        }
    }

    private var navigationContent: some View {
        NavigationStack(path: $path) {
            DemoListView(
                orderedFeatures: $orderedFeatures,
                pendingDemoReturn: $pendingDemoReturn,
                showsGallery: showsGallery,
                openMenu: { isDrawerOpen = true },
                openHomeRoute: { path.append($0) },
                openDatabase: { path.append(.database) },
                openFeature: { path.append(.feature($0)) }
            )
            .navigationDestination(for: DemoHomeRoute.self, destination: destination)
        }
        .overlay {
            HomeFloatingClock(active: clockVisible) {
                path.append(.worldClock)
            }
            .opacity(clockVisible ? 1 : 0)
            .allowsHitTesting(clockVisible)
            .accessibilityHidden(!clockVisible)
        }
    }

    private var drawerMenu: some View {
        ScrollView {
            VStack(spacing: 0) {
                drawerHeader
                drawerRow(.recent, title: AppText.text("最近使用"), icon: "clock.arrow.circlepath",
                          identifier: "jobs.demo.recent.open")
                drawerRow(.settings, title: AppText.text("设置"), icon: "gearshape",
                          identifier: "jobs.demo.settings.open")
                drawerRow(.about, title: AppText.text("关于"), icon: "info.circle",
                          identifier: "jobs.demo.about.open")
            }
        }
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
    }

    private var drawerHeader: some View {
        VStack(spacing: 8) {
            Image("AppHeaderIcon")
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityHidden(true)
            if let date = Self.installationDateText {
                Text(date)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(AppPalette.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .accessibilityIdentifier("jobs.drawer.installationDate")
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 16)
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .top)
    }

    private func drawerRow(_ route: DemoHomeRoute, title: String, icon: String, identifier: String) -> some View {
        Button {
            pendingDrawerRoute = route
            isDrawerOpen = false
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundStyle(Color(uiColor: .systemBlue))
                    .frame(minWidth: 20)
                    .accessibilityHidden(true)
                Text(title)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.primary.opacity(0.72))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    private func openPendingDrawerRoute() {
        guard let route = pendingDrawerRoute else {
            return
        }
        pendingDrawerRoute = nil
        path.append(route)
    }

    @ViewBuilder
    private func destination(_ route: DemoHomeRoute) -> some View {
        switch route {
        case .feature(let feature):
            demoFeatureDestination(feature)
                .onAppear {
                    recentHistory.record(feature.rawValue)
                    pendingDemoReturn = true
                }
        case .database:
            List {
                ForEach(DemoFeature.databaseFeatures) { feature in
                    NavigationLink(value: DemoHomeRoute.feature(feature)) {
                        DemoFeatureRow(feature: feature)
                    }
                    .accessibilityIdentifier("jobs.database.\(feature.rawValue)")
                }
            }
            .navigationTitle(AppText.text("数据库"))
            .navigationBarTitleDisplayMode(.inline)
            .demoNavigation()
        case .search:
            DemoSearchView(features: orderedFeatures) { feature in
                path.append(.feature(feature))
            }
            .demoNavigation()
        case .recent:
            DemoRecentListView(history: recentHistory)
        case .settings:
            AppSettingsView()
                .background(DemoBackTitle(title: AppText.text("返回")))
        case .about:
            AppAboutView()
                .demoNavigation()
        case .worldClock:
            WorldClockView()
                .demoNavigation()
        }
    }
}

@MainActor
@ViewBuilder
func demoFeatureDestination(_ feature: DemoFeature) -> some View {
    if feature == .navigation {
        feature.destination
            .navigationTitle(feature.title)
            .navigationBarTitleDisplayMode(.inline)
    } else {
        feature.destination
            .navigationTitle(feature.title)
            .navigationBarTitleDisplayMode(.inline)
            .demoNavigation()
    }
}

extension View {

    func demoNavigation() -> some View {
        demoNavigation { EmptyView() }
    }

    func demoNavigation<Actions: View>(@ViewBuilder actions: () -> Actions) -> some View {
        modifier(DemoNavigationControls(actions: actions()))
    }
}

private struct DemoNavigationControls<Actions: View>: ViewModifier {

    @EnvironmentObject private var preferences: AppPreferences

    let actions: Actions

    private let themes = [(value: "light", title: "白天", image: "sun.max"),
                          (value: "dark", title: "黑夜", image: "moon"),
                          (value: "system", title: "跟随系统", image: "circle.lefthalf.filled")]

    func body(content: Content) -> some View {
        content
            .background(DemoBackTitle(title: AppText.text("返回")))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(themes, id: \.value) { theme in
                            Button {
                                preferences.appearance = theme.value
                            } label: {
                                Label(AppText.text(theme.title),
                                      systemImage: preferences.appearance == theme.value ? "checkmark" : theme.image)
                            }
                            .accessibilityAddTraits(preferences.appearance == theme.value ? .isSelected : [])
                        }
                        actions
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundStyle(.primary)
                    }
                    .accessibilityLabel(AppText.text("主题"))
                    .accessibilityIdentifier("jobs.demo.theme.menu")
                }
            }
    }
}

/// 给原生返回项提供应用语言，保留系统手势以及长按返回历史。
private struct DemoBackTitle: UIViewControllerRepresentable {

    let title: String

    func makeUIViewController(context: Context) -> BackTitleController {
        BackTitleController()
    }

    func updateUIViewController(_ controller: BackTitleController, context: Context) {
        controller.backTitle = title
        controller.updateBackTitle()
    }

    final class BackTitleController: UIViewController {

        var backTitle = ""

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            updateBackTitle()
        }

        func updateBackTitle() {
            guard let navigationController,
                  let previousItem = navigationController.viewControllers.dropLast().last?.navigationItem else {
                return
            }
            previousItem.backButtonTitle = backTitle
        }
    }
}

private struct DemoNavigationEdgeBack: UIViewRepresentable {

    let active: Bool
    let onBack: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> Surface {
        let surface = Surface()
        let coordinator = context.coordinator
        coordinator.surface = surface
        surface.windowChanged = { [weak coordinator] window in
            coordinator?.attach(to: window)
        }
        return surface
    }

    func updateUIView(_ uiView: Surface, context: Context) {
        context.coordinator.update(active: active, onBack: onBack)
    }

    static func dismantleUIView(_ uiView: Surface, coordinator: Coordinator) {
        uiView.windowChanged = nil
        coordinator.attach(to: nil)
    }

    final class Surface: UIView {

        var windowChanged: ((UIWindow?) -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            windowChanged?(window)
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {

        weak var surface: Surface?
        private weak var window: UIWindow?
        private var onBack: (() -> Void)?
        private lazy var pan: UIPanGestureRecognizer = {
            let gesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
            gesture.delegate = self
            gesture.maximumNumberOfTouches = 1
            gesture.isEnabled = false
            return gesture
        }()

        func attach(to window: UIWindow?) {
            guard self.window !== window else {
                return
            }
            self.window?.removeGestureRecognizer(pan)
            self.window = window
            window?.addGestureRecognizer(pan)
        }

        func update(active: Bool, onBack: @escaping () -> Void) {
            self.onBack = onBack
            pan.isEnabled = active
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldReceive touch: UITouch) -> Bool {
            guard let surface, let window,
                  window.rootViewController?.presentedViewController == nil else {
                return false
            }
            let location = touch.location(in: surface)
            return surface.bounds.contains(location) && location.x - surface.bounds.minX <= 22
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            let velocity = pan.velocity(in: window)
            return velocity.x > abs(velocity.y)
        }

        @objc private func handlePan() {
            guard pan.state == .ended else {
                return
            }
            let distance = pan.translation(in: window).x
            let velocity = pan.velocity(in: window).x
            if distance >= 72 || (distance >= 24 && velocity >= 360) {
                onBack?()
            }
        }
    }
}
