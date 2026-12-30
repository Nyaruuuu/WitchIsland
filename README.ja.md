[简体中文](README.md)　·　[日本語](README.ja.md)

# 魔女岛 · WitchIsland

『魔女岛』は、『魔法少女ノ魔女裁判』を題材に Unity 6 で制作した、非公式の二次創作3Dマップです。

原作に登場する島や建物を立体的に再現しました。島を自由に歩き回り、設備を操作したり、昼と夜を切り替えたり、魔女図鑑を開いたりできます。地下の機械も実際に動かせます。

すぐに遊べる Windows 版と、編集可能な Unity プロジェクト一式を公開しています。自由に探索を楽しんでください。このプロジェクトをもとにした制作や改良も歓迎します。

## ダウンロード　[v1.0.0](https://github.com/hittrechangming-cmyk/WitchIsland/releases/tag/v1.0.0)

| 版 | ダウンロード | 合計 | 内容 |
| --- | --- | ---: | --- |
| **Windows x64** | [ZIP をダウンロード](https://github.com/hittrechangming-cmyk/WitchIsland/releases/download/v1.0.0/WitchIsland-v1.0.0-Windows-x64.zip) | 1.57 GiB | 展開してすぐに遊べる実行版 |
| **Unity 6** | [7z をダウンロード](https://github.com/hittrechangming-cmyk/WitchIsland/releases/download/v1.0.0/WitchIsland-v1.0.0-Unity6.7z) | 1.53 GiB | シーン・アセット・ソースを含む編集用プロジェクト一式 |

[SHA-256 チェックサム](https://github.com/hittrechangming-cmyk/WitchIsland/releases/download/v1.0.0/SHA256SUMS.txt)

## 主な機能

- **一人称視点での探索**　牢屋敷の正門から中庭へ。飛行モードで上空から島を見渡すこともできます。
- **設備の操作**　扉を開け、小窓から中をのぞいたり、部屋の設備を動かしたりできます。ダストシュートを通る移動も可能です。
- **環境の切り替え**　昼夜と湖面の凍結状態を個別に変更できます。一部の部屋では調度品も切り替わります。
- **魔女図鑑**　証拠品、人物、地図、規則、記録、設定の 6 章を収録。地図から各地に直接移動できます。
- **地下の機械**　エレベーターに乗り、保管庫の大扉を開閉し、操作盤から 14 基の処刑台を切り替えられます。

## ゲーム画面

**紹介動画**　[《我用GPT 6.3 astra还原了魔裁地图》](https://b23.tv/l3hYyrM)

<table>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/prison-gate.png"><img src="docs/images/prison-gate.png" alt="牢屋敷の正門" width="100%"></a><br>
      <strong>牢屋敷の正門</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/court-passage.png"><img src="docs/images/court-passage.png" alt="裁判所前通路" width="100%"></a><br>
      <strong>裁判所前通路</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/court.png"><img src="docs/images/court.png" alt="裁判所" width="100%"></a><br>
      <strong>裁判所</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/courtyard.png"><img src="docs/images/courtyard.png" alt="中庭" width="100%"></a><br>
      <strong>中庭</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/flower-field.png"><img src="docs/images/flower-field.png" alt="花畑" width="100%"></a><br>
      <strong>花畑</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/lake.png"><img src="docs/images/lake.png" alt="湖" width="100%"></a><br>
      <strong>湖</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/cell.png"><img src="docs/images/cell.png" alt="監房" width="100%"></a><br>
      <strong>監房</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/infirmary.png"><img src="docs/images/infirmary.png" alt="医務室" width="100%"></a><br>
      <strong>医務室</strong>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <a href="docs/images/control-room.png"><img src="docs/images/control-room.png" alt="操作室" width="100%"></a><br>
      <strong>操作室</strong>
    </td>
    <td align="center" width="50%">
      <a href="docs/images/cold-room.png"><img src="docs/images/cold-room.png" alt="地下冷凍室" width="100%"></a><br>
      <strong>地下冷凍室</strong>
    </td>
  </tr>
</table>

## インストールと操作

Windows 版の ZIP を書き込み可能な場所に展開し、`Windows` フォルダー内の **WitchIsland.exe** をダブルクリックします。データフォルダーと DLL は移動しないでください。Unity のインストールは不要です。ゲーム内の表示は簡体字中国語です。

| 操作 | キーと使い方 |
| --- | --- |
| 移動・視点操作 | WASD で移動、マウスで視点を操作します。Shift を押しながら移動すると加速します。深い水に入ると自動で泳ぎ、スペースで浮上します。 |
| 扉・設備 | 対象に近づき、視線を向けて E。通常の扉にはアイコンが出ません。木のうろや保管庫の小窓をのぞいた後は E または S で戻ります。 |
| 飛行 | F で飛行の開始・終了、スペースで上昇、Ctrl または C で下降します。 |
| 環境・部屋の変更 | N で昼と夜、I で湖面の凍結と解凍を切り替えます。一部の部屋では M で調度品や南京錠の状態が変わります。 |
| ダストシュート | E でふたを開け、飛行中に上側の入口へ近づいて R で入ります。焼却炉側では R でシャワールームへ、T でノアのアトリエへ進めます。中では W、S で前後に移動します。 |
| 操作室の操作盤 | E で操作を開始し、小さなボタンで処刑台を選び、右側のひと回り大きなボタンで確定します。Esc で操作を終了します。 |
| 魔女図鑑 | Tab で開閉し、左端のしおりをクリックして章を選びます。Q で前のページ、E で次のページへ。図鑑を開くと探索が一時停止し、閉じると再開します。 |

魔女図鑑の「地图」（地図）には 6 枚のマップと 33 か所の移動先があります。地名を選んで確定すると、その場所に移動できます。「设置」（設定）の 1 ページ目では画面・操作・音量を調整できます。2 ページ目では保管庫の大扉と処刑台を遠隔操作でき、図鑑を閉じると指示が実行されます。公開版では証拠品と人物の初期データは空です。「规定」（規則）と「记录」（記録）は左ページの見出しだけを残し、右ページは白紙にしています。

**動作確認に使用した環境（参考）**　Windows 10 Pro 22H2（64 ビット） · AMD Ryzen 5 5600H · メモリ 16 GB · NVIDIA GeForce RTX 3060 Laptop GPU · Direct3D 11 · 2560 × 1440

## Unity での編集とビルド

プロジェクト一式を 7-Zip で展開し、Unity Hub に `Unity6` フォルダーを追加し、**6000.0.67f1** で開きます。初回のインポート後、**Witch Island → Open island** からメインシーンを開けます。Windows x64 IL2CPP 版のビルドには、対応するビルドモジュール、C++ ツールチェーン、Windows SDK が必要です。

[ソースディレクトリ](Source/)でスクリプト、シェーダー、生成ツールを閲覧できます。シーンやアセットを含むプロジェクトは上記のリンクから入手してください。Git LFS は不要です。GitHub が自動生成する Source code アーカイブには一部のファイルしか含まれません。[編集・図鑑の拡張・ビルド手順](docs/Development.ja.md)もご覧ください。

## ライセンスとクレジット

**作者　芝士阿喵喵**　·　AI利用（制作の一部に生成 AI を使用しています）

- プログラムコードは [MIT License](LICENSES/MIT.txt) で提供し、商用利用、改変、再配布を認めます。
- マップとアート素材は [CC BY-NC 4.0](LICENSES/CC-BY-NC-4.0.txt) です。クレジットを表示すれば非営利目的で利用、改変、再配布できます。作者は、動画、ライブ配信、アニメーションなどの収益化も別途認めます。商用ゲームや有料マップなど、その他の営利利用には別途許諾が必要です。

以上は作者が許諾できる部分に限ります。原作および第三者の権利は各権利者に帰属します。[ライセンスの詳細](LICENSE.md)、[第三者の権利表示](THIRD_PARTY.md)、[原作の配信・二次創作ガイドライン](https://manosaba.com/guidelines)をご確認ください。
