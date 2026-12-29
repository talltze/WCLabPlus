// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import AVFoundation
import Foundation

/// 微信聊天拍摄「变焦倍率控件 + 自动微距机型白名单」所需的键值与机型配置工具。
enum CameraZoomKeys {
    /// 机型白名单（JSON 字符串数组），例如：["iPhone17,2","iPhone19,2"]
    static let supportSwitch = "clicfg_c2c_sight_zoom_factor_control_function_is_support_switch"
    /// 各机型可选变焦倍率档位（JSON 字典），例如：{"iPhone17,2":[0.5,1,2,5]}
    static let zoomFactors = "clicfg_c2c_sight_zoom_factor_control_function_zoom_factors"
    /// 各机型最大显示变焦倍率（JSON 字典，值为单元素数组），例如：{"iPhone17,2":[25]}
    static let maxZoomFactor = "clicfg_c2c_sight_zoom_factor_control_function_max_zoom_factor"

    /// 变焦倍率控件主开关（iOS 18+）
    static let zoomControlEnabled = "clicfg_c2c_sight_zoom_factor_control_function_enabled"
    /// 聊天拍摄：自动微距
    static let autoMacroEnabled = "clicfg_c2c_sight_auto_macro_switch_function_enabled"
    /// 聊天拍摄：普通拍摄会话使用自动微距（8.0.81+）
    static let autoMacroNormalSession = "clicfg_c2c_sight_auto_macro_use_normal_session_enable"
    /// 聊天拍摄：双摄或三摄自动切换
    static let tripleCameraSwitch = "clicfg_c2c_sight_take_photo_opt_use_triple_camera"
    /// 对焦自动切镜头（iPhone 13 及以上分支）
    static let autoSwitchWhenFocusing = "clicfg_camera_enable_auto_switch_camera_when_focusing"
    /// 聊天拍摄：镜头切换过渡动画（8.0.81+）
    static let lensSwitchTransition = "clicfg_c2c_sight_lens_switch_transition_enable"
    /// 聊天拍摄：拍照锁定对焦、曝光及白平衡（8.0.81+）
    static let lock3AEnabled = "clicfg_c2c_sight_take_photo_opt_lock_3a_enable"
    /// 拍照速度与质量优先级：1 快速 / 2 均衡 / 3 质量（8.0.81+）
    static let qualityPrioritization = "clicfg_c2c_sight_take_photo_opt_quality_prioritization"

    static let allManagedKeys: [String] = [
        supportSwitch,
        zoomFactors,
        maxZoomFactor,
        zoomControlEnabled,
        autoMacroEnabled,
        autoMacroNormalSession,
        tripleCameraSwitch,
        autoSwitchWhenFocusing,
        lensSwitchTransition,
        lock3AEnabled,
        qualityPrioritization
    ]
}

enum CameraZoomDetectSource: Equatable {
    case knownModel
    case hardwareProbe
    case manualRequired

    var label: String {
        switch self {
        case .knownModel: return String(localized: "Auto-detected from device database")
        case .hardwareProbe: return String(localized: "Probed from camera hardware (editable)")
        case .manualRequired: return String(localized: "Unrecognized device — please fill in manually")
        }
    }
}

struct DeviceCameraSpec: Hashable {
    let identifier: String
    let marketingName: String
    let zoomFactors: [Double]
    let maxZoomFactor: Double
    let supportsMacro: Bool
}

struct DetectedDeviceCamera {
    let identifier: String
    let marketingName: String?
    let zoomFactors: [Double]?
    let maxZoomFactor: Double?
    let source: CameraZoomDetectSource
}

struct CameraZoomPreset: Identifiable, Hashable {
    var id: String { label }
    let label: String
    let factors: [Double]
    let maxZoom: Double
}

