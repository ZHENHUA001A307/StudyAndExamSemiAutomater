#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Anki Cloze卡片生成器（增强版）
====================================

功能说明：
---------
本脚本用于生成Anki Cloze删除卡片，支持多种分组方式和挖空组合。
新增综合复习卡功能，加强组和组之间的记忆联系。

使用方法：
---------
1. 准备输入文件（如input.txt），每行一个句子或短语
2. 运行脚本生成卡片：

   # 基本用法（按空行分组）
   python3 script.py < input.txt > output.txt
   
   # 按指定行数分组（忽略空行）
   python3 script.py -g 4 < input.txt > output.txt
   
   # 禁用综合复习卡
   python3 script.py --no-review < input.txt > output.txt

3. 将生成的output.txt导入Anki

输入文件格式示例：
-----------------
春眠不觉晓
处处闻啼鸟
夜来风雨声
花落知多少

（空行分隔不同项目）

输出格式示例：
-------------
# 基本Cloze卡片
{{c1::春眠不觉晓}}，处处闻啼鸟;
春眠不觉晓，{{c1::处处闻啼鸟}};
{{c1::春眠不觉晓}}，{{c1::处处闻啼鸟}};

# 综合复习卡（示例）
{{c1::春眠不觉晓}}，{{c1::处处闻啼鸟}}，夜来风雨声，花落知多少;
春眠不觉晓，处处闻啼鸟，{{c1::夜来风雨声}}，{{c1::花落知多少}};

注意事项：
---------
1. 确保输入文件使用UTF-8编码
2. 输出文件会自动添加UTF-8 BOM标记，确保Anki正确识别中文
3. 每组会生成所有可能的挖空组合（从挖空1行到挖空所有行）
4. 使用-g参数时，会忽略空行并按指定行数分组
5. 不使用-g参数时，按空行自然分组
6. 每张卡片以分号(;)结尾，这是Anki导入所需格式
7. 综合复习卡会使用整个输入文本，随机挖空，尽量不重复
8. 综合复习卡数量：2n行文本生成n张卡，2n+1行文本生成n+1张卡

命令行参数：
-----------
-g, --group-size: 指定每组行数（忽略空行）
--no-review: 禁用综合复习卡生成

