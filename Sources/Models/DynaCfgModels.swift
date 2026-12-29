// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import Foundation

/// 动态配置（dynacfg.xml / DynaCfg_split.archive）实用开关项。
/// 这些键不由 ExptService (mmexpt) 读取，而是由微信启动时从账号目录动态配置加载。
struct DynaCfgFeature: Identifiable, Hashable {
    let id: String
    let title: String
    let desc: String
    let keys: [ExptKeyValue]
    let i18n: [String: CatalogText]?

    var localizedTitle: String { CatalogText.pick(i18n)?.title ?? title }
    var localizedDesc: String { CatalogText.pick(i18n)?.desc ?? desc }

    static let curated: [DynaCfgFeature] = [
        DynaCfgFeature(
            id: "dyna_show_send_ok",
            title: "消息显示发送成功标记",
            desc: "自己发送的消息成功送达后显示发送成功标记。",
            keys: [ExptKeyValue(key: "ShowSendOK", value: "1")],
            i18n: [
                "en": CatalogText(title: "Show Sent Checkmark", desc: "Shows a delivery confirmation indicator on messages you send."),
                "zh-Hant": CatalogText(title: "訊息顯示傳送成功標記", desc: "自己傳送的訊息成功送達後顯示傳送成功標記。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_chatroom_remark",
            title: "群聊资料页显示群备注",
            desc: "在普通群聊资料页中显示群备注入口（不含企业互通群）。",
            keys: [ExptKeyValue(key: "MMEnableChatRoomRemark", value: "1")],
            i18n: [
                "en": CatalogText(title: "Group Chat Remarks", desc: "Shows the Group Remark option in group info (non-WeCom groups)."),
                "zh-Hant": CatalogText(title: "群聊資料頁顯示群備註", desc: "在普通群聊資料頁中顯示群備註入口（不含企業互通群）。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_file_ai_summary",
            title: "聊天文件菜单元宝 AI 总结",
            desc: "在聊天文件操作菜单中显示元宝 AI 总结入口（需文件与场景符合条件）。",
            keys: [ExptKeyValue(key: "EnableC2CFileAISummary", value: "1")],
            i18n: [
                "en": CatalogText(title: "AI Summary on Chat Files", desc: "Shows Yuanbao AI Summary in the chat file menu when supported."),
                "zh-Hant": CatalogText(title: "聊天檔案選單元寶 AI 總結", desc: "在聊天檔案操作選單中顯示元寶 AI 總結入口（需檔案與場景符合條件）。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_voice_voip_side_by_side",
            title: "聊天「+」语音与视频通话并列",
            desc: "聊天加号面板中将语音通话与视频通话分开并列显示（值为 2）。",
            keys: [ExptKeyValue(key: "VoiceVOIPSwitch", value: "2")],
            i18n: [
                "en": CatalogText(title: "Separate Voice & Video Call Entries", desc: "Shows Voice Call and Video Call side-by-side in the chat + panel (value 2)."),
                "zh-Hant": CatalogText(title: "聊天「+」語音與視訊通話並列", desc: "聊天加號面板中將語音通話與視訊通話分開並列顯示（值為 2）。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_home_top_video_call",
            title: "首页「+」通话项切换为视频通话",
            desc: "首页右上角「+」菜单中的通话项默认发起视频通话（需菜单包含通话项）。",
            keys: [ExptKeyValue(key: "VOIPCallType", value: "1")],
            i18n: [
                "en": CatalogText(title: "Home + Call Uses Video Call", desc: "Switches the call entry in the home + menu to Video Call."),
                "zh-Hant": CatalogText(title: "首頁「+」通話項切換為視訊通話", desc: "首頁右上角「+」選單中的通話項預設發起視訊通話（需選單包含通話項）。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_voip_callkit",
            title: "来电系统 CallKit 服务开关",
            desc: "放行来电使用系统 CallKit 界面的动态配置判断（反向开关写入 0，另受地区与系统条件限制）。",
            keys: [ExptKeyValue(key: "VoipUseCallKitSwitch", value: "0")],
            i18n: [
                "en": CatalogText(title: "Allow CallKit Service Check", desc: "Allows system CallKit incoming call check (reverse flag: 0; also depends on region/account)."),
                "zh-Hant": CatalogText(title: "來電系統 CallKit 服務開關", desc: "放行來電使用系統 CallKit 介面的動態配置判斷（反向開關寫入 0，另受地區與系統條件限制）。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_voip_ignore_and_minimize",
            title: "允许通话页忽略按钮与最小化",
            desc: "解除通话页「忽略」按钮与通话窗口最小化的屏蔽限制（反向开关写入 0）。",
            keys: [
                ExptKeyValue(key: "VOIPBlockIgnoreButton", value: "0"),
                ExptKeyValue(key: "VOIPBlockMinimizeMode", value: "0")
            ],
            i18n: [
                "en": CatalogText(title: "Allow Call Ignore & Minimize", desc: "Unblocks the Ignore button and floating minimize mode during calls (reverse flags: 0)."),
                "zh-Hant": CatalogText(title: "允許通話頁忽略按鈕與最小化", desc: "解除通話頁「忽略」按鈕與通話視窗最小化的屏蔽限制（反向開關寫入 0）。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_stereo_audio",
            title: "相册视频编码保留立体声",
            desc: "发送相册视频时保留立体声音轨编码（需原视频包含立体声且符合采样率/码率条件）。",
            keys: [ExptKeyValue(key: "EnableStereoAudio", value: "1")],
            i18n: [
                "en": CatalogText(title: "Preserve Stereo Audio in Videos", desc: "Keeps stereo audio when encoding album videos if the source track is stereo."),
                "zh-Hant": CatalogText(title: "相簿影片編碼保留立體聲", desc: "傳送相簿影片時保留立體聲音軌編碼（需原影片包含立體聲且符合取樣率/位元率條件）。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_voice_realtime_and_denoise",
            title: "录音实时转文字与降噪",
            desc: "按住录音时开启实时转文字，并启用 SILK 语音录制降噪。",
            keys: [
                ExptKeyValue(key: "VoiceInputTransInRealTime", value: "1"),
                ExptKeyValue(key: "VoiceNoiseSuppression", value: "1")
            ],
            i18n: [
                "en": CatalogText(title: "Real-Time Voice Transcription & Denoise", desc: "Transcribes voice in real time while recording and enables noise suppression."),
                "zh-Hant": CatalogText(title: "錄音即時轉文字與降噪", desc: "按住錄音時開啟即時轉文字，並啟用 SILK 語音錄製降噪。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_voice_trans_other_lang",
            title: "外语界面显示语音转文字菜单",
            desc: "在非简体中文等其他语言环境下依然显示语音消息转文字菜单。",
            keys: [ExptKeyValue(key: "VoiceTransInOtherLanguageSwitch", value: "1")],
            i18n: [
                "en": CatalogText(title: "Voice-to-Text in All Languages", desc: "Shows the Convert to Text option for voice messages in non-Chinese locales."),
                "zh-Hant": CatalogText(title: "外語介面顯示語音轉文字選單", desc: "在非簡體中文等其他語言環境下依然顯示語音訊息轉文字選單。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_ocr_and_translate",
            title: "新版图片 OCR 翻译与消息/朋友圈翻译",
            desc: "启用新版图片文字识别翻译，并确保聊天消息与朋友圈翻译功能开启。",
            keys: [
                ExptKeyValue(key: "EnableNewOCRTranslation", value: "1"),
                ExptKeyValue(key: "TranslateMsgOff", value: "0"),
                ExptKeyValue(key: "TranslateSnsOff", value: "0")
            ],
            i18n: [
                "en": CatalogText(title: "New OCR & Message/Moments Translate", desc: "Enables new OCR image translation and keeps chat/Moments translation enabled."),
                "zh-Hant": CatalogText(title: "新版圖片 OCR 翻譯與訊息/朋友圈翻譯", desc: "啟用新版圖片文字識別翻譯，並確保聊天訊息與朋友圈翻譯功能開啟。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_status_allow_comment",
            title: "微信状态允许评论",
            desc: "允许好友对微信状态发表评论互动。",
            keys: [ExptKeyValue(key: "StatusAllowComment", value: "1")],
            i18n: [
                "en": CatalogText(title: "Allow Comments on Status", desc: "Allows friends to comment on WeChat Status posts."),
                "zh-Hant": CatalogText(title: "微信狀態允許評論", desc: "允許好友對微信狀態發表評論互動。")
            ]
        ),
        DynaCfgFeature(
            id: "dyna_fts_fast_search",
            title: "本地搜索快速建索引与内存缓存",
            desc: "开启本地搜索快速建索引并使用内存缓存，加快聊天记录搜索速度。",
            keys: [
                ExptKeyValue(key: "EnableFtsFastIndexing", value: "1"),
                ExptKeyValue(key: "EnableFtsMsgMemSearch", value: "1")
            ],
            i18n: [
                "en": CatalogText(title: "Faster Local Search Indexing & Cache", desc: "Enables fast local FTS indexing and in-memory message search cache."),
                "zh-Hant": CatalogText(title: "本機搜尋快速建索引與記憶體快取", desc: "開啟本機搜尋快速建索引並使用記憶體快取，加快聊天紀錄搜尋速度。")
            ]
        ),
    ]
}
