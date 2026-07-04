/**
 * T9Engine.ets
 * 鸿蒙拼音输入法 - T9九键搜索引擎
 *
 * 核心功能：
 * 1. 将数字键序列展开为可能的拼音组合
 * 2. 在 T9 索引中查找候选词
 * 3. 支持精确匹配和前缀匹配
 * 4. 按词频排序返回候选列表
 */

import { DictionaryLoader } from './DictionaryLoader';
import { Candidate, DictEntry, PinyinIndex } from '../models/Models';
import { Constants, T9KeyMap } from '../utils/Constants';
import { PinyinEngine } from './PinyinEngine';

export class T9Engine {
  private dictLoader: DictionaryLoader;
  private t9Index: PinyinIndex = {};
  private pinyinEngine: PinyinEngine;

  constructor() {
    this.dictLoader = DictionaryLoader.getInstance();
    this.pinyinEngine = new PinyinEngine();
  }

  /**
   * 初始化引擎
   */
  async init(): Promise<void> {
    if (!this.dictLoader.isLoaded()) {
      await this.dictLoader.loadAll();
    }
    this.t9Index = this.dictLoader.getT9Index();
    await this.pinyinEngine.init();
  }

  /**
   * 搜索候选词
   * @param digits 用户输入的数字序列（如 "64"）
   * @returns 候选词列表
   */
  search(digits: string): Candidate[] {
    if (!digits || digits.length === 0) {
      return [];
    }

    // 只保留 2-9 的数字
    const cleanDigits = digits.replace(/[^2-9]/g, '');
    if (cleanDigits.length === 0) {
      return [];
    }

    const candidates: Candidate[] = [];
    const seenWords = new Set<string>();

    // 策略1: 在 T9 索引中精确匹配
    this.addCandidatesFromT9Key(cleanDigits, cleanDigits.length, candidates, seenWords);

    // 策略2: 展开数字为可能的拼音，在拼音索引中查找
    const pinyinCombinations = this.expandDigitsToPinyin(cleanDigits);
    for (const pinyin of pinyinCombinations) {
      this.addCandidatesFromPinyinKey(pinyin, cleanDigits.length, candidates, seenWords);
    }

    // 策略3: T9 前缀匹配（用户可能还在输入）
    this.addT9PrefixCandidates(cleanDigits, candidates, seenWords);

    // 策略4: 尝试不同切分点的前缀匹配
    this.searchWithPartialT9Match(cleanDigits, candidates, seenWords);

    // 按词频和匹配长度排序
    candidates.sort((a, b) => {
      if (a.matchedLength !== b.matchedLength) {
        return b.matchedLength - a.matchedLength;
      }
      return b.freq - a.freq;
    });

    return candidates.slice(0, Constants.MAX_CANDIDATES);
  }

