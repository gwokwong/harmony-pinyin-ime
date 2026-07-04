#!/usr/bin/env python3
"""
白霜词库 (rime-frost) 处理脚本

功能:
  1. 解析 rime-frost 的 .dict.yaml 文件
  2. 生成全拼索引 JSON (pinyin -> [(word, freq), ...])
  3. 生成 T9 九键索引 JSON (digits -> [(word, freq), ...])
  4. 生成单字索引 JSON (用于 T9 单字快速匹配)
  5. 生成词频表 essay.json

用法:
  python process_dict.py --input /path/to/rime-frost --output /path/to/dictionary

前置条件:
  git clone --depth 1 https://github.com/gaboolic/rime-frost
"""

import os
import sys
import json
import argparse
import re
from collections import defaultdict
from pathlib import Path

# ============================================================
# T9 九键映射: 数字键 -> 对应字母
# ============================================================
T9_MAP = {
    '2': 'abc', '3': 'def', '4': 'ghi', '5': 'jkl',
    '6': 'mno', '7': 'pqrs', '8': 'tuv', '9': 'wxyz'
}

# 字母 -> T9 数字键 的反向映射
LETTER_TO_T9 = {}
for digit, letters in T9_MAP.items():
    for ch in letters:
        LETTER_TO_T9[ch] = digit

# 拼音声母表（用于正确切分拼音）
INITIALS = [
    'zh', 'ch', 'sh', 'b', 'p', 'm', 'f', 'd', 't', 'n', 'l',
    'g', 'k', 'h', 'j', 'q', 'x', 'r', 'z', 'c', 's', 'y', 'w'
]

# 拼音韵母表
FINALS = [
    'iang', 'iong', 'uang', 'ang', 'eng', 'ing', 'ong', 'ian',
    'iao', 'uai', 'uan', 'ang', 'ai', 'ei', 'ao', 'ou', 'an',
    'en', 'er', 'ia', 'ie', 'in', 'iu', 'ou', 'ua', 'ue', 'ui',
    'un', 'uo', 'a', 'e', 'i', 'o', 'u', 'v', 've'
]

# 所有合法的单字拼音（去重）
VALID_PINYIN_SET = set()


