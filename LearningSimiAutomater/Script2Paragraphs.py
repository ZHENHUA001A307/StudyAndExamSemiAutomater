#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Anki Cloze卡片生成器（标点符号分句版）- 定制修改版
==================================================

功能说明：
---------
本脚本用于生成Anki Cloze删除卡片，使用标点符号进行分句和分组。
支持中文和英文文本，按照标点符号规则进行分句。
新增综合复习卡功能，加强组和组之间的记忆联系。

改进说明 (v2.7_custom_final):
------------------------
1.  按自然段（连续两个换行符）处理文本。
2.  上下文功能在每个自然段内部进行累加。
3.  复习卡包含两种：
    a. 【段落复习卡】：在每个自然段的卡片结束后生成，针对该段落。
    b. 【全文复习卡】：在所有卡片的最后生成，针对全部输入文本。
4.  使用 --no-review 参数可同时禁用以上两种复习卡。

使用方法：
---------
1. 准备输入文件（如input.txt），包含连续的中文或英文文本。
2. 运行脚本生成卡片：

   # 基本用法
   python3 script_modified.py < input.txt > output.txt
   
   # 禁用所有复习卡
   python3 script_modified.py --no-review < input.txt > output.txt

作者：助手
版本：2.7_custom_final
更新日期：2025-11-02
"""

import sys
import re
import itertools
import codecs
import argparse

def hide(s):
    """将字符串转换为Cloze格式：{{c1::原文本}}"""
    if s.strip():
        return f"{{{{c1::{s}}}}}"
    else:
        return s

def clean_text(text):
    """清理文本：去除换行符，将连续空白字符替换为单个空格"""
    return re.sub(r'\s+', ' ', text).strip()

def split_into_sentences(text):
    """将文本按照句子结束符号分割成句子"""
    sentence_endings = r'[。！……]+'
    sentences = re.split(f'({sentence_endings})', text)
    merged_sentences = []
    i = 0
    while i < len(sentences):
        if i + 1 < len(sentences) and re.match(sentence_endings, sentences[i+1]):
            merged_sentences.append(sentences[i] + sentences[i+1])
            i += 2
        else:
            if sentences[i].strip():
                merged_sentences.append(sentences[i])
            i += 1
    return merged_sentences

def split_sentence_into_clauses(sentence):
    """将句子按照分句符号分割成分句"""
    clause_separators = r'[，；——,;:—]+' #删除了：冒号
    clauses = re.split(f'({clause_separators})', sentence)
    merged_clauses = []
    i = 0
    while i < len(clauses):
        if i + 1 < len(clauses) and re.match(clause_separators, clauses[i+1]):
            merged_clauses.append(clauses[i] + clauses[i+1])
            i += 2
        else:
            if clauses[i].strip():
                merged_clauses.append(clauses[i])
            i += 1
    return merged_clauses

def group_sentences_by_size(text, group_size=4):
    """将文本按句子完整性分组"""
    text_clean = clean_text(text)
    sentences = split_into_sentences(text_clean)
    groups = []
    all_clauses = []
    for sentence in sentences:
        clauses = split_sentence_into_clauses(sentence)
        non_empty_clauses = [clause for clause in clauses if clause.strip() != '']
        all_clauses.extend(non_empty_clauses)
    
    for i in range(0, len(all_clauses), group_size):
        group = all_clauses[i:i+group_size]
        groups.append(group)
        
    return groups

def process_dunhao_sliding_window(clause):
    """
    处理包含顿号的分句，按连续3个内容项进行滑动挖空。
    仅当顿号/逗号数量大于1时触发。
    """
    separators = r'[、,]+'
    
    num_separators = len(re.findall(separators, clause))
    if num_separators <= 1:
        return []

    parts = re.split(f'({separators})', clause)
    parts = [p for p in parts if p.strip()]
    
    content_parts = []
    for i, part in enumerate(parts):
        if not re.match(separators, part):
            content_parts.append((i, part))
    
    n = len(content_parts)
    if n < 3:
        return []

    cards = []
    window_size = 3
    for i in range(n - window_size + 1):
        new_parts = parts.copy()
        parts_to_hide = content_parts[i : i + window_size]
        for pos, content in parts_to_hide:
            new_parts[pos] = hide(content)
        card_text_part = ''.join(new_parts)
        cards.append(card_text_part)
            
    return cards

def generate_cloze_cards(group):
    """
    【新逻辑】生成普通分句组的Cloze卡片。
    修复了顿号卡触发BUG，并调整了生成顺序。
    """
    n = len(group)
    cards = []
    if n >= 1:
        for i, clause in enumerate(group):
            dunhao_card_parts = process_dunhao_sliding_window(clause)
            if dunhao_card_parts:
                for part in dunhao_card_parts:
                    full_card_group = group[:i] + [part] + group[i+1:]
                    card_text = ''.join(full_card_group) + ';'
                    cards.append(card_text)
            new_group = []
            for j, c in enumerate(group):
                if i == j:
                    new_group.append(hide(c))
                else:
                    new_group.append(c)
            card_text = ''.join(new_group) + ';'
            cards.append(card_text)
    if n >= 3:
        for i in range(n - 1):
            indices_to_hide = [i, i + 1]
            new_group = []
            for j, clause in enumerate(group):
                if j in indices_to_hide:
                    new_group.append(hide(clause))
                else:
                    new_group.append(clause)
            card_text = ''.join(new_group) + ';'
            cards.append(card_text)
    if n >= 4:
        for i in range(n - 2):
            indices_to_hide = [i, i + 1, i + 2]
            new_group = []
            for j, clause in enumerate(group):
                if j in indices_to_hide:
                    new_group.append(hide(clause))
                else:
                    new_group.append(clause)
            card_text = ''.join(new_group) + ';'
            cards.append(card_text)
    return cards

def generate_review_cards(text):
    """
    【新逻辑】生成综合复习卡。
    固定生成两张：一张挖空所有奇数位分句，一张挖空所有偶数位分句。
    """
    text_clean = clean_text(text)
    sentences = split_into_sentences(text_clean)
    continuous_text = ''.join(sentences)
    all_clauses = split_sentence_into_clauses(continuous_text)
    non_empty_clauses = [clause for clause in all_clauses if clause.strip() != '']
    if len(non_empty_clauses) < 2:
        return []
    card1_clauses = []
    for i, clause in enumerate(non_empty_clauses):
        if i % 2 == 0:
            card1_clauses.append(hide(clause))
        else:
            card1_clauses.append(clause)
    card1 = ''.join(card1_clauses) + ';'
    card2_clauses = []
    for i, clause in enumerate(non_empty_clauses):
        if i % 2 != 0:
            card2_clauses.append(hide(clause))
        else:
            card2_clauses.append(clause)
    card2 = ''.join(card2_clauses) + ';'
    return [card1, card2]

def main():
    parser = argparse.ArgumentParser(description='生成Anki Cloze删除卡片（固定4分句分组）')
    parser.add_argument('--no-review', action='store_true',
                       help='禁用所有复习卡（包括段落复习和全文复习）')
    args = parser.parse_args()

    if sys.stdin.isatty():
        print("请通过管道或重定向输入文本，例如：python3 script.py < input.txt")
        return
    
    try:
        text = sys.stdin.buffer.read().decode('utf-8')
    except UnicodeDecodeError:
        try:
            text = sys.stdin.buffer.read().decode('latin-1')
        except:
            print("错误：无法解码输入文本，请确保使用 UTF-8 编码")
            return

    if sys.version_info >= (3, 7):
        sys.stdout.reconfigure(encoding='utf-8-sig')
    else:
        sys.stdout = codecs.getwriter('utf-8-sig')(sys.stdout.buffer, 'strict')

    all_cards = []
    
    # 统一换行符并保留一份完整的原始文本引用
    full_text = text.replace('\r\n', '\n')
    paragraphs = re.split(r'\n{2,}', full_text)

    # 遍历每一个自然段
    for paragraph in paragraphs:
        paragraph_text = paragraph.strip()
        if not paragraph_text:
            continue

        groups = group_sentences_by_size(paragraph_text, group_size=4)
        cumulative_context = ""
        
        for group in groups:
            if not group:
                continue
            cards = generate_cloze_cards(group)
            for card in cards:
                if cumulative_context:
                    formatted_card = f"{cumulative_context} + {card}"
                else:
                    formatted_card = card
                all_cards.append(formatted_card)
            current_group_text = ''.join(group)
            if cumulative_context:
                cumulative_context += current_group_text
            else:
                cumulative_context = current_group_text

        # 在段落卡片全部生成后，为其生成【段落复习卡】
        if not args.no_review:
            paragraph_review_cards = generate_review_cards(paragraph_text)
            all_cards.extend(paragraph_review_cards)
            
    # 【新增逻辑】: 在所有段落处理完毕后，为【全文】生成综合复习卡
    if not args.no_review:
        # 注意：此处传入的是完整的全文 full_text
        global_review_cards = generate_review_cards(full_text)
        all_cards.extend(global_review_cards)
    
    for card in all_cards:
        print(card)


if __name__ == '__main__':
    main()

