// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import SwiftUI

/// 动态配置（dynacfg.xml / DynaCfg_split.archive）实用功能开关页。
struct DynaCfgSwitchesView: View {
    @EnvironmentObject private var store: WCLabStore

    var body: some View {
        Form {
            Section {
                ForEach(DynaCfgFeature.curated) { feature in
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(feature.localizedTitle, isOn: Binding(
                            get: { store.isDynaFeatureEnabled(feature) },
                            set: { store.setDynaFeature(feature, enabled: $0) }
                        ))
                        .disabled(!store.sandboxReady || store.isBusy || store.dynaCfg == nil)

                        Text(feature.localizedDesc)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 2) {
                            ForEach(feature.keys, id: \.key) { kv in
                                HStack(alignment: .firstTextBaseline) {
                                    Text(kv.key)
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                    Spacer(minLength: 8)
                                    if let cur = store.dynaCfgItems[kv.key] {
                                        Text("Value: \(cur)")
                                            .foregroundStyle(.secondary)
                                    } else {
                                        Text("Target: \(kv.value)")
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .font(.system(.caption2, design: .monospaced))
                            }
                        }
                    }
                    .padding(.vertical, 3)
                }
            } footer: {
                Text("Writes to dynacfg.xml / DynaCfg_split.archive. Fully close WeChat before changing; turning a switch off restores the state from before the first edit.")
            }
        }
        .navigationTitle("Dynamic Feature Switches")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if store.showsActivity { ProgressView() }
            }
        }
    }
}
