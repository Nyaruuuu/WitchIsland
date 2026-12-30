[简体中文](Development.md) · [日本語](Development.ja.md)

# 编辑与构建 WitchIsland

从 [v1.0.0 发布页](https://github.com/hittrechangming-cmyk/WitchIsland/releases/tag/v1.0.0) 下载完整 **Unity6** 工程。若文件名以 `.001`、`.002` 等结尾，把所有分卷放在同一目录，只解压 `.001`。选择较短的可写路径，解压后应看到 `Unity6/Assets` 和 `Unity6/ProjectSettings`。

仓库 `Source/` 沿用完整工程的相对路径，收录脚本、着色器、原生插件源码、生成器、对应的 Unity 元文件和包清单，方便查阅差异。GitHub 自动生成的 Source code 压缩包与此目录一样，不含运行所需的大型资源。完整工程已包含实际资源，无需 Git LFS。

## 开始编辑

1. 在 Windows x64 上安装 Unity **6000.0.67f1**，勾选 **Windows Build Support (IL2CPP)**。构建还需 Visual Studio 2022 或 Build Tools 的「使用 C++ 的桌面开发」工作负载、MSVC x64 和 Windows SDK。
2. 在 Unity Hub 中添加解压后的 `Unity6` 目录。首次导入需要访问 Unity 包源或使用相应的本地包缓存。请保留 `Packages/manifest.json` 和 `Packages/packages-lock.json`。本版使用内置渲染管线和 Direct3D 11。
3. 通过菜单 **Witch Island → Open island** 打开主场景，或打开 `Assets/WitchIsland/Scenes/Windows.unity`。直接播放可以探索岛屿。从同目录的 `Arrival.unity` 播放可检查加载过程。Unity 启动标志请在独立版中确认。
4. 退出播放后检查改动。保留资源对应的 `.meta` 和 GUID，避免把运行时装配的门、电梯或机械副本保存回场景。提交前检查材质有无仅由预览产生的状态变化。

## 工程布局

| 路径（相对 Unity6） | 内容 |
| --- | --- |
| `Assets/WitchIsland/Scenes`、`Assets/WitchIsland/Core` | 场景、网格导入和构建入口 |
| `Assets/WitchIsland/Windows/Runtime` | 第一人称控制器、交互、图鉴、用户设置及加载画面 |
| `Assets/WitchIsland/Machinery`、`Assets/WitchIsland/Audio` | 机械调度及音效 |
| `Assets/WitchIsland/Art`、`Assets/WitchIsland/Nature`、`Assets/WitchIsland/Optics` | 场景美术、植被及渲染 |
| `Inputs/`、`Tools/` | 生成用数据、维护脚本、原生插件及第三方许可 |
| `Packages/`、`ProjectSettings/` | Unity 依赖和工程设置 |

### 扩展图鉴

- 添加人物时，参考 `Inputs/Folio/Profile.template.json` 填写 `Inputs/Folio/Profiles.json` 中的数组。使用唯一 `id`，设置 `title`、`body` 和可选的 `portrait`、`colour`。肖像路径相对于 `Assets/WitchIsland/Windows/Resources/Folio`，省略扩展名。运行 `python -IB Tools/Folio/Catalogue.py --write` 更新人物，再去掉 `--write` 校验。
- 同目录 `Catalogue.json` 的 `rules` 和 `notes` 分别保留 5 个规定标题和 7 个记录标题。空的 `body` 让右页留白。可直接编辑自有正文，长文自动续页。编辑人物不会重置这两个数组。
- 图鉴初始化后，可以用 `IslandFolioShelf.PutProfile`、`PutEvidence` 和 `PutRecord` 在本次会话内替换或追加条目。每类条目按稳定 ID 区分。

## 构建 Windows x64

关闭此工程的 Unity 编辑器，在工程根目录以 PowerShell 7.2 或更高版本执行下列命令。建议先使用新的输出目录。

```powershell
pwsh -NoProfile -File ./Tools/Build/Build-Windows.ps1 -OutputRoot ../Dist
```

脚本查找 `UNITY_EDITOR` 或常用安装位置。必要时用 `-Editor` 传入 Unity.exe 的完整路径。成功后运行 `../Dist/Windows/WitchIsland.exe`，构建摘要见 `Logs/BuildSummary.txt`。默认构建不需要 Python、Unity CLI 或 Pipeline。重新生成特定资源时可选用 Python 3.11 及以上版本、Pillow 或 NumPy。详见完整工程根目录的《开发与构建说明》。

二次发布前请检查[授权范围](../LICENSE.md)和[第三方声明](../THIRD_PARTY.md)，保留非官方作品标注。