enum CameraZoomCatalog {
    /// 内置已知 iPhone 机型的原生相机焦段与最大拍照变焦倍数。
    static let knownSpecs: [String: DeviceCameraSpec] = {
        let list: [DeviceCameraSpec] = [
            // iPhone 11 series
            DeviceCameraSpec(identifier: "iPhone12,1", marketingName: "iPhone 11", zoomFactors: [0.5, 1], maxZoomFactor: 5, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone12,3", marketingName: "iPhone 11 Pro", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone12,5", marketingName: "iPhone 11 Pro Max", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone12,8", marketingName: "iPhone SE (2nd gen)", zoomFactors: [1], maxZoomFactor: 5, supportsMacro: false),

            // iPhone 12 series
            DeviceCameraSpec(identifier: "iPhone13,1", marketingName: "iPhone 12 mini", zoomFactors: [0.5, 1], maxZoomFactor: 5, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone13,2", marketingName: "iPhone 12", zoomFactors: [0.5, 1], maxZoomFactor: 5, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone13,3", marketingName: "iPhone 12 Pro", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone13,4", marketingName: "iPhone 12 Pro Max", zoomFactors: [0.5, 1, 2.5], maxZoomFactor: 12, supportsMacro: false),

            // iPhone 13 series
            DeviceCameraSpec(identifier: "iPhone14,4", marketingName: "iPhone 13 mini", zoomFactors: [0.5, 1], maxZoomFactor: 5, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone14,5", marketingName: "iPhone 13", zoomFactors: [0.5, 1], maxZoomFactor: 5, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone14,2", marketingName: "iPhone 13 Pro", zoomFactors: [0.5, 1, 3], maxZoomFactor: 15, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone14,3", marketingName: "iPhone 13 Pro Max", zoomFactors: [0.5, 1, 3], maxZoomFactor: 15, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone14,6", marketingName: "iPhone SE (3rd gen)", zoomFactors: [1], maxZoomFactor: 5, supportsMacro: false),

            // iPhone 14 series
            DeviceCameraSpec(identifier: "iPhone14,7", marketingName: "iPhone 14", zoomFactors: [0.5, 1], maxZoomFactor: 5, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone14,8", marketingName: "iPhone 14 Plus", zoomFactors: [0.5, 1], maxZoomFactor: 5, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone15,2", marketingName: "iPhone 14 Pro", zoomFactors: [0.5, 1, 2, 3], maxZoomFactor: 15, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone15,3", marketingName: "iPhone 14 Pro Max", zoomFactors: [0.5, 1, 2, 3], maxZoomFactor: 15, supportsMacro: true),

            // iPhone 15 series
            DeviceCameraSpec(identifier: "iPhone15,4", marketingName: "iPhone 15", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone15,5", marketingName: "iPhone 15 Plus", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: false),
            DeviceCameraSpec(identifier: "iPhone16,1", marketingName: "iPhone 15 Pro", zoomFactors: [0.5, 1, 2, 3], maxZoomFactor: 15, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone16,2", marketingName: "iPhone 15 Pro Max", zoomFactors: [0.5, 1, 2, 5], maxZoomFactor: 25, supportsMacro: true),

            // iPhone 16 series
            DeviceCameraSpec(identifier: "iPhone17,1", marketingName: "iPhone 16 Pro", zoomFactors: [0.5, 1, 2, 5], maxZoomFactor: 25, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone17,2", marketingName: "iPhone 16 Pro Max", zoomFactors: [0.5, 1, 2, 5], maxZoomFactor: 25, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone17,3", marketingName: "iPhone 16", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone17,4", marketingName: "iPhone 16 Plus", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone17,5", marketingName: "iPhone 16e", zoomFactors: [1, 2], maxZoomFactor: 10, supportsMacro: false),

            // iPhone 17 series (2025)
            DeviceCameraSpec(identifier: "iPhone18,1", marketingName: "iPhone 17 Pro", zoomFactors: [0.5, 1, 2, 4, 8], maxZoomFactor: 40, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone18,2", marketingName: "iPhone 17 Pro Max", zoomFactors: [0.5, 1, 2, 4, 8], maxZoomFactor: 40, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone18,3", marketingName: "iPhone 17", zoomFactors: [0.5, 1, 2], maxZoomFactor: 10, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone18,4", marketingName: "iPhone Air", zoomFactors: [1, 2], maxZoomFactor: 10, supportsMacro: false),

            // iPhone 18 Pro series (2026)
            DeviceCameraSpec(identifier: "iPhone19,1", marketingName: "iPhone 18 Pro", zoomFactors: [0.5, 1, 2, 4, 8], maxZoomFactor: 40, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone19,2", marketingName: "iPhone 18 Pro", zoomFactors: [0.5, 1, 2, 4, 8], maxZoomFactor: 40, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone19,3", marketingName: "iPhone 18 Pro Max", zoomFactors: [0.5, 1, 2, 4, 8], maxZoomFactor: 40, supportsMacro: true),
            DeviceCameraSpec(identifier: "iPhone19,7", marketingName: "iPhone 18 Pro Max", zoomFactors: [0.5, 1, 2, 4, 8], maxZoomFactor: 40, supportsMacro: true),
        ]
        return Dictionary(uniqueKeysWithValues: list.map { ($0.identifier, $0) })
    }()

    /// 供未识别机型快速点选的常用焦段预设。
    static let quickPresets: [CameraZoomPreset] = [
        CameraZoomPreset(label: "0.5, 1, 2, 5 · 25x (15 PM / 16 Pro / 16 PM)", factors: [0.5, 1, 2, 5], maxZoom: 25),
        CameraZoomPreset(label: "0.5, 1, 2, 4, 8 · 40x (17 Pro / 18 Pro)", factors: [0.5, 1, 2, 4, 8], maxZoom: 40),
        CameraZoomPreset(label: "0.5, 1, 2, 3 · 15x (14 Pro / 15 Pro)", factors: [0.5, 1, 2, 3], maxZoom: 15),
        CameraZoomPreset(label: "0.5, 1, 3 · 15x (13 Pro / 13 PM)", factors: [0.5, 1, 3], maxZoom: 15),
        CameraZoomPreset(label: "0.5, 1, 2 · 10x (15 / 16 / 17)", factors: [0.5, 1, 2], maxZoom: 10),
        CameraZoomPreset(label: "0.5, 1 · 5x (11 / 12 / 13 / 14)", factors: [0.5, 1], maxZoom: 5),
    ]

    /// 读取当前设备硬件代号（如 iPhone17,2）。模拟器优先读 SIMULATOR_MODEL_IDENTIFIER，缺省返回 iPhone17,2 便于预览。
    static func currentHardwareIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machine = Mirror(reflecting: systemInfo.machine).children.reduce(into: "") { acc, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            acc.append(Character(UnicodeScalar(UInt8(value))))
        }
        #if targetEnvironment(simulator)
        if let sim = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"], !sim.isEmpty {
            return sim
        }
        return "iPhone17,2"
        #else
        return machine
        #endif
    }

    /// 识别当前设备代号、焦段档位与最大变焦倍数：
    /// 1) 优先查内置机型表（给出与系统相机一致的精确档位与拍照最大倍率）；
    /// 2) 表里没有的新机型，尝试通过 AVCaptureDevice 读取物理镜头切换点估算焦段；
    /// 3) 均无法识别时返回 manualRequired，由用户在界面手动填写。
    static func detectCurrentDevice() -> DetectedDeviceCamera {
        let id = currentHardwareIdentifier()
        if let spec = knownSpecs[id] {
            return DetectedDeviceCamera(
                identifier: id,
                marketingName: spec.marketingName,
                zoomFactors: spec.zoomFactors,
                maxZoomFactor: spec.maxZoomFactor,
                source: .knownModel
            )
        }
        if let probed = probeHardwareCamera() {
            return DetectedDeviceCamera(
                identifier: id,
                marketingName: nil,
                zoomFactors: probed.factors,
                maxZoomFactor: probed.maxZoom,
                source: .hardwareProbe
            )
        }
        return DetectedDeviceCamera(
            identifier: id,
            marketingName: nil,
            zoomFactors: nil,
            maxZoomFactor: nil,
            source: .manualRequired
        )
    }

    /// 只读取摄像头元数据（不创建 AVCaptureDeviceInput、不申请相机权限），尝试为未知新机型估算光学焦段。
    private static func probeHardwareCamera() -> (factors: [Double], maxZoom: Double?)? {
        #if targetEnvironment(simulator)
        return nil
        #else
        let candidates: [AVCaptureDevice.DeviceType] = [
            .builtInTripleCamera,
            .builtInDualWideCamera,
            .builtInDualCamera,
            .builtInWideAngleCamera
        ]
        guard let device = candidates.compactMap({
            AVCaptureDevice.default($0, for: .video, position: .back)
        }).first else {
            return nil
        }

        let hasUltraWide = (device.deviceType == .builtInTripleCamera || device.deviceType == .builtInDualWideCamera)
        let switchOvers = device.virtualDeviceSwitchOverVideoZoomFactors.map(\.doubleValue)
        let wideBase: Double = hasUltraWide ? (switchOvers.first ?? 2.0) : 1.0
        guard wideBase > 0 else { return nil }

        // 判断主摄是否支持 48MP 裁切 2x
        let has48MP = device.formats.contains { fmt in
            fmt.supportedMaxPhotoDimensions.contains { $0.width >= 8000 }
        }

        var stops: [Double] = []
        if hasUltraWide {
            stops.append(roundTo1Decimal(1.0 / wideBase))
        }
        stops.append(1.0)
        if has48MP {
            stops.append(2.0)
        }

        let extraSwitchOvers = hasUltraWide ? Array(switchOvers.dropFirst()) : switchOvers
        for rawFactor in extraSwitchOvers {
            let display = roundTo1Decimal(rawFactor / wideBase)
            if display > 1.05 {
                stops.append(display)
            }
        }

        let deduped = normalizeFactors(stops)
        guard !deduped.isEmpty else { return nil }

        // 仅作合理估算：若系统给的 videoMaxZoomFactor 有效则换算为相对 1x 的显示倍率
        let rawMax = Double(min(device.maxAvailableVideoZoomFactor, device.activeFormat.videoMaxZoomFactor))
        let displayMax = floor(rawMax / wideBase)
        let estimatedMax: Double? = (displayMax >= 2 && displayMax <= 100) ? displayMax : nil

        return (deduped, estimatedMax)
        #endif
    }

    private static func roundTo1Decimal(_ v: Double) -> Double {
        (v * 10.0).rounded() / 10.0
    }

    static func normalizeFactors(_ raw: [Double]) -> [Double] {
        var result: [Double] = []
        for value in raw.sorted() where value > 0 && value.isFinite {
            let rounded = (value * 100.0).rounded() / 100.0
            if result.last.map({ abs($0 - rounded) > 0.01 }) ?? true {
                result.append(rounded)
            }
        }
        return result
    }
}

/// 解析与无损合并微信 3 个变焦 JSON 键（保留微信原有其他机型配置，仅增改指定机型）。
enum CameraZoomJSON {
    struct OrderedNumberMap {
        var entries: [(key: String, values: [Double])]

        func values(for key: String) -> [Double]? {
            entries.first(where: { $0.key == key })?.values
        }

        mutating func set(_ values: [Double], for key: String) {
            if let idx = entries.firstIndex(where: { $0.key == key }) {
                entries[idx] = (key, values)
            } else {
                entries.insert((key, values), at: 0)
            }
        }

        mutating func remove(_ key: String) {
            entries.removeAll { $0.key == key }
        }
    }

    // MARK: - 用户输入解析与格式化

    /// 支持英文/中文逗号、空格、斜杠分隔，例如 "0.5, 1, 2, 5" 或 "0.5、1、2、5" 或 "0.5x 1x 2x 5x"。
    static func parseFactorsInput(_ text: String) -> [Double]? {
        let separators = CharacterSet(charactersIn: ",，、;；/ \t\n")
        let tokens = text
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "x", with: "", options: .caseInsensitive) }
            .filter { !$0.isEmpty }
        guard !tokens.isEmpty else { return nil }
        var nums: [Double] = []
        for token in tokens {
            guard let n = Double(token), n > 0, n <= 200, n.isFinite else { return nil }
            nums.append(n)
        }
        let normalized = CameraZoomCatalog.normalizeFactors(nums)
        return normalized.isEmpty ? nil : normalized
    }

    static func parseMaxZoomInput(_ text: String) -> Double? {
        let trimmed = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "x", with: "", options: .caseInsensitive)
        guard let n = Double(trimmed), n >= 1, n <= 200, n.isFinite else { return nil }
        return (n * 100.0).rounded() / 100.0
    }

    static func formatNumber(_ value: Double) -> String {
        let roundedInt = value.rounded()
        if abs(value - roundedInt) < 1e-6 {
            return String(Int(roundedInt))
        }
        let s = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), value)
        return s.replacingOccurrences(of: #"0+$"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"\.$"#, with: "", options: .regularExpression)
    }

