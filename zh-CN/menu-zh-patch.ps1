# 把 OptiScaler 菜单里的“纯显示标签”替换成中文，再重编。
# 只替换多词/描述型标签，跳过枚举值（Off/AUTO/DEFAULT/DLSS/FSR/D3D11…），避免破坏配置解析。
$ErrorActionPreference = 'Stop'
$f = 'D:\GTA6-Port\OptiScaler\OptiScaler\menu\menu_common.cpp'
$raw = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)

# 英 -> 中（显示标签）
$map = [ordered]@{
  'Frame Generation' = '帧生成'
  'Frame Gen' = '帧生成'
  'OptiFG Settings' = 'OptiFG 设置'
  'FSR FG Settings' = 'FSR 帧生成设置'
  'FSR Common Settings' = 'FSR 通用设置'
  'DLSSG Settings' = 'DLSSG 设置'
  'Upscaling' = '超分'
  'Upscaler Inputs' = '超分输入'
  'Output Scaling' = '输出缩放'
  'Output' = '输出'
  'Input' = '输入'
  'FG Input' = '帧生成输入'
  'FG Output' = '帧生成输出'
  'Mipmap Bias' = 'Mipmap 偏移'
  'Anisotropic Filtering' = '各向异性过滤'
  'V-Sync Settings' = '垂直同步设置'
  'FPS Overlay' = 'FPS 叠加显示'
  'Override Preset' = '覆盖预设'
  'Quality Preset' = '质量预设'
  'Perf Preset' = '性能预设'
  'UltraQ Preset' = '超级质量预设'
  'UltraP Preset' = '超级性能预设'
  'Ultra Performance' = '超级性能'
  'Ultra Quality' = '超级质量'
  'Performance' = '性能'
  'Quality' = '质量'
  'Balanced' = '均衡'
  'Sharpness' = '锐度'
  'Sharpening map' = '锐化映射'
  'Corner Rounding' = '圆角处理'
  'Enable Watermark' = '显示水印'
  'Disable Overlays' = '禁用叠加层'
  'Debug View' = '调试视图'
  'Debug' = '调试'
  'Keybinds' = '按键绑定'
  'Logging' = '日志'
  'Textures' = '贴图'
  'Quirks' = '兼容性修正'
  'Quirks / ASI' = '兼容性修正 / ASI'
  'Compatibility' = '兼容性'
  'Custom Tab' = '自定义标签页'
  'Init Flags' = '初始化标志'
  'DXGI Spoofing' = 'DXGI 伪装'
  'Display Res. MV' = '显示分辨率运动矢量'
  'Depth Bias' = '深度偏移'
  'Depth Inverted' = '深度反转'
  'Depth Scale' = '深度缩放'
  'Depth' = '深度'
  'Shadow' = '阴影'
  'Shaders' = '着色器'
  'Hooks' = '钩子'
  'Framerate' = '帧率'
  'Latency' = '延迟'
  'Motion' = '运动'
  'Startup' = '启动时'
  'Status' = '状态'
  'System' = '系统'
  'Menu' = '菜单'
  'Close' = '关闭'
  'Custom' = '自定义'
  'Detected' = '已检测'
  'Enable' = '启用'
  'Show static elements' = '显示静态元素'
  'Per shader GPU times' = '逐着色器 GPU 耗时'
  'DMFG FPS Target' = 'DMFG 目标帧率'
  'Unsupported API' = '不支持的 API'
  'Find the inputs by pattern matching' = '按模式匹配查找输入'
  'Press apply after enable/disable' = '启用/禁用后请按“应用”'
  'Current Preset: Default' = '当前预设：默认'
  'FSR Anti-Lag 2.0' = 'FSR Anti-Lag 2.0'
  'Magnifier' = '放大镜'
  'Enabler' = '启用器'
  'spoofing' = '伪装'
  'advanced' = '高级'
}

$patched = 0; $skipped = @()
foreach ($k in $map.Keys) {
    $needle = '"' + $k + '"'
    $repl = '"' + $map[$k] + '"'
    if ($raw.Contains($needle)) {
        $before = ([regex]::Matches($raw, [regex]::Escape($needle))).Count
        $raw = $raw.Replace($needle, $repl)
        $patched++
    } else { $skipped += $k }
}

[System.IO.File]::WriteAllText($f, $raw, (New-Object System.Text.UTF8Encoding($false)))
"替换标签: {0}/{1}" -f $patched, $map.Count
if ($skipped.Count) { "未命中: " + ($skipped -join ', ') }