def load_valid_pinyin():
    """加载合法拼音集合，用于正确切分多字词的拼音"""
    # 这里列举所有合法的汉语拼音音节
    valid = [
        # a 系列
        'a', 'ai', 'an', 'ang', 'ao',
        # ba 系列
        'ba', 'bai', 'ban', 'bang', 'bao', 'bei', 'ben', 'beng', 'bi', 'bian',
        'biao', 'bie', 'bin', 'bing', 'bo', 'bu',
        # pa 系列
        'pa', 'pai', 'pan', 'pang', 'pao', 'pei', 'pen', 'peng', 'pi', 'pian',
        'piao', 'pie', 'pin', 'ping', 'po', 'pou', 'pu',
        # ma 系列
        'ma', 'mai', 'man', 'mang', 'mao', 'me', 'mei', 'men', 'meng', 'mi',
        'mian', 'miao', 'mie', 'min', 'ming', 'miu', 'mo', 'mou', 'mu',
        # fa 系列
        'fa', 'fan', 'fang', 'fei', 'fen', 'feng', 'fo', 'fou', 'fu',
        # da 系列
        'da', 'dai', 'dan', 'dang', 'dao', 'de', 'dei', 'den', 'deng', 'di',
        'dian', 'diao', 'die', 'ding', 'diu', 'dong', 'dou', 'du', 'duan',
        'dui', 'dun', 'duo',
        # ta 系列
        'ta', 'tai', 'tan', 'tang', 'tao', 'te', 'teng', 'ti', 'tian', 'tiao',
        'tie', 'ting', 'tong', 'tou', 'tu', 'tuan', 'tui', 'tun', 'tuo',
        # na 系列
        'na', 'nai', 'nan', 'nang', 'nao', 'ne', 'nei', 'nen', 'neng', 'ni',
        'nian', 'niang', 'niao', 'nie', 'nin', 'ning', 'niu', 'nong', 'nou',
        'nu', 'nuan', 'nuo', 'nv', 'nve',
        # la 系列
        'la', 'lai', 'lan', 'lang', 'lao', 'le', 'lei', 'leng', 'li', 'lia',
        'lian', 'liang', 'liao', 'lie', 'lin', 'ling', 'liu', 'lo', 'long',
        'lou', 'lu', 'luan', 'lun', 'luo', 'lv', 'lve',
        # ga 系列
        'ga', 'gai', 'gan', 'gang', 'gao', 'ge', 'gei', 'gen', 'geng', 'gong',
        'gou', 'gu', 'gua', 'guai', 'guan', 'guang', 'gui', 'gun', 'guo',
        # ka 系列
        'ka', 'kai', 'kan', 'kang', 'kao', 'ke', 'kei', 'ken', 'keng', 'kong',
        'kou', 'ku', 'kua', 'kuai', 'kuan', 'kuang', 'kui', 'kun', 'kuo',
        # ha 系列
        'ha', 'hai', 'han', 'hang', 'hao', 'he', 'hei', 'hen', 'heng', 'hong',
        'hou', 'hu', 'hua', 'huai', 'huan', 'huang', 'hui', 'hun', 'huo',
        # ja 系列 (无 j 开头的独立韵母，j 后面接 i/ü)
        'ji', 'jia', 'jian', 'jiang', 'jiao', 'jie', 'jin', 'jing', 'jiong',
        'jiu', 'ju', 'juan', 'jue', 'jun',
        # qa 系列
        'qi', 'qia', 'qian', 'qiang', 'qiao', 'qie', 'qin', 'qing', 'qiong',
        'qiu', 'qu', 'quan', 'que', 'qun',
        # xa 系列
        'xi', 'xia', 'xian', 'xiang', 'xiao', 'xie', 'xin', 'xing', 'xiong',
        'xiu', 'xu', 'xuan', 'xue', 'xun',
        # zha 系列
        'zha', 'zhai', 'zhan', 'zhang', 'zhao', 'zhe', 'zhei', 'zhen', 'zheng',
        'zhi', 'zhong', 'zhou', 'zhu', 'zhua', 'zhuai', 'zhuan', 'zhuang',
        'zhui', 'zhun', 'zhuo',
        # cha 系列
        'cha', 'chai', 'chan', 'chang', 'chao', 'che', 'chen', 'cheng', 'chi',
        'chong', 'chou', 'chu', 'chua', 'chuai', 'chuan', 'chuang', 'chui',
        'chun', 'chuo',
        # sha 系列
        'sha', 'shai', 'shan', 'shang', 'shao', 'she', 'shei', 'shen', 'sheng',
        'shi', 'shou', 'shu', 'shua', 'shuai', 'shuan', 'shuang', 'shui',
        'shun', 'shuo',
        # ra 系列
        'ran', 'rang', 'rao', 're', 'ren', 'reng', 'ri', 'rong', 'rou', 'ru',
        'rua', 'ruan', 'rui', 'run', 'ruo',
        # za 系列
        'za', 'zai', 'zan', 'zang', 'zao', 'ze', 'zei', 'zen', 'zeng', 'zhi',
        'zong', 'zou', 'zu', 'zuan', 'zui', 'zun', 'zuo',
        # ca 系列
        'ca', 'cai', 'can', 'cang', 'cao', 'ce', 'cen', 'ceng', 'cha', 'chi',
        'cong', 'cou', 'cu', 'cuan', 'cui', 'cun', 'cuo',
        # sa 系列
        'sa', 'sai', 'san', 'sang', 'sao', 'se', 'sen', 'seng', 'sha', 'shi',
        'song', 'sou', 'su', 'suan', 'sui', 'sun', 'suo',
        # ya 系列
        'ya', 'yan', 'yang', 'yao', 'ye', 'yi', 'yin', 'ying', 'yo', 'yong',
        'you', 'yu', 'yuan', 'yue', 'yun',
        # wa 系列
        'wa', 'wai', 'wan', 'wang', 'wei', 'wen', 'weng', 'wo', 'wu',
        # 特殊
        'e', 'ei', 'en', 'er', 'o', 'ou',
        # n, m, ng 等叹词
        'n', 'ng', 'm', 'hm', 'hng',
    ]
    for p in valid:
        VALID_PINYIN_SET.add(p)


