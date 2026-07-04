/**
 * PinyinEngine.ets
 * 鸿蒙拼音输入法 - 全拼搜索引擎 (26键)
 *
 * 核心功能：
 * 1. 根据用户输入的拼音串搜索候选词
 * 2. 支持精确匹配和前缀匹配
 * 3. 支持多音节切分和模糊匹配
 * 4. 按词频排序返回候选列表
 */

import { DictionaryLoader } from './DictionaryLoader';
import { Candidate, DictEntry, PinyinIndex } from '../models/Models';
import { Constants } from '../utils/Constants';

// 合法拼音音节集合
const VALID_PINYIN: Set<string> = new Set([
  'a', 'ai', 'an', 'ang', 'ao',
  'ba', 'bai', 'ban', 'bang', 'bao', 'bei', 'ben', 'beng', 'bi', 'bian',
  'biao', 'bie', 'bin', 'bing', 'bo', 'bu',
  'pa', 'pai', 'pan', 'pang', 'pao', 'pei', 'pen', 'peng', 'pi', 'pian',
  'piao', 'pie', 'pin', 'ping', 'po', 'pou', 'pu',
  'ma', 'mai', 'man', 'mang', 'mao', 'me', 'mei', 'men', 'meng', 'mi',
  'mian', 'miao', 'mie', 'min', 'ming', 'miu', 'mo', 'mou', 'mu',
  'fa', 'fan', 'fang', 'fei', 'fen', 'feng', 'fo', 'fou', 'fu',
  'da', 'dai', 'dan', 'dang', 'dao', 'de', 'dei', 'den', 'deng', 'di',
  'dian', 'diao', 'die', 'ding', 'diu', 'dong', 'dou', 'du', 'duan',
  'dui', 'dun', 'duo',
  'ta', 'tai', 'tan', 'tang', 'tao', 'te', 'teng', 'ti', 'tian', 'tiao',
  'tie', 'ting', 'tong', 'tou', 'tu', 'tuan', 'tui', 'tun', 'tuo',
  'na', 'nai', 'nan', 'nang', 'nao', 'ne', 'nei', 'nen', 'neng', 'ni',
  'nian', 'niang', 'niao', 'nie', 'nin', 'ning', 'niu', 'nong', 'nou',
  'nu', 'nuan', 'nuo', 'nv', 'nve',
  'la', 'lai', 'lan', 'lang', 'lao', 'le', 'lei', 'leng', 'li', 'lia',
  'lian', 'liang', 'liao', 'lie', 'lin', 'ling', 'liu', 'lo', 'long',
  'lou', 'lu', 'luan', 'lun', 'luo', 'lv', 'lve',
  'ga', 'gai', 'gan', 'gang', 'gao', 'ge', 'gei', 'gen', 'geng', 'gong',
  'gou', 'gu', 'gua', 'guai', 'guan', 'guang', 'gui', 'gun', 'guo',
  'ka', 'kai', 'kan', 'kang', 'kao', 'ke', 'kei', 'ken', 'keng', 'kong',
  'kou', 'ku', 'kua', 'kuai', 'kuan', 'kuang', 'kui', 'kun', 'kuo',
  'ha', 'hai', 'han', 'hang', 'hao', 'he', 'hei', 'hen', 'heng', 'hong',
  'hou', 'hu', 'hua', 'huai', 'huan', 'huang', 'hui', 'hun', 'huo',
  'ji', 'jia', 'jian', 'jiang', 'jiao', 'jie', 'jin', 'jing', 'jiong',
  'jiu', 'ju', 'juan', 'jue', 'jun',
  'qi', 'qia', 'qian', 'qiang', 'qiao', 'qie', 'qin', 'qing', 'qiong',
  'qiu', 'qu', 'quan', 'que', 'qun',
  'xi', 'xia', 'xian', 'xiang', 'xiao', 'xie', 'xin', 'xing', 'xiong',
  'xiu', 'xu', 'xuan', 'xue', 'xun',
  'zha', 'zhai', 'zhan', 'zhang', 'zhao', 'zhe', 'zhei', 'zhen', 'zheng',
  'zhi', 'zhong', 'zhou', 'zhu', 'zhua', 'zhuai', 'zhuan', 'zhuang',
  'zhui', 'zhun', 'zhuo',
  'cha', 'chai', 'chan', 'chang', 'chao', 'che', 'chen', 'cheng', 'chi',
  'chong', 'chou', 'chu', 'chua', 'chuai', 'chuan', 'chuang', 'chui',
  'chun', 'chuo',
  'sha', 'shai', 'shan', 'shang', 'shao', 'she', 'shei', 'shen', 'sheng',
  'shi', 'shou', 'shu', 'shua', 'shuai', 'shuan', 'shuang', 'shui',
  'shun', 'shuo',
  'ran', 'rang', 'rao', 're', 'ren', 'reng', 'ri', 'rong', 'rou', 'ru',
  'rua', 'ruan', 'rui', 'run', 'ruo',
  'za', 'zai', 'zan', 'zang', 'zao', 'ze', 'zei', 'zen', 'zeng',
  'zong', 'zou', 'zu', 'zuan', 'zui', 'zun', 'zuo',
  'ca', 'cai', 'can', 'cang', 'cao', 'ce', 'cen', 'ceng',
  'cong', 'cou', 'cu', 'cuan', 'cui', 'cun', 'cuo',
  'sa', 'sai', 'san', 'sang', 'sao', 'se', 'sen', 'seng',
  'song', 'sou', 'su', 'suan', 'sui', 'sun', 'suo',
  'ya', 'yan', 'yang', 'yao', 'ye', 'yi', 'yin', 'ying', 'yo', 'yong',
  'you', 'yu', 'yuan', 'yue', 'yun',
  'wa', 'wai', 'wan', 'wang', 'wei', 'wen', 'weng', 'wo', 'wu',
  'e', 'ei', 'en', 'eng', 'er', 'o', 'ou', 'n', 'ng', 'm', 'hm', 'hng',
]);

