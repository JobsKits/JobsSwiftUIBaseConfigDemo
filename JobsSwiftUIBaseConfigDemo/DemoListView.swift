//
//  DemoListView.swift
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年6月30日，星期二.
//

import UIKit
import SwiftUI
import UniformTypeIdentifiers

struct DemoListView: View {

    private enum HomeSection: String, CaseIterable {
        case database
        case demos
        case gallery
    }

    @EnvironmentObject private var preferences: AppPreferences
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.displayScale) private var displayScale
    @ScaledMetric(relativeTo: .headline) private var homeIconSize: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var functionMenuFontSize: CGFloat = 16
    @AppStorage("JobsSwiftUIBaseConfigDemo.demoFeatureOrder") private var storedFeatureOrder = ""
    @AppStorage("JobsSwiftUIBaseConfigDemo.homeSectionOrder") private var storedSectionOrder = ""
    @Binding var orderedFeatures: [DemoFeature]
    @Binding var pendingDemoReturn: Bool

    @State private var showsFunctionMenu = false
    @State private var functionMenuButtonFrame: CGRect = .zero
    @State private var groupExpanded = true
    @State private var galleryExpanded: Bool
    @State private var draggingFeature: DemoFeature?
    @State private var sectionFrames: [HomeSection: CGRect] = [:]
    @GestureState private var sectionDropTarget: HomeSection?

    private let showsGallery: Bool
    let openMenu: () -> Void
    let openHomeRoute: (DemoHomeRoute) -> Void
    let openDatabase: () -> Void
    let openFeature: (DemoFeature) -> Void

    #if DEBUG
    @State private var coverageDragEvent = "idle"

    private static let coverageStorageKey: String = {
        let key = "JobsSwiftUIBaseConfigDemo.coverage.demoFeatureOrder"
        UserDefaults.standard.removeObject(forKey: key)
        return key
    }()

    private static let coverageSectionStorageKey: String = {
        let key = "JobsSwiftUIBaseConfigDemo.coverage.homeSectionOrder"
        UserDefaults.standard.removeObject(forKey: key)
        return key
    }()
    #endif

    init(orderedFeatures: Binding<[DemoFeature]>, pendingDemoReturn: Binding<Bool>,
         showsGallery: Bool = false,
         openMenu: @escaping () -> Void,
         openHomeRoute: @escaping (DemoHomeRoute) -> Void,
         openDatabase: @escaping () -> Void,
         openFeature: @escaping (DemoFeature) -> Void) {
        _orderedFeatures = orderedFeatures
        _pendingDemoReturn = pendingDemoReturn
        _galleryExpanded = State(initialValue: showsGallery)
        self.showsGallery = showsGallery
        self.openMenu = openMenu
        self.openHomeRoute = openHomeRoute
        self.openDatabase = openDatabase
        self.openFeature = openFeature
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--jobs-coverage-route") {
            _storedFeatureOrder = AppStorage(wrappedValue: "", Self.coverageStorageKey)
            _storedSectionOrder = AppStorage(wrappedValue: "", Self.coverageSectionStorageKey)
        }
        #endif
    }

    private var cardColor: Color {
        return AppPalette.foldCard
    }

    /// iPad 的系统导航栏会为窗口控件留出位置，避免缩窄时遮住菜单按钮。
    private var usesWindowToolbar: Bool {
        if #available(iOS 26.0, *) {
            return UIDevice.current.userInterfaceIdiom == .pad
        }
        return false
    }

    var body: some View {
        ScrollViewReader { proxy in
            demoList
                .task {
                    if showsGallery && galleryExpanded {
                        proxy.scrollTo("demo.gallery", anchor: .top)
                    }
                }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if !usesWindowToolbar {
                homeHeader
            }
        }
        .overlay {
            if showsFunctionMenu, !functionMenuButtonFrame.isEmpty {
                GeometryReader { proxy in
                    let surface = proxy.frame(in: .global)
                    let button = functionMenuButtonFrame.offsetBy(dx: -surface.minX, dy: -surface.minY)
                    functionMenuOverlay(button: button, availableSize: proxy.size)
                }
            }
        }
        .navigationTitle(AppText.text("功能实验室"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(usesWindowToolbar ? .visible : .hidden,
                 for: .navigationBar)
        .toolbar {
            if usesWindowToolbar {
                ToolbarItem(placement: .topBarLeading) {
                    drawerButton
                }
                ToolbarItem(placement: .principal) {
                    homeTitle
                }
                ToolbarItem(placement: .topBarTrailing) {
                    functionButton
                }
            }
        }
        .onDisappear {
            showsFunctionMenu = false
        }
        .onAppear {
            loadFeatureOrder()
            if pendingDemoReturn && preferences.collapseOnDemoReturn {
                groupExpanded = false
                galleryExpanded = false
            }
            pendingDemoReturn = false
        }
        #if DEBUG
        .overlay(alignment: .topLeading) {
            if ProcessInfo.processInfo.arguments.contains("--jobs-coverage-route") {
                Text(orderedFeatures.map(\.rawValue).joined(separator: ","))
                    .foregroundStyle(.clear)
                    .frame(width: 1, height: 1)
                    .accessibilityIdentifier("jobs.demo.order")
                    .allowsHitTesting(false)
                Text(coverageDragEvent)
                    .foregroundStyle(.clear)
                    .frame(width: 1, height: 1)
                    .accessibilityIdentifier("jobs.demo.dragEvent")
                    .allowsHitTesting(false)
            }
        }
        #endif
    }

    private var demoList: some View {
        List {
            ForEach(Array(homeSectionOrder.enumerated()), id: \.element) { index, section in
                homeSection(section, number: index + 1)
            }
        }
        .listStyle(.plain)
        .navigationLinkIndicatorVisibility(.hidden)
        .accessibilityIdentifier("jobs.demo.list")
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: .systemBackground))
    }

    @ViewBuilder
    private func homeSection(_ section: HomeSection, number: Int) -> some View {
        switch section {
        /// 独立数据库入口。
        case .database:
            Section {
                let header = Button(action: openDatabase) {
                    HStack(spacing: 10) {
                        Label("\(number). \(AppText.text("数据库"))", systemImage: "cylinder.split.1x2")
                            .font(.headline)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                    .padding(14)
                    .padding(.leading, 44)
                    .frame(minHeight: 52)
                    .background(cardColor, in: RoundedRectangle(cornerRadius: 14))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("jobs.demo.database.open")
                reorderableSectionHeader(header, section: section)
                    .demoCardRow()
            }
        /// 可拖动 Demo 行的主分组。
        case .demos:
            let visibleFeatures = orderedFeatures.filter { !DemoFeature.databaseFeatures.contains($0) }
            Section {
                let header = groupHeader("实用UI@Sys", number: number, count: visibleFeatures.count, expanded: $groupExpanded, identifier: "jobs.demo.group.toggle")
                    .onDrop(of: [UTType.text], delegate: dropDelegate(insertionIndex: 0))
                reorderableSectionHeader(header, section: section)
                    .demoCardRow()
                if groupExpanded {
                    ForEach(visibleFeatures) { feature in
                        featureRow(feature)
                    }
                }
            }
        /// 组件速览。
        case .gallery:
            Section {
                let header = groupHeader("组件速览", number: number, count: DemoFeature.allCases.count, expanded: $galleryExpanded, identifier: "jobs.demo.gallery.toggle")
                reorderableSectionHeader(header, section: section)
                    .demoCardRow()
                    .id("demo.gallery")
                if galleryExpanded {
                    DemoGalleryGrid(features: DemoFeature.allCases, openFeature: openFeature)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(cardColor, in: UnevenRoundedRectangle(bottomLeadingRadius: 14, bottomTrailingRadius: 14))
                        .demoCardRow()
                }
            }
        }
    }

    private var homeSectionOrder: [HomeSection] {
        let savedSections = storedSectionOrder
            .split(separator: ",")
            .compactMap { HomeSection(rawValue: String($0)) }
        var seen = Set<HomeSection>()
        return (savedSections + HomeSection.allCases).filter { seen.insert($0).inserted }
    }

    private func reorderableSectionHeader<Header: View>(_ header: Header, section: HomeSection) -> some View {
        header
            .overlay(alignment: .leading) {
                Image(systemName: "line.3.horizontal")
                    .foregroundStyle(.secondary)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                    .accessibilityLabel(AppText.text("拖动排序"))
                    .accessibilityIdentifier("jobs.demo.section.handle.\(section.rawValue)")
                    .accessibilityAction(named: Text(AppText.text("上移"))) {
                        moveSection(section, step: -1)
                    }
                    .accessibilityAction(named: Text(AppText.text("下移"))) {
                        moveSection(section, step: 1)
                    }
                    .highPriorityGesture(sectionDragGesture(section))
            }
            .overlay {
                if sectionDropTarget == section {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.accentColor, lineWidth: 2)
                        .allowsHitTesting(false)
                }
            }
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { frame in
                sectionFrames[section] = frame
            }
            .onDisappear {
                sectionFrames.removeValue(forKey: section)
            }
    }

    private func sectionDragGesture(_ source: HomeSection) -> some Gesture {
        DragGesture(minimumDistance: 8, coordinateSpace: .global)
            .updating($sectionDropTarget) { value, target, _ in
                target = sectionAtDropPoint(value.location, excluding: source)
            }
            .onEnded { value in
                if let destination = sectionAtDropPoint(value.location, excluding: source) {
                    moveSection(source, to: destination)
                }
            }
    }

    private func sectionAtDropPoint(_ point: CGPoint, excluding source: HomeSection) -> HomeSection? {
        homeSectionOrder.first { candidate in
            candidate != source && sectionFrames[candidate]?.contains(point) == true
        }
    }

    private func moveSection(_ source: HomeSection, step: Int) {
        let order = homeSectionOrder
        guard let index = order.firstIndex(of: source), order.indices.contains(index + step) else { return }
        moveSection(source, to: order[index + step])
    }

    private func moveSection(_ source: HomeSection, to destination: HomeSection) {
        var order = homeSectionOrder
        guard source != destination,
              let from = order.firstIndex(of: source),
              let target = order.firstIndex(of: destination) else { return }

        let insertion = from < target ? target + 1 : target
        order.move(fromOffsets: IndexSet(integer: from), toOffset: insertion)
        withAnimation(.snappy) {
            storedSectionOrder = order.map(\.rawValue).joined(separator: ",")
        }
    }

    private var homeTitle: some View {
        VStack(spacing: 3) {
            HStack(spacing: 6) {
                Image("AppHeaderIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: homeIconSize, height: homeIconSize)
                    .clipShape(RoundedRectangle(cornerRadius: homeIconSize * 0.23))
                    .accessibilityHidden(true)
                Text(AppText.text("功能实验室"))
                    .font(.headline)
            }
            Text("JobsSwiftUIBaseConfigDemo")
                .font(.caption2)
                .foregroundStyle(Color.primary.opacity(0.72))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .multilineTextAlignment(.center)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var drawerButton: some View {
        Button(action: openMenu) {
            homeActionLabel(title: AppText.text("侧滑菜单"), icon: "list.bullet")
        }
        .accessibilityIdentifier("jobs.demo.drawer.open")
    }

    private var functionButton: some View {
        Button {
            showsFunctionMenu.toggle()
        } label: {
            homeActionLabel(title: AppText.text("功能菜单"), icon: "ellipsis.circle")
        }
        .accessibilityIdentifier("jobs.demo.function.open")
        .accessibilityAddTraits(showsFunctionMenu ? .isSelected : [])
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .global)
        } action: { frame in
            functionMenuButtonFrame = frame
        }
    }

    private var homeHeader: some View {
        ZStack(alignment: .top) {
            homeTitle.padding(.horizontal, 52)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
            HStack {
                drawerButton
                Spacer(minLength: 0)
                functionButton
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .background(Color(uiColor: .systemBackground))
    }

    private var functionMenuFoldTitle: String {
        return AppText.text(groupExpanded || galleryExpanded ? "全部收缩" : "全部展开")
    }

    private var functionMenuRowHeight: CGFloat {
        let font = UIFont.systemFont(ofSize: functionMenuFontSize)
        return max(48, ceil(font.lineHeight) + 16)
    }

    private func functionMenuOverlay(button: CGRect, availableSize: CGSize) -> some View {
        let font = UIFont.systemFont(ofSize: functionMenuFontSize)
        let titles = [AppText.text("搜索 Demo"),
                      functionMenuFoldTitle,
                      AppText.text("设置")]
        let titleWidth = titles.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        let width = min(max(112, ceil(titleWidth) + 76), max(0, availableSize.width - 16))
        let x = min(max(8, button.maxX - width), max(8, availableSize.width - width - 8))
        let y = button.maxY + 4
        let rowsHeight = functionMenuRowHeight * CGFloat(titles.count)
        let height = min(rowsHeight, max(0, availableSize.height - y - 8))
        let outline = RoundedRectangle(cornerRadius: 8)

        return ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    showsFunctionMenu = false
                }
                .accessibilityHidden(true)
            if height > 0, width > 0 {
                Group {
                    if height < rowsHeight {
                        ScrollView {
                            functionMenuRows
                        }
                    } else {
                        functionMenuRows
                    }
                }
                .frame(width: width, height: height)
                .background(AppPalette.menuSurface)
                .clipShape(outline)
                .overlay {
                    outline.strokeBorder(Color.primary.opacity(0.2), lineWidth: 1 / displayScale)
                        .allowsHitTesting(false)
                }
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.42 : 0.18), radius: 8, y: 4)
                .accessibilityElement(children: .contain)
                .accessibilityAction(.escape) {
                    showsFunctionMenu = false
                }
                .offset(x: x, y: y)
            }
        }
    }

    private var functionMenuRows: some View {
        VStack(spacing: 0) {
            functionMenuRow(AppText.text("搜索 Demo"), icon: "magnifyingglass", identifier: "jobs.demo.search.open") {
                openHomeRoute(.search)
            }
            functionMenuRow(functionMenuFoldTitle,
                            icon: groupExpanded || galleryExpanded ? "rectangle.compress.vertical" : "rectangle.expand.vertical",
                            identifier: "jobs.demo.function.fold") {
                let expand = !(groupExpanded || galleryExpanded)
                withAnimation(.snappy) {
                    groupExpanded = expand
                    galleryExpanded = expand
                }
            }
            functionMenuRow(AppText.text("设置"), icon: "gearshape", identifier: "jobs.demo.function.settings") {
                openHomeRoute(.settings)
            }
        }
    }

    private func functionMenuRow(_ title: String,
                                 icon: String,
                                 identifier: String,
                                 action: @escaping () -> Void) -> some View {
        return Button {
            showsFunctionMenu = false
            action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 17))
                    .frame(width: 22)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.system(size: functionMenuFontSize))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: functionMenuRowHeight, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(FunctionMenuRowStyle(pressedColor: Color.primary.opacity(colorScheme == .dark ? 0.14 : 0.10)))
        .accessibilityIdentifier(identifier)
    }

    private struct FunctionMenuRowStyle: ButtonStyle {

        let pressedColor: Color

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .foregroundStyle(.primary)
                .background(configuration.isPressed ? pressedColor : .clear)
        }
    }

    private func homeActionLabel(title: String, icon: String) -> some View {
        Image(systemName: icon)
            .font(.body.weight(.semibold))
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
            .accessibilityLabel(title)
    }

    private func groupHeader(_ title: String, number: Int, count: Int, expanded: Binding<Bool>, identifier: String) -> some View {
        let state = AppText.text(expanded.wrappedValue ? "%d Demo · 已展开" : "%d Demo · 点击展开", count: count)
        let localizedTitle = AppText.text(title)
        return Button {
            withAnimation(.snappy) {
                expanded.wrappedValue.toggle()
            }
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(number). \(localizedTitle)")
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("(\(count))")
                            .fixedSize(horizontal: true, vertical: false)
                            .layoutPriority(1)
                    }
                    .font(.body.weight(.medium))
                    Text(state)
                        .font(.footnote)
                        .foregroundStyle(Color.primary.opacity(0.72))
                }
                .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.primary.opacity(0.72))
                    .frame(width: 16)
                    .rotationEffect(.degrees(expanded.wrappedValue ? 90 : 0))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.leading, 44)
            .padding(.top, 11)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(cardColor, in: UnevenRoundedRectangle(
                topLeadingRadius: 14,
                bottomLeadingRadius: expanded.wrappedValue ? 0 : 14,
                bottomTrailingRadius: expanded.wrappedValue ? 0 : 14,
                topTrailingRadius: 14
            ))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
        .accessibilityLabel("\(number). \(localizedTitle) (\(count))")
        .accessibilityValue(state)
        .padding(.top, 8)
    }

    private func featureRow(_ feature: DemoFeature) -> some View {
        let isLast = feature == orderedFeatures.last
        return NavigationLink(value: DemoHomeRoute.feature(feature)) {
            HStack(spacing: 8) {
                DemoFeatureRow(feature: feature)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.primary.opacity(0.72))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .background(cardColor, in: UnevenRoundedRectangle(
                bottomLeadingRadius: isLast ? 14 : 0,
                bottomTrailingRadius: isLast ? 14 : 0
            ))
            .overlay(alignment: .bottom) {
                if !isLast {
                    Divider().padding(.leading, 62).padding(.trailing, 16)
                }
            }
            .contentShape(Rectangle())
            .onDrop(of: [UTType.text], delegate: dropDelegate(feature: feature))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("jobs.demo.\(feature.id)")
        .demoCardRow()
        .opacity(draggingFeature == feature ? 0.72 : 1)
        .onDrag {
            draggingFeature = feature
            observeDragEvent("drag:\(feature.rawValue)")
            return NSItemProvider(object: feature.rawValue as NSString)
        }
    }

    private func dropDelegate(feature: DemoFeature? = nil, insertionIndex: Int? = nil) -> DemoFeatureDropDelegate {
        DemoFeatureDropDelegate(
            feature: feature,
            insertionIndex: insertionIndex,
            features: $orderedFeatures,
            draggingFeature: $draggingFeature,
            persist: persistFeatureOrder,
            observe: observeDragEvent
        )
    }

    private func loadFeatureOrder() {
        let savedFeatures = storedFeatureOrder
            .split(separator: ",")
            .compactMap { DemoFeature(rawValue: String($0)) }
        var seen = Set<DemoFeature>()
        let features = (savedFeatures + DemoFeature.allCases).filter { seen.insert($0).inserted }
        orderedFeatures = features
        persistFeatureOrder(features)
    }

    private func persistFeatureOrder(_ features: [DemoFeature]) {
        storedFeatureOrder = features.map(\.rawValue).joined(separator: ",")
    }

    private func observeDragEvent(_ event: String) {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--jobs-coverage-route") {
            coverageDragEvent = event
        }
        #endif
    }
}