def parse_dict_yaml(filepath):
    """
    解析 Rime .dict.yaml 文件
    返回: [(word, pinyin_code, weight), ...]

    格式:
      ---
      name: xxx
      ...
      文字\t编码\t词频
      文字\t编码
    """
    entries = []
    in_header = False
    header_done = False

    with open(filepath, 'r', encoding='utf-8') as f:
        for line in f:
            line = line.rstrip('\n').rstrip('\r')
            stripped = line.strip()

            # YAML 头部标记
            if stripped == '---':
                in_header = True
                continue
            if stripped == '...':
                header_done = True
                in_header = False
                continue
            if in_header and not header_done:
                continue
            if not header_done:
                # 有些文件可能没有 YAML 头
                if stripped.startswith('#') or not stripped:
                    continue

            # 跳过注释和空行
            if stripped.startswith('#') or not stripped:
                continue

            # 按 TAB 分割
            parts = line.split('\t')
            if len(parts) >= 2:
                word = parts[0].strip()
                code = parts[1].strip()
                weight = 0
                if len(parts) >= 3:
                    try:
                        weight = int(parts[2].strip())
                    except ValueError:
                        weight = 0
                if word and code:
                    entries.append((word, code, weight))

    return entries


def split_pinyin(pinyin_str):
    """
    将多字词的拼音编码切分为单个音节
    例: "ni hao" -> ["ni", "hao"]
        "nihao" -> ["ni", "hao"]
        "zhangsan" -> ["zhang", "san"]
    """
    # 如果包含空格，直接分割
    if ' ' in pinyin_str:
        return [p for p in pinyin_str.split(' ') if p]

    # 无空格情况：需要自动切分
    result = []
    remaining = pinyin_str.lower()

    while remaining:
        matched = False
        # 尝试匹配最长可能的拼音音节（最多6个字符）
        for length in range(min(6, len(remaining)), 0, -1):
            candidate = remaining[:length]
            if candidate in VALID_PINYIN_SET:
                result.append(candidate)
                remaining = remaining[length:]
                matched = True
                break

        if not matched:
            # 无法切分，作为整体保留
            if remaining:
                result.append(remaining)
            break

    return result


def pinyin_to_t9(pinyin_syllables):
    """
    将拼音音节列表转换为 T9 数字序列
    例: ["ni", "hao"] -> "64" (n->6, i->4, h->4, a->2, o->6 -> 但实际 T9 取每个字母对应的数字)
    实际上 T9 是每个字母对应一个数字，所以 "ni hao" -> n=6,i=4,h=4,a=2,o=6 -> "64426"

    但在九键输入法中，通常的做法是：
    - 用户按数字键，系统将数字序列展开为可能的拼音组合
    - 所以我们需要建立 数字序列 -> 可能的拼音 -> 词语 的索引
    """
    digits = ''
    for syllable in pinyin_syllables:
        for ch in syllable:
            if ch in LETTER_TO_T9:
                digits += LETTER_TO_T9[ch]
    return digits


def generate_t9_prefixes(digits):
    """
    为 T9 数字序列生成所有可能的前缀索引
    例如 "64426" -> ["6", "64", "644", "6442", "64426"]

    这样在输入 "6" 时就能匹配到所有以 6 开头的词语
    """
    prefixes = []
    for i in range(1, len(digits) + 1):
        prefixes.append(digits[:i])
    return prefixes


def expand_t9_to_pinyin(digits):
    """
    将 T9 数字序列展开为所有可能的拼音组合
    例如 "64" -> ni, mi, li, pi, qi, xi 等

    这是一个复杂的组合问题，使用动态规划
    """
    if not digits:
        return []

    # dp[i] = 从位置 0 到 i 的所有可能拼音切分列表
    # 每个元素是 [音节列表]
    n = len(digits)
    dp = [[] for _ in range(n + 1)]
    dp[0] = [[]]  # 空串有一种切分方式：空列表

    for i in range(1, n + 1):
        # 尝试所有可能的音节长度（拼音最长6个字母）
        for length in range(1, min(7, i + 1)):
            start = i - length
            segment = digits[start:i]

            # 将数字段展开为可能的字母组合，检查是否是合法拼音
            possible_pinyins = digits_to_pinyin(segment)
            for pinyin in possible_pinyins:
                if pinyin in VALID_PINYIN_SET:
                    for prev_split in dp[start]:
                        dp[i].append(prev_split + [pinyin])

        # 限制结果数量防止爆炸
        if len(dp[i]) > 500:
            dp[i] = dp[i][:500]

    return dp[n]