export class PinyinEngine {
  private dictLoader: DictionaryLoader;
  private pinyinIndex: PinyinIndex = {};

  constructor() {
    this.dictLoader = DictionaryLoader.getInstance();
  }

  /**
   * 初始化引擎（确保词典已加载）
   */
  async init(): Promise<void> {
    if (!this.dictLoader.isLoaded()) {
      await this.dictLoader.loadAll();
    }
    this.pinyinIndex = this.dictLoader.getPinyinIndex();
  }

  /**
   * 搜索候选词
   * @param input 用户输入的拼音串（如 "nihao"）
   * @returns 候选词列表
   */
  search(input: string): Candidate[] {
    if (!input || input.length === 0) {
      return [];
    }

    const lowerInput = input.toLowerCase().trim();
    const candidates: Candidate[] = [];
    const seenWords = new Set<string>();

    // 策略1: 精确匹配完整拼音串
    this.addCandidatesFromKey(lowerInput, lowerInput.length, candidates, seenWords);

    // 策略2: 尝试拼音切分后的精确匹配
    const syllables = this.splitPinyin(lowerInput);
    if (syllables.length > 0) {
      const joinedKey = syllables.join('');
      if (joinedKey !== lowerInput) {
        this.addCandidatesFromKey(joinedKey, joinedKey.length, candidates, seenWords);
      }

      // 策略3: 前缀匹配 - 用户可能还在继续输入
      // 尝试已完成的音节 + 剩余部分作为前缀
      this.searchWithPartialMatch(syllables, candidates, seenWords);
    }

    // 策略4: 纯前缀匹配
    this.addPrefixCandidates(lowerInput, candidates, seenWords);

    // 策略5: 单字匹配（输入是单音节时）
    if (syllables.length === 1) {
      this.addSingleCharCandidates(syllables[0], candidates, seenWords);
    }

    // 按词频和匹配长度排序
    candidates.sort((a, b) => {
      // 优先精确匹配
      if (a.matchedLength !== b.matchedLength) {
        return b.matchedLength - a.matchedLength;
      }
      // 同匹配长度按词频排序
      return b.freq - a.freq;
    });

    return candidates.slice(0, Constants.MAX_CANDIDATES);
  }

  /**
   * 从索引键添加候选词
   */
  private addCandidatesFromKey(
    key: string,
    matchedLength: number,
    candidates: Candidate[],
    seenWords: Set<string>
  ): void {
    const entries = this.pinyinIndex[key];
    if (entries) {
      for (const entry of entries) {
        if (!seenWords.has(entry.w)) {
          seenWords.add(entry.w);
          candidates.push({
            word: entry.w,
            pinyin: key,
            freq: entry.f,
            matchedLength: matchedLength,
          });
        }
      }
    }
  }

