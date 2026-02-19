; =================================================================================
; AutoHotkey v2.0 脚本说明
; 版本: 1.0
; 功能: 系统增强与自动化工具集
; =================================================================================
; 快捷键功能列表:
;
; 📁 文件夹快速访问
; 1. Ctrl + Shift + Q  - 打开 "E:\E0_AGATE（非工作）" 文件夹
; 2. Ctrl + Shift + W  - 打开 "E:\E0_BGATE（工作）" 文件夹  
; 3. Ctrl + Shift + E  - 打开 "E:\E0_CGATE（下载）" 文件夹
;
; 🔍 软件快速启动
; 4. Ctrl + Shift + G  - 启动 Everything 文件搜索工具
; 5. Ctrl + Alt + Z    - 关闭Onenote快速笔记
; 5. Ctrl + Alt + X    - 关闭Onenote快速笔记
;
; 📝 文本处理工具
; 6. Ctrl + Alt + D    - 英语文本清洗 (修复OCR错误、标准化格式)
; 7. Ctrl + Alt + C    - 中文文本处理 (删除空格、智能分句)
; 8. Ctrl + Alt + V    - 取消文本换行 (合并为单行)
;
; 🎵 Anki学习辅助
; 9. Ctrl + Alt + 小键盘1 - 诗歌生成并导入Anki
; 10. Ctrl + Alt + 小键盘2 - 段落生成并导入Anki
; 11. Ctrl + Alt + 小键盘3 - 数字处理并导入Anki
; 12. Ctrl + Alt + 小键盘6 - 选中文本直接导入Anki
;
; ✂️ 文本切分工具
; 13. Ctrl + Alt + 小键盘0 - 智能切分文本到剪贴板历史
;
; 符号说明:
; ^ = Ctrl, + = Shift, ! = Alt, Numpad = 小键盘
; =================================================================================

; --- 脚本设置 ---
; 推荐在 v2 脚本开头添加以下指令
#Requires AutoHotkey v2.0  ; 确保脚本由 v2.0 或更高版本的 AutoHotkey 运行
#SingleInstance Force      ; 如果脚本已在运行，则自动替换旧实例，无需弹窗确认

; --- 热键定义 ---

; Ctrl+Shift+Q 打开 非工作 文件夹
^+q::
{
    Run('E:\E0_AGATE（非工作）')
}

; Ctrl+Shift+W 打开 工作 文件夹
^+w::
{
    Run('E:\E0_BGATE（工作）')
}

; Ctrl+Shift+E 打开 下载 文件夹
^+e::
{
    Run('E:\E0_CGATE（下载）')
}

; Ctrl+SHIFT+G 启动 Everything
^+g::
{
    Run('D:\Everything\Everything.exe')
}

; --- 语法和符号说明 ---
; #Requires, #SingleInstance 是脚本指令，用于设置脚本行为
; ^ 代表 Ctrl 键
; + 代表 Shift 键
; ! 代表 Alt 键
; :: 代表 热键定义
; {} 用于包裹热键执行的代码块，在 v2 中是标准做法
; Run() 是一个函数，用于运行程序、文件、文件夹或网址
;   - 函数的参数（即要打开的路径）需要用引号包裹，例如 '路径' 或 "路径"


#Requires AutoHotkey v2.0
#SingleInstance Force

; 热键：Ctrl + Alt + Z 打开 Onenote快速笔记
; 热键：Ctrl + Alt + X 关闭 Onenote快速笔记
; 1. Ctrl+Alt+Z 代替 Win+Alt+N
^!z:: {
    Send("#!n")
}

; 2. Ctrl+Alt+X 映射为 Alt+F4
^!x:: {
    Send("!{F4}")
}

