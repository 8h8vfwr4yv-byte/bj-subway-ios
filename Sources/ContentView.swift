import SwiftUI

struct GuideView: View {
    var onReplay: (() -> Void)? = nil

    @State private var filter: Tier? = nil
    @State private var searchText = ""

    private var isSearching: Bool {
        !searchText.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var searchResults: [Station] {
        let key = searchText.trimmingCharacters(in: .whitespaces)
        if key.isEmpty { return [] }
        return GuideData.stations.filter { station in
            if station.name.contains(key) { return true }
            if station.tag.contains(key) { return true }
            let allLines = station.fromLines + station.toLines
            return allLines.contains { $0.contains(key) }
        }
    }

    private func stations(for tier: Tier) -> [Station] {
        GuideData.stations.filter { $0.tier == tier }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                background
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        hero
                        filterChips
                        if isSearching {
                            searchSection
                        } else {
                            tierSections
                            otherNote
                            speedSection
                            tipsSection
                            footer
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("北京地铁快速换乘")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "搜车站或线路，如 9号线")
            .toolbar {
                if let onReplay {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            onReplay()
                        } label: {
                            Image(systemName: "lock.open.fill")
                        }
                        .accessibilityLabel("重新越狱")
                    }
                }
            }
        }
    }

    private var background: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
            LinearGradient(
                colors: [Color(red: 0.00, green: 0.44, blue: 0.89).opacity(0.14),
                         Color(red: 0.00, green: 0.61, blue: 0.55).opacity(0.08),
                         Color.clear],
                startPoint: .top,
                endPoint: .center
            )
        }
        .ignoresSafeArea()
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("换乘快不快，\n看你在哪一站下车。")
                .font(.largeTitle.bold())
            Text(GuideData.heroIntro)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                statChip(count: "6 座", label: "同台 / 同层", time: "约 1–2 分钟", tier: .samePlatform)
                statChip(count: "4 座", label: "短通道", time: "约 2–3 分钟", tier: .shortPassage)
                statChip(count: "3 座", label: "最费腿", time: "6–10 分钟", tier: .avoid)
            }
        }
        .padding(18)
        .glassEffect(in: .rect(cornerRadius: 24))
    }

    private func statChip(count: String, label: String, time: String, tier: Tier) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(count)
                .font(.title3.bold())
                .foregroundStyle(tier.accent)
            Text(label)
                .font(.caption.weight(.semibold))
            Text(time)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(tier.accent.opacity(0.10), in: .rect(cornerRadius: 14))
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                chip(title: "全部", selected: filter == nil) { filter = nil }
                ForEach(Tier.allCases, id: \.self) { tier in
                    chip(title: tier.rawValue, selected: filter == tier) { filter = tier }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func chip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
        }
        .buttonStyle(.glass)
        .tint(selected ? Color.accentColor : Color.secondary)
        .opacity(selected ? 1.0 : 0.75)
    }

    @ViewBuilder
    private var tierSections: some View {
        ForEach(Tier.allCases, id: \.self) { tier in
            if filter == nil || filter == tier {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(tier.header)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(tier.accent)
                        Text(tier.title)
                            .font(.title2.bold())
                        Text(tier.intro)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    LazyVGrid(columns: cardColumns, alignment: .leading, spacing: 12) {
                        ForEach(stations(for: tier)) { station in
                            StationCard(station: station)
                        }
                    }
                }
            }
        }
    }

    // Adaptive columns: 1 column on iPhone / folded, 2+ on iPad / unfolded.
    private var cardColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 340), spacing: 12, alignment: .top)]
    }

    @ViewBuilder
    private var searchSection: some View {
        if searchResults.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                Text("没找到匹配的车站，换个关键词试试，比如「9号线」或「西站」。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .glassEffect(in: .rect(cornerRadius: 20))
        } else {
            LazyVGrid(columns: cardColumns, alignment: .leading, spacing: 12) {
                ForEach(searchResults) { station in
                    StationCard(station: station)
                }
            }
        }
    }

    private var otherNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(.secondary)
            Text(GuideData.otherStationsNote)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .glassEffect(in: .rect(cornerRadius: 20))
    }

    private var speedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("换乘速度是怎么排的")
                .font(.title2.bold())
            Text("从快到慢，其实就四档。记住这个顺序，任何一座没去过的站也能估个八九不离十。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            VStack(spacing: 0) {
                ForEach(Array(GuideData.speedTiers.enumerated()), id: \.element.id) { index, item in
                    HStack(spacing: 12) {
                        Text(item.rank)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(speedColor(index), in: .capsule)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name)
                                .font(.headline)
                            Text(item.detail)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(item.time)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(speedColor(index))
                    }
                    .padding(.vertical, 10)
                    if index < GuideData.speedTiers.count - 1 {
                        Divider()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .glassEffect(in: .rect(cornerRadius: 20))
        }
    }

    private func speedColor(_ index: Int) -> Color {
        switch index {
        case 0: return Color(red: 0.04, green: 0.54, blue: 0.42)
        case 1: return Color(red: 0.00, green: 0.44, blue: 0.89)
        case 2: return Color(red: 0.85, green: 0.55, blue: 0.10)
        default: return Color(red: 0.79, green: 0.20, blue: 0.17)
        }
    }

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("省时技巧")
                .font(.title2.bold())
            LazyVGrid(columns: cardColumns, alignment: .leading, spacing: 12) {
                ForEach(GuideData.tips) { tip in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundStyle(Color(red: 0.95, green: 0.65, blue: 0.10))
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(tip.title)
                                .font(.headline)
                            Text(tip.body)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassEffect(in: .rect(cornerRadius: 20))
                }
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("关于时间：\(GuideData.timeNote)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("北京地铁快速换乘指南 · 同台最快，短通道次之，长通道能绕就绕")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.top, 4)
    }
}

struct StationCard: View {
    let station: Station

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(station.name)
                    .font(.title3.bold())
                Spacer()
                Text(station.time)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(station.tier.accent)
            }

            HStack(spacing: 6) {
                ForEach(station.fromLines, id: \.self) { line in
                    LineBadge(line: line)
                }
                Image(systemName: "arrow.left.arrow.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                ForEach(station.toLines, id: \.self) { line in
                    LineBadge(line: line)
                }
            }

            Text(station.desc)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(station.tag)
                .font(.caption.weight(.semibold))
                .foregroundStyle(station.tier.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(station.tier.accent.opacity(0.12), in: .capsule)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(in: .rect(cornerRadius: 20))
    }
}

struct LineBadge: View {
    let line: String

    var body: some View {
        Text(line)
            .font(.caption2.weight(.bold))
            .foregroundStyle(LineColors.textColor(for: line))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(LineColors.color(for: line), in: .capsule)
    }
}
