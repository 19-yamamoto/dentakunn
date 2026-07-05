# Development Flow

このリポジトリでは、featureブランチ作成、コミット、push、PR作成、必要ならマージまでを `scripts/ship-feature.ps1` でまとめて実行できます。

## 前提

- Git が使えること
- GitHub CLI (`gh`) が使えること
- `gh auth login` でGitHubにログイン済みであること

## 基本の使い方

変更を加えたあと、リポジトリのルートで次を実行します。

```powershell
.\scripts\ship-feature.ps1 `
  -Branch "feature/your-change" `
  -Message "Add your change" `
  -Title "Add your change" `
  -Body "Summary of the change"
```

このコマンドは次を行います。

1. 指定したfeatureブランチへ切り替えます。存在しない場合は `origin/main` から作成します。
2. 変更があれば `git add --all` と `git commit` を実行します。
3. featureブランチをpushします。
4. `main` 向けのPRを作成します。既にPRがある場合は再作成しません。

## PR作成後にそのままマージする

```powershell
.\scripts\ship-feature.ps1 `
  -Branch "feature/your-change" `
  -Message "Add your change" `
  -Title "Add your change" `
  -Body "Summary of the change" `
  -Merge `
  -DeleteBranch
```

`-Merge` を付けるとPRをmerge commitでマージします。`-DeleteBranch` を付けると、マージ後にリモートブランチも削除します。