; 热键：Ctrl + Alt + D 用于英语文本清洗
^!d::
{
    ; 保存当前剪贴板内容
    ClipboardBackup := A_Clipboard
    
    ; 清空剪贴板并复制选中的文本
    A_Clipboard := ""
    Send "^c"
    
    ; 等待剪贴板有数据
    if !ClipWait(1)
    {
        MsgBox "没有选中文本或复制失败。"
        A_Clipboard := ClipboardBackup
        return
    }
    
    ; 获取剪贴板中的文本
    Text := A_Clipboard
    
    ; 处理文本（修正换行符问题）
    ProcessedText := ProcessEnglishText(Text)
    
    ; 将处理后的文本设置到剪贴板
    A_Clipboard := ProcessedText
    
    ; 粘贴处理后的文本，替换选中内容
    Send "^v"
}

; 热键：Ctrl + Alt + C 用于中文文本处理
^!c::
{
    ; 保存当前剪贴板内容
    ClipboardBackup := A_Clipboard
    
    ; 清空剪贴板并复制选中的文本
    A_Clipboard := ""
    Send "^c"
    
    ; 等待剪贴板有数据
    if !ClipWait(1)
    {
        MsgBox "没有选中文本或复制失败。"
        A_Clipboard := ClipboardBackup
        return
    }
    
    ; 获取剪贴板中的文本
    Text := A_Clipboard
    
    ; 处理文本（改进版中文处理）
    ProcessedText := ProcessChineseText(Text)
    
    ; 将处理后的文本设置到剪贴板
    A_Clipboard := ProcessedText
    
    ; 粘贴处理后的文本，替换选中内容
    Send "^v"
    
    ; 恢复原始剪贴板内容（可选，根据需要取消注释）
    ; A_Clipboard := ClipboardBackup
}

; 热键：Ctrl + Alt + V 用于取消文本换行（合并为单行）
^!v::
{
    ; 保存当前剪贴板内容
    ClipboardBackup := A_Clipboard
    
    ; 清空剪贴板并复制选中的文本
    A_Clipboard := ""
    Send "^c"
    
    ; 等待剪贴板有数据
    if !ClipWait(1)
    {
        MsgBox "没有选中文本或复制失败。"
        A_Clipboard := ClipboardBackup
        return
    }
    
    ; 获取剪贴板中的文本
    Text := A_Clipboard
    
    ; 处理文本（移除所有换行符）
    ProcessedText := RemoveLineBreaks(Text)
    
    ; 将处理后的文本设置到剪贴板
    A_Clipboard := ProcessedText
    
    ; 粘贴处理后的文本，替换选中内容
    Send "^v"
    
    ; 恢复原始剪贴板内容（可选）
    ; A_Clipboard := ClipboardBackup
}

; 英语文本处理函数
ProcessEnglishText(Text) {
    ; 步骤1: 合并被错误分割的单词（OCR常见问题）
    Text := FixOCRErrors(Text)
    
    ; 步骤2: 标准化空白字符
    Text := RegExReplace(Text, "\s+", " ")
    Text := Trim(Text)
    
    ; 步骤3: 修正换行符问题 - 使用正确的AHK换行符
    ; 处理句子结束符并插入真正的换行符
    Text := RegExReplace(Text, "([.!?])(\s*)([A-Z])", "$1$2`n$3")
    
    ; 特别处理问号和感叹号
    Text := RegExReplace(Text, "([?!])\s*", "$1`n")
    
    ; 步骤4: 处理括号内容
    Text := RegExReplace(Text, "(\.)\s*(\()", "$1`n$2")
    
    ; 步骤5: 清理和格式化
    Lines := StrSplit(Text, "`n", "`r")
    CleanedText := ""
    
    For Index, Line in Lines {
        CleanedLine := Trim(Line)
        if CleanedLine != "" {
            ; 确保每个句子以大写字母开头
            if RegExMatch(CleanedLine, "^[a-z]") && Index > 1 {
                CleanedText := RTrim(CleanedText, "`n") " " CleanedLine
            } else {
                CleanedText .= CleanedLine . "`n"
            }
        }
    }
    
    CleanedText := Trim(CleanedText, "`n")
    
    ; 最终分句检查
    Lines := StrSplit(CleanedText, "`n", "`r")
    FinalText := ""
    
    For Index, Line in Lines {
        Line := Trim(Line)
        if Line = ""
            continue
            
        ; 如果是完整句子，单独一行
        if RegExMatch(Line, "[.!?]$") {
            FinalText .= Line . "`n"
        } else {
            FinalText .= Line . "`n"
        }
    }
    
    FinalText := Trim(FinalText, "`n")
    return FinalText
}

