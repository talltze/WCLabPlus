// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import SwiftUI

/// 微信聊天拍摄「变焦倍率控件 + 机型白名单 + 焦段/最大倍率」专用配置页。
struct CameraZoomView: View {
    @EnvironmentObject private var store: WCLabStore

    @State private var detected = CameraZoomCatalog.detectCurrentDevice()
    @State private var deviceIDText = ""
    @State private var factorsText = ""
    @State private var maxZoomText = ""

    @State private var includeZoomMaster = true
    @State private var includeAutoMacro = true
    @State private var includeMultiLens = true
    @State private var includeLock3A = true
    @State private var qualityPriority: Int = 3
    @State private var loaded = false

    private var trimmedDeviceID: String {
        deviceIDText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var parsedFactors: [Double]? {
        CameraZoomJSON.parseFactorsInput(factorsText)
    }

    private var parsedMaxZoom: Double? {
        CameraZoomJSON.parseMaxZoomInput(maxZoomText)
    }

    private var canApply: Bool {
        !trimmedDeviceID.isEmpty && parsedFactors != nil && parsedMaxZoom != nil && store.sandboxReady && !store.isBusy
    }

    private var currentWhitelist: [String] {
        CameraZoomJSON.parseWhitelist(store.keyValues[CameraZoomKeys.supportSwitch])
    }

    private var isCurrentDeviceWhitelisted: Bool {
        !trimmedDeviceID.isEmpty && currentWhitelist.contains(trimmedDeviceID)
    }

    private var currentZoomMap: CameraZoomJSON.OrderedNumberMap {
        CameraZoomJSON.parseNumberMap(store.keyValues[CameraZoomKeys.zoomFactors])
    }

    private var currentMaxZoomMap: CameraZoomJSON.OrderedNumberMap {
        CameraZoomJSON.parseNumberMap(store.keyValues[CameraZoomKeys.maxZoomFactor])
    }

    private var previewWhitelistJSON: String {
        guard !trimmedDeviceID.isEmpty else { return "" }
        return CameraZoomJSON.mergeWhitelist(existing: store.keyValues[CameraZoomKeys.supportSwitch], adding: trimmedDeviceID)
    }

    private var previewFactorsJSON: String {
        guard !trimmedDeviceID.isEmpty, let factors = parsedFactors else { return "" }
        return CameraZoomJSON.mergeZoomFactors(existing: store.keyValues[CameraZoomKeys.zoomFactors], deviceID: trimmedDeviceID, factors: factors)
    }

    private var previewMaxZoomJSON: String {
        guard !trimmedDeviceID.isEmpty, let maxZoom = parsedMaxZoom else { return "" }
        return CameraZoomJSON.mergeMaxZoom(existing: store.keyValues[CameraZoomKeys.maxZoomFactor], deviceID: trimmedDeviceID, maxZoom: maxZoom)
    }

    var body: some View {
        Form {
            Section {
                LabeledContent("Detected Device") {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(detected.identifier)
                            .font(.body.monospaced())
                        if let name = detected.marketingName {
                            Text(name)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                LabeledContent("Detection Status") {
                    Text(detected.source.label)
                        .font(.caption)
                        .foregroundStyle(detected.source == .manualRequired ? .orange : .secondary)
                        .multilineTextAlignment(.trailing)
                }

                LabeledContent("Current Whitelist") {
                    Text(isCurrentDeviceWhitelisted ? String(localized: "Included") : String(localized: "Not Included"))
                        .foregroundStyle(isCurrentDeviceWhitelisted ? .green : .orange)
                }

                if let existingFactors = currentZoomMap.values(for: trimmedDeviceID) {
                    LabeledContent("WeChat Cached Stops", value: CameraZoomJSON.formatFactorsDisplay(existingFactors))
                }
                if let existingMax = currentMaxZoomMap.values(for: trimmedDeviceID)?.first {
                    LabeledContent("WeChat Cached Max", value: "\(CameraZoomJSON.formatNumber(existingMax))x")
                }
            } header: {
                Text("Current Device")
            } footer: {
                Text("WeChat checks your hardware model identifier (such as iPhone17,2 for iPhone 16 Pro Max) against its whitelist before showing zoom controls and auto macro.")
            }

            Section {
                HStack {
                    Text("Device Identifier")
                    Spacer()
                    TextField("iPhone17,2", text: $deviceIDText)
                        .font(.body.monospaced())
                        .multilineTextAlignment(.trailing)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Zoom Stops")
                        Spacer()
                        TextField("0.5,1,2,5", text: $factorsText)
                            .font(.body.monospaced())
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numbersAndPunctuation)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    if let parsedFactors {
                        Text("Parsed: [\(CameraZoomJSON.formatFactorsDisplay(parsedFactors))]")
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    } else if !factorsText.trimmingCharacters(in: .whitespaces).isEmpty {
                        Text("Invalid zoom stops. Separate numbers with commas, e.g. 0.5,1,2,5")
                            .font(.caption)
                            .foregroundStyle(.red)
                    } else {
                        Text("Enter comma-separated zoom stops for your cameras, e.g. 0.5,1,2,5")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Max Zoom Factor")
                        Spacer()
                        TextField("25", text: $maxZoomText)
                            .font(.body.monospaced())
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    if let parsedMaxZoom {
                        Text("Parsed: [\(CameraZoomJSON.formatNumber(parsedMaxZoom))]")
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    } else if !maxZoomText.trimmingCharacters(in: .whitespaces).isEmpty {
                        Text("Enter a valid number between 1 and 200, e.g. 25")
                            .font(.caption)
                            .foregroundStyle(.red)
                    } else {
                        Text("Enter the maximum display zoom factor, e.g. 15, 25, or 40")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }

                if detected.zoomFactors != nil || detected.maxZoomFactor != nil {
                    Button {
                        applyDetectedDefaults()
                    } label: {
                        Label("Fill Auto-Detected Values", systemImage: "wand.and.stars")
                    }
                }

                Menu {
                    ForEach(CameraZoomCatalog.quickPresets) { preset in
                        Button(preset.label) {
                            factorsText = CameraZoomJSON.formatFactorsDisplay(preset.factors)
                            maxZoomText = CameraZoomJSON.formatNumber(preset.maxZoom)
                        }
                    }
                } label: {
                    Label("Choose Common Camera Preset", systemImage: "camera.aperture")
                }
            } header: {
                Text("Whitelist & Focal Length Settings")
            } footer: {
                Text("Existing devices already in WeChat's server config (such as iPhone19,2 / iPhone19,3) are preserved; only your device entry is merged in.")
            }

            Section {
                Toggle("Enable Zoom Factor Controls (iOS 18+)", isOn: $includeZoomMaster)
                Toggle("Auto Macro & Normal Session Macro", isOn: $includeAutoMacro)
                Toggle("Multi-Lens Auto Switch & Transition", isOn: $includeMultiLens)
                Toggle("Lock Focus / Exposure / WB (3A)", isOn: $includeLock3A)
                Picker("Photo Quality Priority", selection: $qualityPriority) {
                    Text("Speed (1)").tag(1)
                    Text("Balanced (2)").tag(2)
                    Text("Quality (3)").tag(3)
                }
            } header: {
                Text("Companion Camera Switches")
            } footer: {
                Text("Writes the 3 device JSON keys together with the selected camera switches in one step.")
            }

            Section {
                Button {
                    applyConfig()
                } label: {
                    Label("Write Camera Zoom Config to WeChat", systemImage: "checkmark.circle")
                }
                .disabled(!canApply)

                Button(role: .destructive) {
                    store.restoreKeys(CameraZoomKeys.allManagedKeys, onlyModified: true)
                } label: {
                    Label("Restore Original Camera Config", systemImage: "arrow.uturn.backward")
                }
                .disabled(!store.sandboxReady || store.isBusy)
            }

            if !previewWhitelistJSON.isEmpty {
                Section("Merged JSON Preview") {
                    previewRow(CameraZoomKeys.supportSwitch, value: previewWhitelistJSON)
                    if !previewFactorsJSON.isEmpty {
                        previewRow(CameraZoomKeys.zoomFactors, value: previewFactorsJSON)
                    }
                    if !previewMaxZoomJSON.isEmpty {
                        previewRow(CameraZoomKeys.maxZoomFactor, value: previewMaxZoomJSON)
                    }
                }
            }
        }
        .navigationTitle("Camera Zoom & Whitelist")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if store.showsActivity { ProgressView() }
            }
        }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            loadInitialValues()
        }
    }

    private func previewRow(_ key: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(key)
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
        }
        .padding(.vertical, 2)
    }