    static func formatFactorsDisplay(_ values: [Double]) -> String {
        values.map(formatNumber).joined(separator: ",")
    }

    // MARK: - 微信现有 JSON 解析

    static func parseWhitelist(_ raw: String?) -> [String] {
        guard let raw, let data = raw.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [String] else {
            return []
        }
        return arr
    }

    static func parseNumberMap(_ raw: String?) -> OrderedNumberMap {
        guard let raw, let data = raw.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return OrderedNumberMap(entries: [])
        }
        // 尽量按原字符串出现顺序保留键，避免无谓重排。
        let orderedKeys = extractKeyOrder(from: raw, validKeys: Set(dict.keys))
        var entries: [(String, [Double])] = []
        for key in orderedKeys {
            if let nums = extractNumbers(dict[key]) {
                entries.append((key, nums))
            }
        }
        return OrderedNumberMap(entries: entries)
    }

    private static func extractNumbers(_ any: Any?) -> [Double]? {
        if let arr = any as? [NSNumber] {
            return arr.map(\.doubleValue)
        }
        if let arr = any as? [Any] {
            let mapped = arr.compactMap { ($0 as? NSNumber)?.doubleValue ?? ($0 as? String).flatMap(Double.init) }
            return mapped.isEmpty ? nil : mapped
        }
        if let num = any as? NSNumber {
            return [num.doubleValue]
        }
        return nil
    }

    private static func extractKeyOrder(from raw: String, validKeys: Set<String>) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        if let regex = try? NSRegularExpression(pattern: #""([^"\\]+)"\s*:"#) {
            let ns = raw as NSString
            for match in regex.matches(in: raw, range: NSRange(location: 0, length: ns.length)) {
                let k = ns.substring(with: match.range(at: 1))
                if validKeys.contains(k), seen.insert(k).inserted {
                    result.append(k)
                }
            }
        }
        for k in validKeys.sorted() where seen.insert(k).inserted {
            result.append(k)
        }
        return result
    }

    // MARK: - 紧凑 JSON 合并输出（与微信原格式完全一致）

    static func mergeWhitelist(existing raw: String?, adding deviceID: String) -> String {
        var list = parseWhitelist(raw)
        if !list.contains(deviceID) {
            list.insert(deviceID, at: 0)
        }
        return encodeStringArray(list)
    }

    static func mergeZoomFactors(existing raw: String?, deviceID: String, factors: [Double]) -> String {
        var map = parseNumberMap(raw)
        map.set(factors, for: deviceID)
        return encodeNumberMap(map)
    }

    static func mergeMaxZoom(existing raw: String?, deviceID: String, maxZoom: Double) -> String {
        var map = parseNumberMap(raw)
        map.set([maxZoom], for: deviceID)
        return encodeNumberMap(map)
    }

    static func encodeStringArray(_ items: [String]) -> String {
        "[" + items.map(jsonEscape).joined(separator: ",") + "]"
    }

    static func encodeNumberMap(_ map: OrderedNumberMap) -> String {
        let pairs = map.entries.map { entry in
            let nums = entry.values.map(formatNumber).joined(separator: ",")
            return "\(jsonEscape(entry.key)):[\(nums)]"
        }
        return "{" + pairs.joined(separator: ",") + "}"
    }

    private static func jsonEscape(_ s: String) -> String {
        let escaped = s
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        return "\"\(escaped)\""
    }
}