; 修复OCR常见错误
FixOCRErrors(Text) {
    ; 合并被错误分割的单词
    Text := RegExReplace(Text, "([a-zA-Z])\s*\n\s*([a-zA-Z])", "$1 $2")
    
    ; 合并被错误分割的缩写
    Text := RegExReplace(Text, "([A-Z])\.\s*([A-Z])\.\s*([A-Z])", "$1$2$3")
    Text := RegExReplace(Text, "([A-Z])\.\s*([A-Z])", "$1$2")
    
    ; 修复常见的OCR错误
    CommonErrors := [
        ["E F L", "EFL"],
        ["E S L", "ESL"],
        ["T E S L", "TESL"],
        ["T E F L", "TEFL"]
    ]
    
    For Index, ErrorPair in CommonErrors {
        Text := StrReplace(Text, ErrorPair[1], ErrorPair[2])
    }
    
    return Text
}

; 中文文本处理函数
ProcessChineseText(Text) {
    ; 步骤1: 删除所有空格和空白字符
    Text := RegExReplace(Text, "\s", "")
    ; 删除中文全角空格（Unicode 12288）
    Text := StrReplace(Text, Chr(12288), "")
    
    ; 步骤2: 按行分割文本，识别标题行并合并内容行
    Lines := StrSplit(Text, "`n", "`r")
    ResultLines := []
    CurrentContent := ""
    
    For Index, Line in Lines {
        ; 修剪行的首尾空格
        Line := Trim(Line)
        
        ; 跳过空行
        if Line = ""
            Continue
        
        ; 检查是否是标题行（使用更精确的标题行检测）
        if IsTitleLine(Line) {
            ; 如果之前有积累的内容，先添加到结果中
            if CurrentContent != "" {
                ResultLines.Push(CurrentContent)
                CurrentContent := ""
            }
            ; 标题行单独作为一行
            ResultLines.Push(Line)
        } else {
            ; 内容行合并到当前内容中
            if CurrentContent = "" {
                CurrentContent := Line
            } else {
                ; 直接连接，中文不需要额外空格
                CurrentContent .= Line
            }
        }
    }
    
    ; 处理最后剩余的内容
    if CurrentContent != "" {
        ResultLines.Push(CurrentContent)
    }
    
    ; 重新组合文本
    FinalText := ""
    For Index, Line in ResultLines {
        FinalText .= Line . "`n"
    }
    
    ; 去除最后多余的换行符
    FinalText := Trim(FinalText, "`n")
    
    ; 步骤3: 分句处理 - 在中文标点（：。？！）后分句
    ; 使用正则表达式在中文句号、问号、感叹号后添加换行符
    FinalText := RegExReplace(FinalText, "([：；。？！])", "$1`n")
    
    ; 步骤4: 清理分句后的每行（去除首尾空格，删除空行）
    Lines := StrSplit(FinalText, "`n")
    CleanedText := ""
    For Index, Line in Lines {
        CleanedLine := Trim(Line)
        if CleanedLine != ""
            CleanedText .= CleanedLine . "`n"
    }
    CleanedText := Trim(CleanedText, "`n")
    
    return CleanedText
}

; 标题行检测函数（更精确的检测）
IsTitleLine(Line) {
    ; 定义标题行模式：以各种编号格式开头
    TitlePatterns := [
        "^[一二三四五六七八九十]、",                  ; 中文数字加顿号
        "^（[一二三四五六七八九十]+）",               ; 括号中文数字
        "^\d+、",                                    ; 数字加顿号
        "^\d+\.",                                    ; 数字加点
        "^\d+）",                                    ; 数字加右括号
        "^[①②③④⑤⑥⑦⑧⑨⑩]",                     ; 圆圈数字
        "^[⑴⑵⑶⑷⑸⑹⑺⑻⑼⑽]",                     ; 括号数字
        "^第[一二三四五六七八九十]+章",               ; 第X章
        "^第[一二三四五六七八九十]+节",               ; 第X节
        "^[一二三四五六七八九十]、.*[：:]$",          ; 以冒号结尾的标题
        "^\d+、.*[：:]$"                             ; 数字编号以冒号结尾
    ]
    
    ; 检查行长度（标题通常较短）
    if StrLen(Line) > 50 {
        return False
    }
    
    ; 检查是否匹配任何标题模式
    For Index, Pattern in TitlePatterns {
        if RegExMatch(Line, Pattern) {
            return True
        }
    }
    
    return False
}

