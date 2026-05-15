# PowerShell Configs

個人 PowerShell 設定，包含自訂提示符與大量 oh-my-zsh 相容的 Git 別名。

## 檔案結構

| 檔案                               | 說明                                     |
| ---------------------------------- | ---------------------------------------- |
| `Microsoft.PowerShell_profile.ps1` | 主要 profile，自動載入其他兩個設定檔     |
| `git-aliases.ps1`                  | oh-my-zsh git plugin 相容的 Git 別名集合 |
| `prompt.ps1`                       | 自訂提示符，顯示路徑與 Git 狀態          |

---

## 功能說明

### 自訂提示符 (`prompt.ps1`)

提示符顯示三個資訊：

1. **目前路徑**（Cyan）：家目錄自動縮短為 `~`
2. **Git 分支與狀態**（若在 Git repo 內）
3. **`>`** 符號（Magenta）

Git 狀態顏色與指示符：

| 指示符 | 顏色     | 說明                        |
| ------ | -------- | --------------------------- |
| _(無)_ | Green    | 乾淨，無未提交變更          |
| `[+]`  | Green    | 有已暫存（staged）的變更    |
| `[!]`  | Yellow   | 有未暫存（modified）的變更  |
| `[+-]` | Yellow   | 同時有已暫存與未暫存的變更  |
| `[?]`  | DarkCyan | 有未追蹤（untracked）的檔案 |
| `[x]`  | Red      | 有合併衝突（conflict）      |

範例：

```
~/projects/my-repo git:(main) [!] >
```

---

### Git 別名 (`git-aliases.ps1`)

與 oh-my-zsh git plugin 行為一致，以下列出常用別名：

#### 常用操作

| 別名   | Git 指令                               | 說明           |
| ------ | -------------------------------------- | -------------- |
| `g`    | `git`                                  | git 縮寫       |
| `gst`  | `git status`                           | 查看狀態       |
| `gss`  | `git status --short`                   | 簡短狀態       |
| `gd`   | `git diff`                             | 查看差異       |
| `gds`  | `git diff --staged`                    | 查看暫存差異   |
| `glo`  | `git log --oneline --decorate`         | 單行 log       |
| `glog` | `git log --oneline --decorate --graph` | 圖形化 log     |
| `glol` | `git log --graph --pretty=...`         | 彩色圖形化 log |

#### 暫存 (Add)

| 別名   | Git 指令          |
| ------ | ----------------- |
| `ga`   | `git add`         |
| `gaa`  | `git add --all`   |
| `gapa` | `git add --patch` |

#### 提交 (Commit)

| 別名    | Git 指令                             |
| ------- | ------------------------------------ |
| `gc`    | `git commit --verbose`               |
| `gcmsg` | `git commit --message`               |
| `gcam`  | `git commit --all --message`         |
| `gc!`   | `git commit --verbose --amend`       |
| `gcan!` | `git commit --all --no-edit --amend` |

#### 分支 (Branch)

| 別名   | Git 指令                        |
| ------ | ------------------------------- |
| `gb`   | `git branch`                    |
| `gba`  | `git branch --all`              |
| `gbd`  | `git branch --delete`           |
| `gcb`  | `git checkout -b`               |
| `gcm`  | `git checkout <main-branch>`    |
| `gcd`  | `git checkout <develop-branch>` |
| `gsw`  | `git switch`                    |
| `gswc` | `git switch --create`           |
| `gswm` | `git switch <main-branch>`      |
| `gswd` | `git switch <develop-branch>`   |

#### 推送與拉取 (Push / Pull)

| 別名     | Git 指令                                          |
| -------- | ------------------------------------------------- |
| `gp`     | `git push`                                        |
| `gpf`    | `git push --force-with-lease`                     |
| `gpf!`   | `git push --force`                                |
| `ggpush` | `git push origin <current-branch>`                |
| `gpsup`  | `git push --set-upstream origin <current-branch>` |
| `gl`     | `git pull`                                        |
| `ggl`    | `git pull origin <current-branch>`                |
| `ggpull` | `git pull origin <current-branch>`                |
| `gpr`    | `git pull --rebase`                               |

#### Rebase

| 別名   | Git 指令                   |
| ------ | -------------------------- |
| `grb`  | `git rebase`               |
| `grbi` | `git rebase --interactive` |
| `grbc` | `git rebase --continue`    |
| `grba` | `git rebase --abort`       |
| `grbm` | `git rebase <main-branch>` |

#### Stash

| 別名   | Git 指令                             |
| ------ | ------------------------------------ |
| `gsta` | `git stash push`                     |
| `gstu` | `git stash push --include-untracked` |
| `gstp` | `git stash pop`                      |
| `gstl` | `git stash list`                     |
| `gstd` | `git stash drop`                     |

#### 其他實用功能

| 別名        | 說明                                              |
| ----------- | ------------------------------------------------- |
| `grt`       | 切換到 Git repo 根目錄                            |
| `gwip`      | 建立 WIP commit（`--wip-- [skip ci]`）            |
| `gunwip`    | 撤銷最後一個 WIP commit                           |
| `gpristine` | `git reset --hard` + `git clean -dfx`（完全還原） |
| `gwipe`     | `git reset --hard` + `git clean -df`              |
| `gbda`      | 刪除所有已合併進 main 的本地分支                  |
| `gbgd`      | 刪除遠端已刪除的本地追蹤分支（gone，`-d`）        |
| `gbgD`      | 同上，強制刪除（`-D`）                            |
| `gccd`      | Clone 並自動 `cd` 進入資料夾                      |
| `grename`   | 重新命名分支並同步到遠端                          |

---

## Quick Start

### 1. 複製設定檔

```powershell
git clone <repo-url> ~/powershell_configs
```

### 2. 連結至 PowerShell Profile

開啟 PowerShell，執行以下指令將本設定載入至你的 profile：

```powershell
# 查看目前 profile 路徑
$PROFILE

# 在現有 profile 末尾加入 dot-source（若 profile 不存在會自動建立）
Add-Content -Path $PROFILE -Value ". `"$HOME\powershell_configs\Microsoft.PowerShell_profile.ps1`""
```

或者直接將整個 `Microsoft.PowerShell_profile.ps1` 的內容貼入 `$PROFILE`。

### 3. 重新載入 Profile

```powershell
. $PROFILE
```

### 4. 確認生效

在任何 Git repo 中開啟 PowerShell，提示符應顯示分支名稱與狀態：

```
~/projects/my-repo git:(main) >
```

執行 Git 別名測試：

```powershell
gst     # git status
glo     # git log --oneline --decorate
```

---

## 需求

- Windows PowerShell 5.1 或 PowerShell 7+
- Git（需在 `PATH` 中）
