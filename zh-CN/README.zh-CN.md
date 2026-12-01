# DLSS Unlocked 中文说明（NR-v0.9.97）

> 本目录是 [ShyVortex/dlss-unlocked](https://github.com/ShyVortex/dlss-unlocked) 的简体中文补充包。
> 只增加中文文档、中文配置说明和一键安装脚本，**不改动任何 DLL、不修改上游代码**。

## 这是什么

DLSS Unlocked 是把 **OptiScaler**（v0.9.97）+ **DLSS 神经渲染（NR）** + **多帧生成（MFG）解锁** 打包在一起的一键包。

| 你的显卡 | 默认状态 |
|---|---|
| RTX 50（Blackwell） | 原生支持，不需要解锁 |
| RTX 40（Ada） | 默认开，**最高 6X**（走 RTX 40 MFG 解锁） |
| RTX 20/30（Turing/Ampere） | 默认开，靠 `dlssg_sm86` 原生 MFG |
| AMD / Intel | 走 FSR / XeSS 路径，不支持 DLSS |

## 安装（Windows，一键）

```powershell
# 在游戏 exe 所在目录安装（会自动备份已有的 dxgi.dll）
powershell -ExecutionPolicy Bypass -File .\install-zh.ps1 -GameDir "D:\Games\XXX\bin\x64"
```

## 安装（手动）

把下面这些**复制到游戏主 exe 所在目录**（注意不是安装根目录）：

```
dxgi.dll
OptiScaler.ini
nvngx.dll_dlssnr.dll
nvngx_dlssnr.dll
OptiScaler\          整个文件夹
REPatch\             可选，仅 Capcom / RE Engine 游戏
Licenses\            许可证
```

常见位置示例：

```
Cyberpunk 2077\bin\x64\
<游戏>\Binaries\Win64\        (虚幻引擎)
<游戏>\<游戏名>\Binaries\Win64\
```

## 游戏里怎么用

1. 启动游戏
2. 按 **Insert**（部分游戏是 **Home**）呼出 OptiScaler 菜单
3. `Upscalers` 里选 `dlss`（或 `auto`）
4. `FrameGen` 里把 `Enabled` 打开，`FG Output` 选 `dlssg`（游戏有 DLSS-G）或 `fsrfg`
5. 改完点 **Save Settings**，多数项目需要**重启游戏**才生效

## 常见问题

| 现象 | 处理 |
|---|---|
| 游戏闪退 / 黑屏 | 删掉 `dxgi.dll` 即可还原；或改成 `version.dll`（若装了 ReShade） |
| 和 ReShade 冲突 | ReShade 用 `dxgi.dll`，本工具改名 `version.dll`；反之亦然 |
| 反作弊游戏 | **不要用**（EAC / BattlEye / Vanguard 会判为篡改） |
| 菜单呼不出 | 试 `Insert` / `Home` / `End`；或在 `OptiScaler.ini` 的 `[Hotkeys]` 改 |
| 帧生成没效果 | 游戏必须已启用 DLSS-G 或 FSR3-FG 管线；纯 DLSS2 游戏只能靠 `dlssg-to-fsr3` |
| 4K 下掉帧 | MFG 倍数降到 2X/3X；Ada 没有 flip metering，3X 以上节奏不稳 |

## 卸载

删掉安装时新增的文件即可（`dxgi.dll`、`OptiScaler.ini`、两个 `nvngx*` DLL、`OptiScaler\`、`REPatch\`）。
`install-zh.ps1` 会在安装前把原有 `dxgi.dll` 备份成 `dxgi.dll.bak-<时间戳>`，恢复即可。

## 法律与来源

- 本包不含任何游戏文件，也不含 NVIDIA 的 Streamline 商业组件之外的私货；各组件许可证见 `Licenses\`
- 上游作者声明：**没有官网、没有官方管理器**，只认 GitHub / Discord / Nitec 的 NexusMods
- 本中文包仅为文档与脚本，遵循上游仓库的许可证