; 取消文本换行函数（合并为单行）
RemoveLineBreaks(Text) {
    ; 移除所有类型的换行符（Windows: `r`n, Unix: `n, Mac: `r）
    Text := StrReplace(Text, "`r`n", " ")
    Text := StrReplace(Text, "`n", " ")
    Text := StrReplace(Text, "`r", " ")
    
    ; 合并多个连续空格为单个空格
    Text := RegExReplace(Text, "\s+", " ")
    
    ; 修剪首尾空格
    Text := Trim(Text)
    
    return Text
}


#Requires AutoHotkey v2.0

; 定义通用函数，用于执行Python脚本命令
ExecutePythonScript(command, scriptName) {
    currentDir := A_ScriptDir
    RunWait("cmd.exe /c " command, currentDir)
    ToolTip(scriptName " 执行完成！")
    SetTimer(() => ToolTip(), -1000)  ; 1秒后关闭提示
}

; 定义ANKI导入函数
ImportDeckToAnki(filePath) {
    ; ANKI可执行文件路径
    ankiExe := "C:\Users\allen\AppData\Local\Programs\Anki\anki.exe"
    
    ; 检查ANKI窗口是否存在，如果存在则激活，否则启动
    if WinExist("ahk_exe anki.exe") {
        WinActivate("ahk_exe anki.exe")
    } else {
        Run(ankiExe)
        WinWait("ahk_exe anki.exe",, 10)  ; 等待10秒超时
        WinActivate("ahk_exe anki.exe")
    }
    
    ; 确保ANKI窗口激活
    WinWaitActive("ahk_exe anki.exe")
    Sleep(500)  ; 等待窗口完全激活
    
    ; 发送导入快捷键 Ctrl+Shift+I
    Send("^+i")
    Sleep(2000)
    
    ; 等待导入对话框出现
    WinWait("导入 ahk_class #32770",, 8)
    WinActivate("导入 ahk_class #32770")
    
    ; 发送文件路径
    Send("{Text}" filePath)
    Sleep(500)
    
    ; 发送Enter确认导入
    Send("{Enter}")
    
    ; 显示导入完成提示
    ToolTip("ANKI导入完成！")
    SetTimer(() => ToolTip(), -1000)  ; 1秒后关闭提示
}

; 获取选中的文本并写入Input.txt文件
WriteSelectedTextToInput() {
    ; 保存当前剪贴板内容
    oldClipboard := A_Clipboard
    A_Clipboard := ""  ; 清空剪贴板以准备复制
    
    ; 发送Ctrl+C复制选中的文本
    Send("^c")
    
    ; 等待剪贴板更新（超时2秒）
    if !ClipWait(2) {
        ToolTip("错误：复制选中文本失败或超时。")
        SetTimer(() => ToolTip(), -1000)
        A_Clipboard := oldClipboard  ; 恢复剪贴板
        return false
    }
    
    ; 获取剪贴板中的文本
    selectedText := A_Clipboard
    
    ; 检查是否成功获取文本
    if (selectedText = "") {
        ToolTip("错误：未检测到选中的文本。")
        SetTimer(() => ToolTip(), -1000)
        A_Clipboard := oldClipboard
        return false
    }
    
    ; 构建Input.txt文件路径（位于脚本目录）
    inputFile := A_ScriptDir "\Input.txt"
    
    ; 使用更可靠的方法写入文件
    try {
        ; 先删除旧文件
        FileDelete(inputFile)
        ; 写入新内容
        FileAppend(selectedText, inputFile, "UTF-8")
        
        ; 验证文件是否成功写入
        if !FileExist(inputFile) {
            ToolTip("错误：Input.txt文件创建失败。")
            SetTimer(() => ToolTip(), -1000)
            A_Clipboard := oldClipboard
            return false
        }
        
        ; 读取文件内容验证
        fileContent := FileRead(inputFile)
        if (fileContent = "") {
            ToolTip("错误：Input.txt文件写入后为空。")
            SetTimer(() => ToolTip(), -1000)
            A_Clipboard := oldClipboard
            return false
        }
        
        ToolTip("Input.txt 写入成功，内容长度: " StrLen(fileContent) " 字符")
        SetTimer(() => ToolTip(), -2000)
    } catch as e {
        ToolTip("错误：写入Input.txt文件失败 - " e.Message)
        SetTimer(() => ToolTip(), -1000)
        A_Clipboard := oldClipboard
        return false
    }
    
    ; 恢复原始剪贴板内容
    A_Clipboard := oldClipboard
    return true
}

