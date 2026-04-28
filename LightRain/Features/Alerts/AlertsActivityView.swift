import SwiftUI

struct AlertsActivityView: View {
    @State private var model: AlertsViewModel
    @EnvironmentObject private var push: PushNotificationRegistrar
    @State private var showSettings = false

    init(api: ReadAPIService) {
        _model = State(wrappedValue: AlertsViewModel(api: api))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    pushSection
                    filters
                    LRTableSectionHeader(title: "Live alerts")
                    alertsList
                    LRTableSectionHeader(title: "Watchlist")
                    watchlistSection
                    LRTableSectionHeader(title: "Audit log")
                    auditSection
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .navigationTitle("Alerts & activity")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .refreshable { await model.load() }
            .task { await model.load() }
        }
        .lrScreenChrome()
    }

    private var pushSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            LRTableSectionHeader(title: "Push notifications")
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(statusLine)
                        .font(LightRainTheme.FontStyle.body())
                    Text("APNs tokens are read-side subscriptions only. No execution hooks.")
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                }
                Spacer()
                Button("Request") {
                    Task {
                        _ = try? await push.requestAuthorization()
                    }
                }
                .buttonStyle(.bordered)
                .tint(Color.lrInk)
            }
            .padding(14)
            .background(Color.lrElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
            )
        }
    }

    private var statusLine: String {
        switch push.authorizationStatus {
        case .authorized, .provisional, .ephemeral: return "Authorized"
        case .denied: return "Denied in Settings"
        case .notDetermined: return "Not determined"
        @unknown default: return "Unknown"
        }
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 10) {
            LRTableSectionHeader(title: "Severity filter")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip("All", selection: nil)
                    filterChip("Critical", selection: .critical)
                    filterChip("Warning", selection: .warning)
                    filterChip("Info", selection: .info)
                }
            }
        }
    }

    private func filterChip(_ title: String, selection: AlertSeverity?) -> some View {
        let selected = model.severityFilter == selection
        return Button {
            model.severityFilter = selection
        } label: {
            Text(title.uppercased())
                .font(LightRainTheme.FontStyle.caption())
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(selected ? Color.lrInk : Color.lrElevated)
                .foregroundStyle(selected ? Color.lrBackground : Color.lrInk)
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
                )
        }
        .buttonStyle(.plain)
    }

    private var alertsList: some View {
        VStack(spacing: 0) {
            ForEach(model.filteredAlerts) { alert in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(alert.title)
                            .font(LightRainTheme.FontStyle.headline())
                        Spacer()
                        severityTag(alert.severity)
                    }
                    Text(alert.detail)
                        .font(LightRainTheme.FontStyle.body())
                        .foregroundStyle(Color.lrInkSecondary)
                    Text(alert.firedAt.formatted(date: .abbreviated, time: .standard))
                        .font(LightRainTheme.FontStyle.caption())
                        .foregroundStyle(Color.lrInkSecondary)
                    if let related = alert.relatedEntityId {
                        HStack {
                            Text("Related entity")
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                            Spacer()
                            Button("Track") {
                                model.addToWatchlist(label: related, kind: .position, id: related)
                            }
                            .font(LightRainTheme.FontStyle.caption())
                        }
                    }
                }
                .padding(.vertical, 12)
                HairlineDivider()
            }
        }
        .padding(12)
        .background(Color.lrElevated)
        .overlay(
            RoundedRectangle(cornerRadius: 2)
                .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
        )
    }

    private func severityTag(_ s: AlertSeverity) -> some View {
        let (text, color): (String, Color) = switch s {
        case .critical: ("CRITICAL", Color.lrCritical)
        case .warning: ("WARN", Color.lrWarning)
        case .info: ("INFO", Color.lrInkSecondary)
        }
        return Text(text)
            .font(LightRainTheme.FontStyle.caption())
            .foregroundStyle(color)
    }

    private var watchlistSection: some View {
        Group {
            if model.watchlist.isEmpty {
                Text("No watchlist items. Use Track on an alert to pin an entity.")
                    .font(LightRainTheme.FontStyle.caption())
                    .foregroundStyle(Color.lrInkSecondary)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.lrElevated)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2)
                            .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
                    )
            } else {
                VStack(spacing: 0) {
                    ForEach(model.watchlist) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.label)
                                    .font(LightRainTheme.FontStyle.body())
                                Text(item.kind.rawValue.uppercased())
                                    .font(LightRainTheme.FontStyle.caption())
                                    .foregroundStyle(Color.lrInkSecondary)
                            }
                            Spacer()
                            Button("Remove") {
                                model.removeFromWatchlist(item)
                            }
                            .font(LightRainTheme.FontStyle.caption())
                        }
                        .padding(.vertical, 10)
                        HairlineDivider()
                    }
                }
                .padding(12)
                .background(Color.lrElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
                )
            }
        }
    }

    private var auditSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("Search audit log", text: $model.auditSearch)
                .textFieldStyle(.plain)
                .font(LightRainTheme.FontStyle.body())
                .padding(12)
                .background(Color.lrElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
                )
            VStack(spacing: 0) {
                ForEach(model.filteredAudit) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(entry.action)
                                .font(LightRainTheme.FontStyle.headline())
                            Spacer()
                            Text(entry.timestamp.formatted(date: .abbreviated, time: .shortened))
                                .font(LightRainTheme.FontStyle.caption())
                                .foregroundStyle(Color.lrInkSecondary)
                        }
                        Text("\(entry.actor) · \(entry.context)")
                            .font(LightRainTheme.FontStyle.caption())
                            .foregroundStyle(Color.lrInkSecondary)
                    }
                    .padding(.vertical, 10)
                    HairlineDivider()
                }
            }
            .padding(12)
            .background(Color.lrElevated)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(Color.lrHairline, lineWidth: LightRainTheme.hairline)
            )
        }
    }
}