def digits_to_pinyin(digits):
    """
    将一段数字转换为所有可能的拼音音节
    使用回溯法枚举所有字母组合
    """
    results = []

    def backtrack(index, current):
        if index == len(digits):
            if current:
                results.append(current)
            return

        digit = digits[index]
        if digit in T9_MAP:
            for letter in T9_MAP[digit]:
                backtrack(index + 1, current + letter)
        else:
            backtrack(index + 1, current)

    backtrack(0, "")
    return results


def process_dictionaries(input_dir, output_dir):
    """
    主处理函数：解析所有词典文件，生成索引
    """
    load_valid_pinyin()

    # 白霜词库的核心词典目录
    cn_dicts_dir = os.path.join(input_dir, 'cn_dicts')
    cn_dicts_cell_dir = os.path.join(input_dir, 'cn_dicts_cell')

    # 收集所有要解析的 .dict.yaml 文件
    dict_files = []

    # 主词典文件
    main_dict = os.path.join(input_dir, 'rime_frost.dict.yaml')
    if os.path.exists(main_dict):
        dict_files.append(main_dict)

    # 中文词典子目录
    for d in [cn_dicts_dir, cn_dicts_cell_dir, os.path.join(input_dir, 'cn_dicts_common')]:
        if os.path.isdir(d):
            for fname in sorted(os.listdir(d)):
                if fname.endswith('.dict.yaml'):
                    dict_files.append(os.path.join(d, fname))

    # 英文词典
    en_dicts_dir = os.path.join(input_dir, 'en_dicts')
    if os.path.isdir(en_dicts_dir):
        for fname in sorted(os.listdir(en_dicts_dir)):
            if fname.endswith('.dict.yaml'):
                dict_files.append(os.path.join(en_dicts_dir, fname))

    print(f"找到 {len(dict_files)} 个词典文件")

    # 解析所有词典
    all_entries = {}  # word -> {pinyin: str, freq: int}
    pinyin_index = defaultdict(list)  # pinyin_key -> [(word, freq), ...]
    t9_index = defaultdict(list)  # t9_key -> [(word, freq), ...]
    char_index = {}  # single char -> {pinyin: str, freq: int}

    total = 0
    for dict_file in dict_files:
        fname = os.path.basename(dict_file)
        print(f"  解析: {fname}")
        entries = parse_dict_yaml(dict_file)
        for word, code, weight in entries:
            if not word or not code:
                continue

            # 跳过包含非中文/非英文的词条（标点等）
            # 但保留中文和英文字符
            clean_word = word.strip()
            if not clean_word:
                continue

            # 去重：同一个词只保留最高词频
            if clean_word in all_entries:
                if weight > all_entries[clean_word]['freq']:
                    all_entries[clean_word]['freq'] = weight
                    all_entries[clean_word]['pinyin'] = code
            else:
                all_entries[clean_word] = {'pinyin': code, 'freq': weight}

            total += 1

        print(f"    累计词条: {len(all_entries)}")

    print(f"\n总计去重后词条: {len(all_entries)}")

    # ====== 体积优化参数 ======
    # 拼音索引：只收录 freq >= PINYIN_MIN_FREQ 的词条，每键最多 PINYIN_MAX_PER_KEY 条
    PINYIN_MIN_FREQ = 10
    PINYIN_MAX_PER_KEY = 20
    # T9 索引：只收录高频词条，前缀长度有限，每键少量条目（T9Engine 有动态展开兜底）
    T9_MIN_FREQ = 500
    T9_MAX_PREFIX_LEN = 6
    T9_MAX_PER_KEY = 5

    # 构建索引
    print(f"\n构建全拼索引 (freq >= {PINYIN_MIN_FREQ}, 每键最多 {PINYIN_MAX_PER_KEY} 条)...")
    pinyin_skipped = 0
    for word, info in all_entries.items():
        pinyin = info['pinyin']
        freq = info['freq']

        # 切分拼音
        syllables = split_pinyin(pinyin)
        if not syllables:
            continue

        # 全拼索引键：去掉空格的连续拼音，如 "nihao"
        pinyin_key = ''.join(syllables)

        # 按频率过滤
        if freq >= PINYIN_MIN_FREQ:
            pinyin_index[pinyin_key].append((word, freq))
        else:
            pinyin_skipped += 1

        # 单字索引（不过滤，保留全部单字）
        if len(word) == 1:
            if word not in char_index or freq > char_index[word]['freq']:
                char_index[word] = {'pinyin': syllables[0] if syllables else pinyin, 'freq': freq}

        # T9 索引（仅高频词，短前缀）
        if freq >= T9_MIN_FREQ:
            t9_digits = pinyin_to_t9(syllables)
            if t9_digits:
                for prefix_len in range(1, min(len(t9_digits) + 1, T9_MAX_PREFIX_LEN + 1)):
                    prefix = t9_digits[:prefix_len]
                    t9_index[prefix].append((word, freq))

    print(f"  拼音索引跳过低频词: {pinyin_skipped}")

    # 对每个索引项按词频排序
    print("排序索引...")
    for key in pinyin_index:
        pinyin_index[key].sort(key=lambda x: -x[1])
        pinyin_index[key] = pinyin_index[key][:PINYIN_MAX_PER_KEY]

    for key in t9_index:
        t9_index[key].sort(key=lambda x: -x[1])
        t9_index[key] = t9_index[key][:T9_MAX_PER_KEY]

    # 生成 essay.json (词频表，按频率排序)
    print("生成词频表...")
    essay = sorted(
        [(w, info['freq']) for w, info in all_entries.items()],
        key=lambda x: -x[1]
    )

    # 输出文件
    print(f"\n写入输出目录: {output_dir}")
    os.makedirs(output_dir, exist_ok=True)

    # 全拼索引
    print("  写入 pinyin_index.json ...")
    pinyin_data = {k: [{'w': w, 'f': f} for w, f in v] for k, v in pinyin_index.items()}
    with open(os.path.join(output_dir, 'pinyin_index.json'), 'w', encoding='utf-8') as f:
        json.dump(pinyin_data, f, ensure_ascii=False, separators=(',', ':'))

    # T9 索引
    print("  写入 t9_index.json ...")
    t9_data = {k: [{'w': w, 'f': f} for w, f in v] for k, v in t9_index.items()}
    with open(os.path.join(output_dir, 't9_index.json'), 'w', encoding='utf-8') as f:
        json.dump(t9_data, f, ensure_ascii=False, separators=(',', ':'))

    # 单字索引
    print("  写入 char_index.json ...")
    with open(os.path.join(output_dir, 'char_index.json'), 'w', encoding='utf-8') as f:
        json.dump(char_index, f, ensure_ascii=False, separators=(',', ':'))

    # 词频表
    print("  写入 essay.json ...")
    essay_data = [{'w': w, 'f': f} for w, f in essay[:20000]]  # 取前2万高频词
    with open(os.path.join(output_dir, 'essay.json'), 'w', encoding='utf-8') as f:
        json.dump(essay_data, f, ensure_ascii=False, separators=(',', ':'))

    # 统计信息
    stats = {
        'total_words': len(all_entries),
        'pinyin_keys': len(pinyin_index),
        't9_keys': len(t9_index),
        'char_count': len(char_index),
    }
    print(f"\n处理完成!")
    print(f"  总词条数: {stats['total_words']}")
    print(f"  全拼索引键数: {stats['pinyin_keys']}")
    print(f"  T9索引键数: {stats['t9_keys']}")
    print(f"  单字数: {stats['char_count']}")

    with open(os.path.join(output_dir, 'stats.json'), 'w', encoding='utf-8') as f:
        json.dump(stats, f, ensure_ascii=False, indent=2)


def main():
    parser = argparse.ArgumentParser(description='白霜词库处理脚本')
    parser.add_argument('--input', '-i', required=True,
                        help='rime-frost 仓库根目录路径')
    parser.add_argument('--output', '-o', required=True,
                        help='输出目录路径')
    args = parser.parse_args()

    if not os.path.isdir(args.input):
        print(f"错误: 输入目录不存在: {args.input}")
        sys.exit(1)

    process_dictionaries(args.input, args.output)


if __name__ == '__main__':
    main()