; Ctrl+Alt+小键盘1：运行诗歌生成脚本并导入ANKI
^!Numpad1:: {
    ; 先获取选中的文本并写入Input.txt
    if !WriteSelectedTextToInput() {
        return  ; 如果失败则退出
    }
    
    ; 执行Python脚本
    command := "python Script1Poem.py -g 4 < Input.txt > Output1Poem.txt"
    ExecutePythonScript(command, "诗歌生成脚本")
    
    ; 构建输出文件路径
    outputFile := A_ScriptDir "\Output1Poem.txt"
    
    ; 检查输出文件是否为空
    if FileExist(outputFile) {
        fileSize := FileGetSize(outputFile)
        if (fileSize = 0) {
            ToolTip("警告：输出文件为空，请检查Python脚本。")
            SetTimer(() => ToolTip(), -2000)
        }
    }
    
    ; 导入到ANKI
    ImportDeckToAnki(outputFile)
}

; Ctrl+Alt+小键盘2：运行段落生成脚本并导入ANKI
^!Numpad2:: {
    ; 先获取选中的文本并写入Input.txt
    if !WriteSelectedTextToInput() {
        return
    }
    
    ; 执行Python脚本
    command := "python Script2Paragraphs.py < Input.txt > Output2Paragraphs.txt"
    ExecutePythonScript(command, "段落生成脚本")
    
    ; 构建输出文件路径
    outputFile := A_ScriptDir "\Output2Paragraphs.txt"
    
    ; 检查输出文件是否为空
    if FileExist(outputFile) {
        fileSize := FileGetSize(outputFile)
        if (fileSize = 0) {
            ToolTip("警告：输出文件为空，请检查Python脚本。")
            SetTimer(() => ToolTip(), -2000)
        }
    }
    	
    ; 导入到ANKI
    ImportDeckToAnki(outputFile)
}

; Ctrl+Alt+小键盘3：运行数字处理脚本并导入ANKI
^!Numpad3:: {
    ; 先获取选中的文本并写入Input.txt
    if !WriteSelectedTextToInput() {
        return
    }
    
    ; 执行Python脚本
    command := "python Script3Numbers.py < Input.txt > Output3Numbers.txt"
    ExecutePythonScript(command, "数字处理脚本")
    
    ; 构建输出文件路径
    outputFile := A_ScriptDir "\Output3Numbers.txt"
    
    ; 检查输出文件是否为空
    if FileExist(outputFile) {
        fileSize := FileGetSize(outputFile)
        if (fileSize = 0) {
            ToolTip("警告：输出文件为空，请检查Python脚本。")
            SetTimer(() => ToolTip(), -2000)
        }
    }
    
    ; 导入到ANKI
    ImportDeckToAnki(outputFile)
}

