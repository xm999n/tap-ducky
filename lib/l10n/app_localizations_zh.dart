// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get deviceInfo => '设备信息';

  @override
  String get panicStop => '紧急停止';

  @override
  String get logs => '日志';

  @override
  String get device => '设备';

  @override
  String get recentPayloads => '最近的 载荷';

  @override
  String get newItem => '新建';

  @override
  String get viewAllPayloads => '查看全部 载荷';

  @override
  String get quickAccess => '快速访问';

  @override
  String get execute => '执行';

  @override
  String get payloadManager => '载荷 管理器';

  @override
  String get createEditImportExport => '创建、编辑、导入、导出';

  @override
  String get scheduler => '计划任务';

  @override
  String get timeWindowsTriggers => '时间窗口与触发器';

  @override
  String get settings => '设置';

  @override
  String get themeLoggingHidConfig => '主题、日志与 HID 配置';

  @override
  String get executionHistory => '执行历史';

  @override
  String get diagnosticsCompatibility => '诊断与兼容性';

  @override
  String get emergencyStopAndTeardown => '紧急停止并拆除 Gadget';

  @override
  String get disarm => '解除武装';

  @override
  String get armSession => '武装会话';

  @override
  String get stop => '停止';

  @override
  String get createPayload => '创建 载荷';

  @override
  String get importFromGithubStore => '从 GitHub Store 导入';

  @override
  String get payloads => '载荷';

  @override
  String get schedule => '计划任务';

  @override
  String get advancedSettings => '高级设置';

  @override
  String get about => '关于';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get close => '关闭';

  @override
  String get run => '运行';

  @override
  String get importAction => '导入';

  @override
  String get exportAction => '导出';

  @override
  String get search => '搜索';

  @override
  String get all => '全部';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get newPayload => '新建 载荷';

  @override
  String get newSchedule => '新建计划';

  @override
  String get createSchedule => '创建计划';

  @override
  String get createPayloadFirst => '请先创建 载荷，再创建计划。';

  @override
  String get noPayloadsAvailable => '暂无 载荷';

  @override
  String get createOrImportPayload => '请先创建或导入 载荷。';

  @override
  String get noSchedulesConfigured => '尚未配置计划';

  @override
  String get createScheduleAutomatically => '创建计划后，可按时间或触发器自动运行 载荷。';

  @override
  String get settingsReset => '设置已恢复默认值';

  @override
  String get noBrowser => '没有可用的浏览器';

  @override
  String get resetAllSettings => '重置所有设置';

  @override
  String get appearance => '外观';

  @override
  String get customizeVisualExperience => '自定义视觉体验';

  @override
  String get execution => '执行';

  @override
  String get controlPayloadBehavior => '控制 载荷 行为与执行时序';

  @override
  String get enableLogging => '启用日志';

  @override
  String get recordExecutionEvents => '记录执行事件和结果';

  @override
  String get randomizeTiming => '随机化时序';

  @override
  String get randomizeTimingDescription => '加入少量抖动以模拟真实键入';

  @override
  String get keepScreenOn => '保持屏幕常亮';

  @override
  String get preventsSleeping => '执行期间防止屏幕休眠';

  @override
  String get payloadsStore => '载荷 商店';

  @override
  String get browseGithubRepos => '浏览 GitHub 仓库并导入 载荷';

  @override
  String get advanced => '高级';

  @override
  String get usbGadgetPresetsHotkeys => 'USB Gadget、预设与快捷键';

  @override
  String get hidControl => 'HID 控制';

  @override
  String get usbGadgetSessionStatus => 'USB Gadget 会话状态';

  @override
  String get rootAvailable => 'Root 可用';

  @override
  String get hidSupported => 'HID 支持';

  @override
  String get hidSession => 'HID 会话';

  @override
  String get available => '可用';

  @override
  String get unavailable => '不可用';

  @override
  String get supported => '支持';

  @override
  String get unsupported => '不支持';

  @override
  String get armed => '已武装';

  @override
  String get disarmed => '已解除武装';

  @override
  String get licenses => '许可证';

  @override
  String get openSourceLicenses => '开源许可证';

  @override
  String get repository => '仓库';

  @override
  String get reportIssue => '报告问题';

  @override
  String get donate => '捐赠';

  @override
  String get starRepo => 'Star 仓库';

  @override
  String get copy => '复制';

  @override
  String get failedToLoad => '加载失败';

  @override
  String get language => '语言';

  @override
  String get systemDefault => '跟随系统';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get englishLanguage => 'English';

  @override
  String get recentPayloadsTitle => '最近的载荷';

  @override
  String get viewAll => '查看全部';

  @override
  String failedToLoadPayloads(String error) {
    return '加载载荷失败：$error';
  }

  @override
  String get recheckDevice => '重新检查设备';

  @override
  String get retryRestoration => '重试恢复';

  @override
  String get details => '详情';

  @override
  String get browseStore => '浏览商店';

  @override
  String get refreshDiagnostics => '刷新诊断';

  @override
  String get usbReadiness => 'USB 就绪状态';

  @override
  String get rootAccess => 'Root 访问权限';

  @override
  String get usbGadgetSupport => 'USB Gadget 支持';

  @override
  String get consoleLiveEvents => '控制台与实时事件';

  @override
  String get recordThisRun => '记录本次运行';

  @override
  String get scriptPauses => '脚本暂停';

  @override
  String get sendCommand => '发送命令';

  @override
  String get presetSaved => '预设已保存';

  @override
  String get noEventsYet => '暂无事件';

  @override
  String get executionHistoryTitle => '执行历史';

  @override
  String get noExecutionHistory => '暂无执行历史';

  @override
  String get runDetails => '运行详情';

  @override
  String get shareThisRun => '分享本次运行';

  @override
  String get logEntry => '日志条目';

  @override
  String get noMetadata => '无元数据';

  @override
  String get clearLogs => '清除日志';

  @override
  String get allLevels => '所有级别';

  @override
  String get draftWithAi => '使用 AI 起草';

  @override
  String get reviewDraft => '检查草稿';

  @override
  String get request => '请求';

  @override
  String get describeScript => '描述脚本应执行的操作';

  @override
  String get draftingOnDevice => '正在此设备上起草…';

  @override
  String get editRequest => '编辑请求';

  @override
  String get replaceScriptOnly => '仅替换脚本';

  @override
  String get tags => '标签';

  @override
  String get discardChanges => '放弃更改？';

  @override
  String get duplicate => '复制';

  @override
  String get payloadActions => '载荷操作';

  @override
  String get builtInReadOnly => '内置脚本 · 只读';

  @override
  String get syntax => '语法';

  @override
  String get setUpAiDrafting => '设置 AI 起草';

  @override
  String get noParameters => '暂无参数';

  @override
  String get internalVariables => '内部变量';

  @override
  String get validationResults => '验证结果';

  @override
  String get selectMultiple => '多选';

  @override
  String get manageSources => '管理来源';

  @override
  String get importFromClipboard => '从剪贴板导入';

  @override
  String get exportAll => '全部导出';

  @override
  String get deleteSelected => '删除所选项';

  @override
  String get collapse => '折叠';

  @override
  String get expandPreview => '展开预览';

  @override
  String get emptyScript => '空脚本';

  @override
  String get choosePayload => '选择载荷';

  @override
  String get searchPayloads => '搜索载荷';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get noMatchingPayloads => '没有匹配的载荷';

  @override
  String get detectingHostOs => '正在检测主机操作系统…';

  @override
  String get detectionUnavailable => '检测不可用';

  @override
  String get commandCopied => '命令已复制到剪贴板';

  @override
  String get requirements => '要求';

  @override
  String get storageLoot => '存储与数据收集';

  @override
  String get refresh => '刷新';

  @override
  String get couldNotReadStorage => '无法读取存储';

  @override
  String get formatStorageImage => '格式化存储映像？';

  @override
  String get createStorageImage => '创建存储映像？';

  @override
  String get clearLoot => '清除数据收集？';

  @override
  String get usbStorageImage => 'USB 存储映像';

  @override
  String get cannotReadImage => '无法读取此映像。';

  @override
  String get formatImage => '格式化映像';

  @override
  String get createImage => '创建映像';

  @override
  String get noImageYet => '暂无映像。';

  @override
  String get folder => '文件夹';

  @override
  String get shareFile => '分享文件';

  @override
  String get loot => '数据收集';

  @override
  String get noLootYet => '暂无数据收集';

  @override
  String get lootEmpty => 'loot.bin 为空。';

  @override
  String get couldNotPreviewLoot => '无法读取 loot.bin 的预览。';

  @override
  String get hex => '十六进制';

  @override
  String get dashboard => '仪表盘';

  @override
  String get payloadsNav => '载荷';

  @override
  String get scheduleNav => '计划任务';

  @override
  String get settingsNav => '设置';
}
