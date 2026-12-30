[简体中文](README.md)　·　[日本語](README.ja.md)

# 魔女岛 · WitchIsland

《魔女岛》是基于《魔法少女的魔女审判》制作的非官方同人三维地图项目，采用 Unity 6 开发。

项目以原作中的岛屿及建筑场景为基础，构建了可自由探索的三维环境，并加入场景交互、昼夜切换、魔女图鉴及机械装置等功能。

本项目提供 Windows 独立游玩版与完整的 Unity 工程，供玩家自由探索，也欢迎社区创作者在此基础上进行二次开发。

## 下载　[v1.0.0](https://github.com/hittrechangming-cmyk/WitchIsland/releases/tag/v1.0.0)

| 版本 | 下载 | 总大小 | 内容 |
| --- | --- | ---: | --- |
| **Windows x64** | [下载 ZIP](https://github.com/hittrechangming-cmyk/WitchIsland/releases/download/v1.0.0/WitchIsland-v1.0.0-Windows-x64.zip) | 1.57 GiB | 解压即可游玩 |
| **Unity 6** | [下载 7z](https://github.com/hittrechangming-cmyk/WitchIsland/releases/download/v1.0.0/WitchIsland-v1.0.0-Unity6.7z) | 1.53 GiB | 含场景、资源和源码的完整可编辑工程 |

[SHA-256 校验清单](https://github.com/hittrechangming-cmyk/WitchIsland/releases/download/v1.0.0/SHA256SUMS.txt)

## 主要功能

- **第一人称探索**　从监牢正门出发，穿过中庭，或开启飞行模式俯瞰全岛。
- **场景交互**　开门、观察小窗、使用房间设备，沿垃圾滑槽往返不同区域。
- **环境切换**　独立切换昼夜和湖面结冰状态，查看特定房间的不同陈设。
- **魔女图鉴**　翻阅证物、人物、地图、规定、记录和设置六个章节，使用地图快速传送。
- **地下机械**　乘坐电梯，控制保管库大门，通过操作室的实体控制面板调度 14 座处刑台。

## 实机场景展示

**展示视频**　[《我用GPT 6.3 astra还原了魔裁地图》](https://b23.tv/l3hYyrM)

<table>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/prison-gate.png"><img src="docs/images/prison-gate.png" alt="监牢正门" width="100%"></a><br>
      <strong>监牢正门</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/court-passage.png"><img src="docs/images/court-passage.png" alt="审判庭走廊" width="100%"></a><br>
      <strong>审判庭走廊</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/court.png"><img src="docs/images/court.png" alt="审判庭" width="100%"></a><br>
      <strong>审判庭</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/courtyard.png"><img src="docs/images/courtyard.png" alt="中庭" width="100%"></a><br>
      <strong>中庭</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/flower-field.png"><img src="docs/images/flower-field.png" alt="花田" width="100%"></a><br>
      <strong>花田</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/lake.png"><img src="docs/images/lake.png" alt="湖泊" width="100%"></a><br>
      <strong>湖泊</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/cell.png"><img src="docs/images/cell.png" alt="牢房" width="100%"></a><br>
      <strong>牢房</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/infirmary.png"><img src="docs/images/infirmary.png" alt="医务室" width="100%"></a><br>
      <strong>医务室</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/control-room.png"><img src="docs/images/control-room.png" alt="操作室" width="100%"></a><br>
      <strong>操作室</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/cold-room.png"><img src="docs/images/cold-room.png" alt="冷冻库" width="100%"></a><br>
      <strong>冷冻库</strong>
    </td>
  </tr>
</table>

## 安装与操作

将 Windows 版 ZIP 完整解压到可写目录。打开 `Windows` 文件夹，双击 **WitchIsland.exe**。保留同目录的数据文件和 DLL，无需安装 Unity。游戏界面为简体中文。

| 操作 | 按键与用法 |
| --- | --- |
| 移动与观察 | WASD 移动，鼠标转动视角，按住 Shift 加速。进入深水自动游泳，空格上浮。 |
| 门和设备 | 靠近并对准目标按 E。普通门没有图标。观察树洞或保管库小窗时，按 E 或 S 返回。 |
| 飞行 | F 进入或退出，空格上升，Ctrl 或 C 下降。 |
| 环境和房间 | N 切换昼夜，I 切换湖面结冰，M 切换特定房间的陈设或挂锁状态。 |
| 垃圾滑槽 | E 开盖。飞到上端入口附近按 R 进入。焚烧炉侧按 R 前往淋浴房，按 T 前往画室。管内用 W、S 前后移动。 |
| 操作室面板 | E 进入，点击小方键选择处刑台，再点右侧较大的按钮确认。Esc 离开面板。 |
| 魔女图鉴 | Tab 开合，点击左侧书签切换章节，Q、E 前后翻页。阅读时暂停探索，合书后继续。 |

图鉴的「地图」收录 6 张地图和 33 个传送地点。点选地名并确认即可前往。「设置」第一页可调整画面、操作和声音，第二页可遥控保管库大门和处刑台，合书后执行。公开版的证物和人物章节初始为空，规定和记录保留左页标题，右页留白。

**实测设备**　Windows 10 专业版 22H2（64 位） · AMD Ryzen 5 5600H · 16 GB 内存 · NVIDIA GeForce RTX 3060 Laptop GPU · Direct3D 11 · 2560 × 1440，仅供参考。

## Unity 工程与二次开发

用 7-Zip 解压完整工程，在 Unity Hub 中添加 `Unity6` 目录，使用 **6000.0.67f1** 打开。首次导入完成后，从 **Witch Island → Open island** 进入主场景。构建 Windows x64 IL2CPP 版需安装相应平台模块、C++ 工具链和 Windows SDK。

[源码目录](Source/)便于查阅脚本、着色器和生成工具。完整场景与资源请从上方下载，无需 Git LFS。GitHub 自动生成的 Source code 压缩包不含完整工程。详见[编辑、扩展图鉴与构建说明](docs/Development.md)。

## 授权与署名

**作者　芝士阿喵喵**　·　制作使用了生成式 AI 辅助（AI利用）

- 程序代码采用 [MIT License](LICENSES/MIT.txt)，允许商业使用、修改及再发布。
- 地图及美术资产采用 [CC BY-NC 4.0](LICENSES/CC-BY-NC-4.0.txt)，署名后可非商业使用、修改和再发布。作者另行允许视频、直播、动画等内容的创作收益。商业游戏、付费地图等其他商业用途需另行授权。

以上仅涵盖作者有权许可的部分。原作与第三方权利独立保留。请参阅[详细授权说明](LICENSE.md)、[第三方声明](THIRD_PARTY.md)及[原作二次创作指引](https://manosaba.com/guidelines)。
