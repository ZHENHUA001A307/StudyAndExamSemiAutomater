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
        
        ; 如果当前段本身超过5000字符，单独成组
        if (paraLength >= 5000) {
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
        
        ; 如果当前组加上当前段不超过5000字符，则合并
        if (currentCount + paraLength <= 5000) {
            if (currentGroup = "") {
                currentGroup := paraText
            } else {
                currentGroup := currentGroup "`n" paraText  ; 用换行连接段
            }
            currentCount += paraLength
        } else {
            ; 当前组加上当前段会超过5000，保存当前组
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
