[简体中文](Development.md) · [日本語](Development.ja.md)

# WitchIsland の編集とビルド

[v1.0.0 のリリースページ](https://github.com/hittrechangming-cmyk/WitchIsland/releases/tag/v1.0.0) から **Unity6** プロジェクト一式をダウンロードします。ファイル名が `.001`、`.002` などで終わる場合は、全ファイルを同じフォルダーに置き、`.001` から一度だけ展開します。書き込み可能でパスが短い場所を選び、展開後に `Unity6/Assets` と `Unity6/ProjectSettings` があることを確認してください。

リポジトリの `Source/` には、差分を確認しやすいようにプロジェクト内の相対パスを保って、スクリプト、シェーダー、ネイティブプラグインのソース、生成ツール、関連するメタファイル、パッケージ定義を収録しています。GitHub が自動生成する Source code アーカイブにも、動作に必要な大容量のアセットは含まれません。リリースのプロジェクト一式には実ファイルが含まれるため、Git LFS は不要です。

## エディターで開く

1. Windows x64 に Unity **6000.0.67f1** と **Windows Build Support (IL2CPP)** をインストールします。ビルドには Visual Studio 2022 または Build Tools の「C++ によるデスクトップ開発」、MSVC x64、Windows SDK も必要です。
2. Unity Hub で展開した `Unity6` フォルダーを追加します。初回のインポートには Unity のパッケージレジストリへの接続、または対応するバージョンのキャッシュが必要です。`Packages/manifest.json` と `Packages/packages-lock.json` は残してください。本作はビルトインレンダーパイプラインと Direct3D 11 を使用します。
3. メニューの **Witch Island → Open island** または `Assets/WitchIsland/Scenes/Windows.unity` からメインシーンを開き、再生すると島を探索できます。ロード処理の確認には同じフォルダーの `Arrival.unity` を使います。Unity の起動ロゴはビルド後の実行ファイルで確認してください。
4. 再生終了後に変更点を確認します。アセットに対応する `.meta` と GUID を維持し、実行時に組み立てられるドア、エレベーター、機械の複製をシーンに保存しないようにします。コミット前にプレビュー時の状態がマテリアルに残っていないか確認してください。

## ディレクトリ構成

| パス（Unity6 からの相対パス） | 内容 |
| --- | --- |
| `Assets/WitchIsland/Scenes`、`Assets/WitchIsland/Core` | シーン、メッシュのインポート、ビルド処理 |
| `Assets/WitchIsland/Windows/Runtime` | 一人称操作、インタラクション、図鑑、ユーザー設定、ロード画面 |
| `Assets/WitchIsland/Machinery`、`Assets/WitchIsland/Audio` | 機械の制御と効果音 |
| `Assets/WitchIsland/Art`、`Assets/WitchIsland/Nature`、`Assets/WitchIsland/Optics` | 背景美術、植生、レンダリング |
| `Inputs/`、`Tools/` | 生成用データ、保守ツール、ネイティブプラグイン、第三者のライセンス |
| `Packages/`、`ProjectSettings/` | Unity の依存関係とプロジェクト設定 |

### 魔女図鑑の拡張

- 人物を追加するには `Inputs/Folio/Profile.template.json` を参考に、`Inputs/Folio/Profiles.json` の配列に項目を追加します。固有の `id`、`title`、`body` と、必要に応じて `portrait`、`colour` を指定します。肖像のパスは `Assets/WitchIsland/Windows/Resources/Folio` からの相対パスで、拡張子は省略します。`python -IB Tools/Folio/Catalogue.py --write` で人物欄を更新し、`--write` を外して検証できます。
- 同フォルダーの `Catalogue.json` には、`rules` に規則の見出しが 5 件、`notes` に記録の見出しが 7 件あります。`body` が空文字列なら右ページは白紙です。独自の本文を入力すると、長さに応じて自動で改ページされます。人物欄を更新してもこの二つの配列は維持されます。
- 図鑑の初期化後は `IslandFolioShelf.PutProfile`、`PutEvidence`、`PutRecord` で実行中に項目を更新できます。種類ごとに同じ ID なら置き換え、新しい ID なら末尾に追加します。変更はそのセッション内でのみ有効です。

## Windows x64 向けのビルド

このプロジェクトを開いている Unity エディターを閉じ、プロジェクト直下で PowerShell 7.2 以降から次のコマンドを実行します。初回は新しい出力先を選ぶと安心です。

```powershell
pwsh -NoProfile -File ./Tools/Build/Build-Windows.ps1 -OutputRoot ../Dist
```

スクリプトは `UNITY_EDITOR` または標準のインストール先からエディターを検索します。必要に応じて `-Editor` で Unity.exe のフルパスを指定してください。成功したら `../Dist/Windows/WitchIsland.exe` を起動します。結果は `Logs/BuildSummary.txt` で確認できます。通常のビルドに Python、Unity CLI、Pipeline は不要です。一部の素材を再生成する場合のみ Python 3.11 以降や Pillow、NumPy を使用します。詳細はプロジェクト直下の中国語資料「开发与构建说明.md」に記載しています。

再配布の前に[ライセンス](../LICENSE.md)と[第三者の権利表示](../THIRD_PARTY.md)を確認し、非公式作品である旨の表示を残してください。