    private func loadInitialValues() {
        detected = CameraZoomCatalog.detectCurrentDevice()
        deviceIDText = detected.identifier

        // 若微信缓存里已经为当前机型配过焦段或最大倍率，优先回显已配值，否则使用自动识别值。
        let cachedFactors = currentZoomMap.values(for: detected.identifier)
        let cachedMax = currentMaxZoomMap.values(for: detected.identifier)?.first

        if let factors = cachedFactors ?? detected.zoomFactors {
            factorsText = CameraZoomJSON.formatFactorsDisplay(factors)
        }
        if let maxZoom = cachedMax ?? detected.maxZoomFactor {
            maxZoomText = CameraZoomJSON.formatNumber(maxZoom)
        }

        if let qStr = store.keyValues[CameraZoomKeys.qualityPrioritization],
           let qVal = Int(qStr), (1...3).contains(qVal) {
            qualityPriority = qVal
        }
    }

    private func applyDetectedDefaults() {
        deviceIDText = detected.identifier
        if let factors = detected.zoomFactors {
            factorsText = CameraZoomJSON.formatFactorsDisplay(factors)
        }
        if let maxZoom = detected.maxZoomFactor {
            maxZoomText = CameraZoomJSON.formatNumber(maxZoom)
        }
    }

    private func applyConfig() {
        guard !trimmedDeviceID.isEmpty, let factors = parsedFactors, let maxZoom = parsedMaxZoom else { return }

        var extraBoolKeys: [String: String] = [:]
        if includeZoomMaster {
            extraBoolKeys[CameraZoomKeys.zoomControlEnabled] = "1"
        }
        if includeAutoMacro {
            extraBoolKeys[CameraZoomKeys.autoMacroEnabled] = "1"
            extraBoolKeys[CameraZoomKeys.autoMacroNormalSession] = "1"
        }
        if includeMultiLens {
            extraBoolKeys[CameraZoomKeys.tripleCameraSwitch] = "1"
            extraBoolKeys[CameraZoomKeys.autoSwitchWhenFocusing] = "1"
            extraBoolKeys[CameraZoomKeys.lensSwitchTransition] = "1"
        }
        if includeLock3A {
            extraBoolKeys[CameraZoomKeys.lock3AEnabled] = "1"
        }
        extraBoolKeys[CameraZoomKeys.qualityPrioritization] = String(qualityPriority)

        store.applyCameraZoomConfig(
            deviceID: trimmedDeviceID,
            factors: factors,
            maxZoom: maxZoom,
            companionKeys: extraBoolKeys
        )
    }
}