  /**
   * 部分匹配搜索
   * 尝试用已完成的音节匹配词库，剩余部分作为前缀
   */
  private searchWithPartialMatch(
    syllables: string[],
    candidates: Candidate[],
    seenWords: Set<string>
  ): void {
    // 尝试不同切分点：前 N 个完整音节精确匹配 + 剩余部分前缀匹配
    for (let splitPoint = syllables.length - 1; splitPoint >= 1; splitPoint--) {
      const exactPart = syllables.slice(0, splitPoint).join('');
      const remainingPart = syllables.slice(splitPoint).join('');

      // 用前半部分精确匹配
      const exactEntries = this.pinyinIndex[exactPart];
      if (exactEntries) {
        for (const entry of exactEntries) {
          if (!seenWords.has(entry.w)) {
            seenWords.add(entry.w);
            candidates.push({
              word: entry.w,
              pinyin: exactPart,
              freq: entry.f,
              matchedLength: exactPart.length,
            });
          }
        }
      }

      // 用前半部分 + 剩余前缀匹配
      const prefix = exactPart + remainingPart;
      this.addPrefixCandidates(prefix, candidates, seenWords, exactPart.length);
    }
  }

  /**
   * 添加前缀匹配的候选词
   */
  private addPrefixCandidates(
    prefix: string,
    candidates: Candidate[],
    seenWords: Set<string>,
    customMatchLength?: number
  ): void {
    const matchLen = customMatchLength ?? prefix.length;

    // 遍历索引，找前缀匹配的键
    // 注意：对于大词典，这里应该用 Trie 树优化
    // 当前实现为简化版，直接遍历
    let count = 0;
    for (const key in this.pinyinIndex) {
      if (key.startsWith(prefix) && key !== prefix) {
        const entries = this.pinyinIndex[key];
        if (entries) {
          for (const entry of entries) {
            if (!seenWords.has(entry.w)) {
              seenWords.add(entry.w);
              candidates.push({
                word: entry.w,
                pinyin: key,
                freq: entry.f,
                matchedLength: matchLen,
              });
              count++;
              if (count >= 20) break;
            }
          }
        }
      }
      if (count >= 20) break;
    }
  }

  /**
   * 添加单字候选词
   */
  private addSingleCharCandidates(
    pinyin: string,
    candidates: Candidate[],
    seenWords: Set<string>
  ): void {
    const charIndex = this.dictLoader.getCharIndex();
    for (const char in charIndex) {
      const info = charIndex[char];
      if (info.pinyin === pinyin && !seenWords.has(char)) {
        seenWords.add(char);
        candidates.push({
          word: char,
          pinyin: pinyin,
          freq: info.freq,
          matchedLength: pinyin.length,
        });
      }
    }
  }

  /**
   * 拼音切分
   * 将连续拼音串切分为独立音节
   * 如 "nihao" -> ["ni", "hao"]
   *    "zhangsan" -> ["zhang", "san"]
   */
  splitPinyin(input: string): string[] {
    if (!input || input.length === 0) {
      return [];
    }

    const result: string[] = [];
    let remaining = input.toLowerCase();

    while (remaining.length > 0) {
      let matched = false;

      // 尝试最长匹配（拼音最长6个字符）
      const maxLen = Math.min(6, remaining.length);
      for (let len = maxLen; len >= 1; len--) {
        const candidate = remaining.substring(0, len);
        if (VALID_PINYIN.has(candidate)) {
          result.push(candidate);
          remaining = remaining.substring(len);
          matched = true;
          break;
        }
      }

      if (!matched) {
        // 无法切分，跳过一个字符
        result.push(remaining.substring(0, 1));
        remaining = remaining.substring(1);
      }
    }

    return result;
  }

  /**
   * 获取拼音切分结果（带空格显示）
   */
  getSplittedDisplay(input: string): string {
    const syllables = this.splitPinyin(input);
    return syllables.join(' ');
  }

  /**
   * 判断是否是合法拼音开头
   */
  isValidPinyinPrefix(input: string): boolean {
    if (!input || input.length === 0) {
      return false;
    }
    const lower = input.toLowerCase();

    // 检查是否是某个合法拼音的前缀
    for (const pinyin of VALID_PINYIN) {
      if (pinyin.startsWith(lower) || lower.startsWith(pinyin)) {
        return true;
      }
    }
    return false;
  }

  /**
   * 判断单个字符串是否是合法的拼音音节
   * 供 T9Engine 调用，验证展开后的拼音组合
   */
  isValidSyllable(syllable: string): boolean {
    return VALID_PINYIN.has(syllable.toLowerCase());
  }
}