; Ctrl+Alt+小键盘6：写入选中的文本到Input.txt并直接导入ANKI
^!Numpad6:: {
    ; 先获取选中的文本并写入Input.txt
    if !WriteSelectedTextToInput() {
        return  ; 如果失败则退出
    }
    
    ; 构建Input.txt文件路径
    inputFile := A_ScriptDir "\Input.txt"
    
    ; 导入到ANKI，使用Input.txt文件
    ImportDeckToAnki(inputFile)
}

; AHK V2.0 脚本：切分文本到剪贴板
; 热键: Ctrl+Alt+Numpad0
^!Numpad0:: {
    ; 声明全局变量
    global Clipboard
    A_Clipboard := ""  ; 清空剪贴板
    
    ; 保存原始剪贴板内容
    originalClipboard := A_Clipboard
    
    ; 复制选中的文本到剪贴板
    try {
        Send "^c"
        Sleep 100  ; 等待复制操作完成
    } catch as e {
        MsgBox "复制操作失败: " e.Message
        return
    }
    
    ; 检查是否成功获取选中文本
    if (A_Clipboard = "") {
        MsgBox "错误：未选中文本或复制失败。"
        A_Clipboard := originalClipboard  ; 恢复原始剪贴板
        return
    }
    
    selectedText := A_Clipboard
    
    ; 标准化换行符为 LF (`n)，然后按换行分割成段
    text := StrReplace(selectedText, "`r`n", "`n")
    text := StrReplace(text, "`r", "`n")
    paragraphs := StrSplit(text, "`n")
    
    ; 如果文本为空，退出
    if (paragraphs.Length = 0) {
        MsgBox "错误：选中的文本为空。"
        A_Clipboard := originalClipboard
        return
    }
    
    ; 初始化变量
    groups := []  ; 存储拆分后的组
    currentGroup := ""  ; 当前组的内容
    currentCount := 0   ; 当前组的字符数
    
    ; 顺序遍历段（从第一段开始），按字符数分组
    for i, paragraph in paragraphs {
        paraText := paragraph
        paraLength := StrLen(paraText)  ; 计算段的字符数（含标点）
        
        ; 如果当前段本身超过1500字符，单独成组
        if (paraLength >= 1500) {
            ; 先保存当前组（如果非空）
            if (currentGroup != "") {
                groups.Push(currentGroup)
                currentGroup := ""
                currentCount := 0
            }
            ; 当前段单独成组
            groups.Push(paraText)
            continue
        }
        
        ; 如果当前组加上当前段不超过1500字符，则合并
        if (currentCount + paraLength <= 1500) {
            if (currentGroup = "") {
                currentGroup := paraText
            } else {
                currentGroup := currentGroup "`n" paraText  ; 用换行连接段
            }
            currentCount += paraLength
        } else {
            ; 当前组加上当前段会超过1500，保存当前组
            if (currentGroup != "") {
                groups.Push(currentGroup)
            }
            ; 从当前段开始新组
            currentGroup := paraText
            currentCount := paraLength
        }
    }
    
    ; 添加最后一个组
    if (currentGroup != "") {
        groups.Push(currentGroup)
    }
    
    groupCount := groups.Length
    if (groupCount = 0) {
        MsgBox "错误：未生成有效分组。"
        A_Clipboard := originalClipboard
        return
    }
    
    ; 清空剪贴板历史（可选）
    A_Clipboard := ""
    Sleep 100
    
    ; 由于剪贴板历史是后进先出，我们需要逆序复制以确保正确顺序
    ; 从最后一个组开始复制到第一个组
    ; 修正语法错误：使用正确的循环语法
    Loop groupCount {
        i := groupCount - A_Index + 1  ; 计算逆序索引
        A_Clipboard := groups[i]
        Sleep 300  ; 延迟确保剪贴板历史记录每个部分
        
        ; 如果不是最后一个组，模拟复制操作以更新剪贴板历史
        if (i > 1) {
            Send "^c"
            Sleep 100
        }
    }
    
    ; 提示用户
    MsgBox "文本已拆分为 " groupCount " 个部分。`n使用 Win+V 打开剪贴板历史查看所有内容。"
    
    ; 恢复原始剪贴板内容（可选）
    ; A_Clipboard := originalClipboard
}
