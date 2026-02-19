import re
import sys

def preprocess_line(line):
    """
    预处理单行文本：移除行首的序号模式（如"1."、"3)"、"(10)"等）和多余空格。
    """
    # 匹配行首的常见序号模式：数字后跟点、括号数字等，可选空格
    line = re.sub(r'^\s*(\d+\.\s*|\(\d+\)\s*|\d+\)\s*|\d+、\s*)', '', line)
    return line.strip()

def has_number(text):
    """
    检查文本是否包含数字（英文数字或中文数字），忽略方括号中的数字。
    """
    # 先移除方括号及其内容，再检查是否有数字
    text_without_brackets = re.sub(r'\[.*?\]', '', text)
    # 英文数字模式：连续数字
    # 中文数字模式：常见中文数字字符，包括'两'
    pattern = r'\d+|[零一二三四五六七八九十百千万亿两]'
    return re.search(pattern, text_without_brackets) is not None

def replace_numbers(text):
    """
    将文本中不在方括号内的所有数字替换为填空题格式 {{c1::数字}}。
    """
    # 匹配不在方括号内的英文数字序列或中文数字字符
    # 使用负向断言确保数字不在方括号内
    pattern = r'(?![^\[]*\])(\d+|[零一二三四五六七八九十百千万亿两])'
    # 使用re.sub进行替换，\1表示捕获组
    replaced_text = re.sub(pattern, r'{{c1::\1}}', text)
    return replaced_text

def main(input_text):
    """
    主函数：处理输入文本，生成填空题输出。
    """
    # 分割输入文本为行
    lines = input_text.splitlines()
    fill_in_sentences = []
    
    for line in lines:
        # 预处理行：移除序号和清理空格
        cleaned_line = preprocess_line(line)
        if cleaned_line:  # 忽略空行
            # 检查是否包含数字（忽略方括号中的）
            if has_number(cleaned_line):
                # 替换数字为填空题格式（忽略方括号中的）
                processed_sentence = replace_numbers(cleaned_line)
                fill_in_sentences.append(processed_sentence)
    
    # 生成输出字符串
    if fill_in_sentences:
        output = "数字类：" + "".join([sentence + ";" for sentence in fill_in_sentences])
    else:
        output = "数字类：未找到包含数字的文本。"
    
    return output

if __name__ == "__main__":
    # 设置标准输入输出的编码为UTF-8
    if sys.version_info[0] >= 3:
        sys.stdin.reconfigure(encoding='utf-8')
        sys.stdout.reconfigure(encoding='utf-8')
    
    # 从标准输入读取所有内容
    input_text = sys.stdin.read()
    result = main(input_text)
    print(result)