  /**
   * 从 T9 索引键添加候选词
   */
  private addCandidatesFromT9Key(
    key: string,
    matchedLength: number,
    candidates: Candidate[],
    seenWords: Set<string>
  ): void {
    const entries = this.t9Index[key];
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
   * 从拼音索引键添加候选词
   */
  private addCandidatesFromPinyinKey(
    key: string,
    matchedLength: number,
    candidates: Candidate[],
    seenWords: Set<string>
  ): void {
    const pinyinIndex = this.dictLoader.getPinyinIndex();
    const entries = pinyinIndex[key];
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
   * T9 前缀匹配
   */
  private addT9PrefixCandidates(
    prefix: string,
    candidates: Candidate[],
    seenWords: Set<string>
  ): void {
    let count = 0;
    for (const key in this.t9Index) {
      if (key.startsWith(prefix) && key !== prefix) {
        const entries = this.t9Index[key];
        if (entries) {
          for (const entry of entries) {
            if (!seenWords.has(entry.w)) {
              seenWords.add(entry.w);
              candidates.push({
                word: entry.w,
                pinyin: key,
                freq: entry.f,
                matchedLength: prefix.length,
              });
              count++;
              if (count >= 15) break;
            }
          }
        }
      }
      if (count >= 15) break;
    }
  }

  /**
   * 部分匹配搜索
   * 尝试用前几个数字匹配的词语 + 剩余数字的前缀匹配
   */
  private searchWithPartialT9Match(
    digits: string,
    candidates: Candidate[],
    seenWords: Set<string>
  ): void {
    // 从后往前尝试不同切分点
    for (let splitPoint = digits.length - 1; splitPoint >= 1; splitPoint--) {
      const exactPart = digits.substring(0, splitPoint);
      const remainingPart = digits.substring(splitPoint);

      // 前半部分精确匹配
      this.addCandidatesFromT9Key(exactPart, exactPart.length, candidates, seenWords);

      // 前半部分 + 剩余前缀匹配
      const fullPrefix = exactPart + remainingPart;
      this.addT9PrefixCandidates(fullPrefix, candidates, seenWords);

      if (candidates.length >= Constants.MAX_CANDIDATES) break;
    }
  }

  /**
   * 将数字序列展开为所有可能的拼音组合
   * 使用动态规划
   *
   * @param digits 数字序列（如 "64"）
   * @returns 所有可能的拼音字符串列表（如 ["ni", "mi", "li", ...]）
   */
  expandDigitsToPinyin(digits: string): string[] {
    if (!digits || digits.length === 0) {
      return [];
    }

    const n = digits.length;
    // dp[i] = 从位置 0 到 i 的所有可能拼音字符串列表
    // 注意：ArkTS 不支持 Array(n).fill().map() 模式，使用显式循环
    const dp: string[][] = [];
    for (let i = 0; i <= n; i++) {
      if (i === 0) {
        dp.push(['']);
      } else {
        dp.push([]);
      }
    }

    for (let i = 1; i <= n; i++) {
      // 尝试所有可能的音节长度（1-6个字母）
      const maxLen = Math.min(6, i);
      for (let len = 1; len <= maxLen; len++) {
        const start = i - len;
        const segment = digits.substring(start, i);

        // 将数字段展开为可能的字母组合
        const possiblePinyins = this.digitsToLetters(segment);

        for (const pinyin of possiblePinyins) {
          // 检查是否是合法拼音
          if (this.isValidPinyin(pinyin)) {
            for (const prev of dp[start]) {
              dp[i].push(prev + pinyin);
            }
          }
        }
      }

      // 限制结果数量防止爆炸
      if (dp[i].length > 200) {
        dp[i] = dp[i].slice(0, 200);
      }
    }

    // 去重（ArkTS 不支持 [...new Set()] 语法，使用 forEach）
    const result: string[] = [];
    const seenSet = new Set<string>();
    for (const item of dp[n]) {
      if (!seenSet.has(item)) {
        seenSet.add(item);
        result.push(item);
      }
    }
    return result;
  }

  /**
   * 将数字段展开为所有可能的字母组合
   * 回溯法
   */
  private digitsToLetters(digits: string): string[] {
    const results: string[] = [];

    const backtrack = (index: number, current: string) => {
      if (index === digits.length) {
        if (current) {
          results.push(current);
        }
        return;
      }

      const digit = digits.charAt(index);
      const letters = T9KeyMap.getLettersForDigit(digit);
      if (letters.length > 0) {
        for (let li = 0; li < letters.length; li++) {
          backtrack(index + 1, current + letters.charAt(li));
        }
      } else {
        backtrack(index + 1, current);
      }
    };

    backtrack(0, '');
    return results;
  }

  /**
   * 检查是否是合法拼音
   * 将字符串切分为音节后，验证每个音节都是合法拼音
   */
  private isValidPinyin(pinyin: string): boolean {
    const syllables = this.pinyinEngine.splitPinyin(pinyin);
    if (syllables.length === 0) {
      return false;
    }
    // 切分结果拼接后必须与原字符串一致
    if (syllables.join('') !== pinyin) {
      return false;
    }
    // 每个音节都必须是合法拼音（防止 splitPinyin 的单字符回退导致误判）
    for (const syllable of syllables) {
      if (!this.pinyinEngine.isValidSyllable(syllable)) {
        return false;
      }
    }
    return true;
  }

}
