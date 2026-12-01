# 中文菜单构建说明（OptiScaler DLL）

菜单文字硬编码在 OptiScaler 源码里（`OptiScaler/menu/menu_common.cpp`），没有 i18n 机制。
所以中文菜单需要：**替换标签字面量 → 加 `/utf-8` → 重编 DLL**。

## 已验证可行的环境

```
Visual Studio Build Tools 2022（MSVC 14.44，v143 工具集）
Windows SDK 10.0.26100
MSBuild: C:\BuildTools\MSBuild\Current\Bin\amd64\MSBuild.exe
```

## 步骤

```powershell
git clone --recursive https://github.com/optiscaler/OptiScaler.git
cd OptiScaler
git submodule update --init --recursive      # 9 个子模块，缺了会报 spdlog/spdlog.h

# 1) 打中文标签补丁（只替换显示标签，跳过枚举值，避免破坏配置解析）
powershell -ExecutionPolicy Bypass -File .\menu-zh-patch.ps1

# 2) 给 vcxproj 的所有配置加 /utf-8（关键：否则 GBK 双字节 0x5C 会吞掉引号）
#    在 <AdditionalOptions>/w34996 %(AdditionalOptions)</AdditionalOptions> 里加 /utf-8

# 3) 构建
& "C:\BuildTools\MSBuild\Current\Bin\amd64\MSBuild.exe" OptiScaler.sln `
    /p:Configuration=Release /p:Platform=x64 /m /v:minimal
```

产物：`x64\Release\a\OptiScaler.dll`（约 27.1 MB），改名成 `dxgi.dll` 放进游戏目录即可。

## 当前状态

- 已替换 **74 条核心显示标签**（帧生成、超分、锐度、质量/均衡/性能、按键绑定、日志、调试视图、兼容性修正……）
- 验证方式：在 DLL 里检索 UTF-8 中文串，命中即说明已编进去
- 原版 DLL 保留为 `dxgi-原版.dll`；中文版为 `dxgi-中文.dll`
- 上游每次更新后需要重新跑一遍补丁（标签会变）