作者：助手
版本：2.1
更新日期：2024-01-20
"""

import sys
import itertools
import re
import argparse
import codecs
import random

def hide(s):
    """将字符串转换为Cloze格式：{{c1::原文本}}"""
    # 如果字符串不为空，则转换为Cloze格式
    if s.strip():
        return f"{{{{c1::{s}}}}}"
    else:
        return s  # 空行保持不变

def generate_all_combinations(lines):
    """生成所有可能的隐藏组合"""
    n = len(lines)
    all_combinations = []
    
    # 对于每个可能的隐藏行数k (从1到n)
    for k in range(1, n+1):
        # 生成所有选择k行进行隐藏的组合
        for indices in itertools.combinations(range(n), k):
            # 创建一个新的行列表，隐藏选定的行
            new_lines = []
            for i, line in enumerate(lines):
                if i in indices:
                    new_lines.append(hide(line))
                else:
                    new_lines.append(line)
            all_combinations.append(new_lines)
    
    return all_combinations

def break_blank_lines(text):
    """将文本按空行分割成项目列表"""
    lines = text.splitlines()
    groups = []
    current_group = []
    for line in lines:
        if line.strip() == '':
            if current_group:
                groups.append('\n'.join(current_group))
                current_group = []
        else:
            current_group.append(line)
    if current_group:
        groups.append('\n'.join(current_group))
    return groups

def break_into_groups(lines, group_size):
    """将行列表按指定大小分组（忽略空行）"""
    # 过滤空行
    non_empty_lines = [line for line in lines if line.strip() != '']
    groups = []
    for i in range(0, len(non_empty_lines), group_size):
        group = non_empty_lines[i:i+group_size]
        groups.append(group)
    return groups

def permute_and_put_together(lines):
    """处理一个项目的行列表，生成所有卡片"""
    all_combinations = generate_all_combinations(lines)
    cards = []
    for combination in all_combinations:
        # 问题文本用逗号连接，并以分号结尾
        question_text = '，'.join(combination) + ';'
        cards.append(question_text)
    return cards

def generate_review_cards(all_lines):
    """生成综合复习卡
    
    参数:
        all_lines: 所有非空行的列表
    
    返回:
        综合复习卡列表
    """
    # 过滤空行
    non_empty_lines = [line for line in all_lines if line.strip() != '']
    total_lines = len(non_empty_lines)
    
    if total_lines < 2:
        return []  # 行数太少，无法生成综合复习卡
    
    # 计算需要生成的卡片数量和每张卡的挖空数量
    if total_lines % 2 == 0:  # 偶数行 (2n)
        num_cards = total_lines // 2  # n张卡
        blanks_per_card = total_lines // 2  # 每张卡挖n个空
    else:  # 奇数行 (2n+1)
        num_cards = (total_lines + 1) // 2  # n+1张卡
        blanks_per_card = (total_lines + 1) // 2  # 每张卡挖n+1个空
    
    # 创建一个索引列表，用于随机选择
    indices = list(range(total_lines))
    
    # 生成综合复习卡
    review_cards = []
    
    for i in range(num_cards):
        # 随机选择要挖空的行索引
        # 使用不同的随机种子，确保每张卡的挖空不同
        random.seed(i)  # 使用卡片索引作为种子，确保结果可重现
        indices_to_hide = random.sample(indices, blanks_per_card)
        
        # 创建卡片
        card_lines = []
        for j, line in enumerate(non_empty_lines):
            if j in indices_to_hide:
                card_lines.append(hide(line))
            else:
                card_lines.append(line)
        
        # 用逗号连接，并以分号结尾
        review_card = '，'.join(card_lines) + ';'
        review_cards.append(review_card)
    
    # 重置随机种子，避免影响其他部分
    random.seed()
    
    return review_cards

def main():
    parser = argparse.ArgumentParser(description='生成Anki Cloze删除卡片')
    parser.add_argument('-g', '--group-size', type=int, 
                       help='每组行数，按行数分组文本（忽略空行）')
    parser.add_argument('--no-review', action='store_true',
                       help='禁用综合复习卡生成')
    args = parser.parse_args()

    # 从标准输入读取，尝试使用 UTF-8 编码
    if sys.stdin.isatty():
        print("请通过管道或重定向输入文本，例如：python3 script.py < input.txt")
        return
    
    try:
        text = sys.stdin.buffer.read().decode('utf-8')
    except UnicodeDecodeError:
        # 如果 UTF-8 失败，尝试其他常见编码
        try:
            text = sys.stdin.buffer.read().decode('latin-1')
        except:
            print("错误：无法解码输入文本，请确保使用 UTF-8 编码")
            return

    # 设置标准输出为UTF-8编码（带BOM）
    if sys.version_info >= (3, 7):
        # Python 3.7+ 支持指定编码
        sys.stdout.reconfigure(encoding='utf-8-sig')
    else:
        # 对于较早版本，重新打开标准输出流
        sys.stdout = codecs.getwriter('utf-8-sig')(sys.stdout.buffer, 'strict')

    all_cards = []
    
    # 生成基本Cloze卡片
    if args.group_size is not None:
        # 按指定组大小分组
        lines = text.splitlines()
        groups = break_into_groups(lines, args.group_size)
        for group in groups:
            if group:  # 确保组非空
                cards = permute_and_put_together(group)
                all_cards.extend(cards)
    else:
        # 原有按空行分组
        projects = break_blank_lines(text)
        for project in projects:
            lines = project.split('\n')
            if lines and any(line.strip() for line in lines):  # 忽略空行组成的项目
                cards = permute_and_put_together(lines)
                all_cards.extend(cards)
    
    # 生成综合复习卡（除非禁用）
    if not args.no_review:
        all_lines = text.splitlines()
        review_cards = generate_review_cards(all_lines)
        all_cards.extend(review_cards)
    
    # 输出所有卡片
    for card in all_cards:
        print(card)

if __name__ == '__main__':
    main()
