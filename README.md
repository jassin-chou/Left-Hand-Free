# 左手解放器 Left-Hand Liberator

> 左手解放器：螢幕上浮著 Ctrl+C / Ctrl+V / 空白鍵按鈕，用滑鼠就能複製、貼上、按空白，免安裝。
> Left-Hand Liberator: floating Ctrl+C / Ctrl+V / Space buttons for Windows. Copy, paste and press Space with just your mouse, no install.

在 Windows 螢幕上浮著三顆小按鈕，由上而下是 **Ctrl+C（複製）**、**Ctrl+V（貼上）**、**Space（空白鍵）**。適合觸控螢幕、只用滑鼠或不方便按鍵盤的時候使用。

- 不用安裝任何軟體，只用 Windows 內建的 PowerShell
- 按鈕永遠浮在最上層，點了也不會搶走原本視窗的焦點
- 可以拖曳到任何位置

## 系統需求

Windows 10 / 11（內建 Windows PowerShell 5.1 即可）

## 下載與執行

1. 在這個頁面按綠色的 **Code** → **Download ZIP**
2. **先解除封鎖 ZIP**：在下載的 ZIP 檔上按右鍵 →「內容」→ 勾選下方的「解除封鎖」→「確定」
   （沒做這一步也能用，只是第一次執行時 Windows 會跳出警告）
3. 解壓縮到任何資料夾
4. 雙擊 `start.bat`

> 如果跳出「Windows 已保護您的電腦」，按「其他資訊」→「仍要執行」。

也可以用 git：

```
git clone https://github.com/jassin-chou/Left-Hand-Free.git
```

## 使用方式

| 動作 | 效果 |
| --- | --- |
| 點最上面的按鈕 | 送出 Ctrl+C，按鈕變綠顯示「✓ 已複製」 |
| 點中間的按鈕 | 送出 Ctrl+V，按鈕變綠顯示「✓ 已貼上」 |
| 點最下面的按鈕 | 送出空白鍵，按鈕變綠顯示「✓ 空白」 |
| 按住拖曳 | 移動按鈕位置 |
| 按右鍵 →「關閉」 | 關閉按鈕 |

貼上前，請先點一下要貼上的位置，讓游標停在那裡。

## 開機自動啟動

1. 按 `Win + R`，輸入 `shell:startup`，按 Enter
2. 在 `start.bat` 上按右鍵 →「建立捷徑」，把捷徑拖進剛剛打開的資料夾

## 常見問題

**雙擊 `start.bat` 沒反應？**
公司電腦可能用群組原則或防毒軟體擋住 PowerShell 腳本。這種情況需要請 IT 開放。

**在命令提示字元或終端機裡按了沒複製到？**
在終端機裡，Ctrl+C 代表「中斷程式」，不是複製。這是 Windows 本來的行為，跟這個工具無關。

**`start.bat` 和 `copy-paste-buttons.ps1` 可以分開放嗎？**
不行，這兩個檔案要放在同一個資料夾。

## 檔案說明

| 檔案 | 用途 |
| --- | --- |
| `start.bat` | 啟動器，雙擊就會在背景執行按鈕，不會出現黑色視窗 |
| `copy-paste-buttons.ps1` | 按鈕本體（PowerShell + WinForms） |
| `.gitattributes` | 讓 Git 保留 Windows 換行格式，避免 `.bat` 下載後出錯 |