private extension View {
    func demoCardRow() -> some View {
        listRowInsets(EdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

/// DropDelegate 把拖拽生命周期从 View 声明中拆出，专门负责排序规则。
private struct DemoFeatureDropDelegate: DropDelegate {

    /// 普通常量由创建方传值；Binding 则共享创建方拥有的可变状态。
    let feature: DemoFeature?
    let insertionIndex: Int?
    @Binding var features: [DemoFeature]
    @Binding var draggingFeature: DemoFeature?
    let persist: ([DemoFeature]) -> Void
    let observe: (String) -> Void
    
    func validateDrop(info: DropInfo) -> Bool {
        draggingFeature != nil
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: draggingFeature == nil ? .forbidden : .move)
    }
    
    func dropEntered(info: DropInfo) {
        #if DEBUG
        observe("entered:\(feature?.rawValue ?? "header")")
        #endif
        /// guard 把不可排序的条件提前退出，使后面的核心移动逻辑保持直线结构。
        guard let draggingFeature,
              let fromIndex = features.firstIndex(of: draggingFeature),
              let toOffset = toOffset(fromIndex: fromIndex) else {
            return
        }
        
        if let feature,
           draggingFeature == feature {
            return
        }
        
        guard fromIndex != toOffset,
              fromIndex + 1 != toOffset else {
            return
        }
        
        withAnimation(.snappy) {
            /// move 的目标是“插入偏移量”，从前往后移动时与目标元素索引存在一位差异。
            features.move(
                fromOffsets: IndexSet(integer: fromIndex),
                toOffset: min(max(toOffset, 0), features.count)
            )
        }
    }
    
    func performDrop(info: DropInfo) -> Bool {
        /// 放手时清理临时拖拽状态，并在排序成功后一次性持久化。
        guard draggingFeature != nil else {
            return false
        }
        draggingFeature = nil

        persist(features)
        #if DEBUG
        observe("dropped")
        #endif
        return true
    }
    
    private func toOffset(fromIndex: Int) -> Int? {
        /// Header 明确传入 0，表示拖到列表最前面。
        if let insertionIndex {
            return insertionIndex
        }
        
        /// 目标行的位置从当前数组反查；向后移动时，move 的插入偏移量要比目标索引多 1。
        guard let feature,
              let toIndex = features.firstIndex(of: feature) else {
            return nil
        }
        return toIndex > fromIndex ? toIndex + 1 : toIndex
    }
}
