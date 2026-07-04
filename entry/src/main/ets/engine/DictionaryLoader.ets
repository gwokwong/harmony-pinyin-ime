/**
 * DictionaryLoader.ets
 * 鸿蒙拼音输入法 - 词典加载器
 *
 * 从 rawfile 资源目录加载白霜词库处理后的 JSON 索引文件
 */

import { common } from '@kit.AbilityKit';
import { resourceManager } from '@kit.LocalizationKit';
import { util } from '@kit.ArkTS';
import { PinyinIndex, CharIndex, DictEntry } from '../models/Models';

/**
 * 词典统计信息
 */
export interface DictStats {
  pinyinKeys: number;
  t9Keys: number;
  charCount: number;
  essayCount: number;
}

export class DictionaryLoader {
  private static instance: DictionaryLoader | null = null;
  private context: common.Context | null = null;

  // 词典索引数据
  private pinyinIndex: PinyinIndex = {};
  private t9Index: PinyinIndex = {};
  private charIndex: CharIndex = {};
  private essayList: DictEntry[] = [];

  private loaded: boolean = false;
  private loading: boolean = false;

  private constructor() {}

  static getInstance(): DictionaryLoader {
    if (!DictionaryLoader.instance) {
      DictionaryLoader.instance = new DictionaryLoader();
    }
    return DictionaryLoader.instance;
  }

  /**
   * 初始化词典加载器
   */
  setContext(context: common.Context): void {
    this.context = context;
  }

  /**
   * 异步加载所有词典文件
   */
  async loadAll(): Promise<void> {
    if (this.loaded || this.loading) {
      return;
    }
    this.loading = true;

    try {
      console.info('DictionaryLoader: 开始加载词典...');

      const resourceMgr = this.context?.resourceManager;
      if (!resourceMgr) {
        console.error('DictionaryLoader: ResourceManager 不可用');
        return;
      }

      // 并行加载所有词典文件
      const [pinyinData, t9Data, charData, essayData] = await Promise.all([
        this.loadJsonFromRawfile(resourceMgr, 'pinyin_index.json'),
        this.loadJsonFromRawfile(resourceMgr, 't9_index.json'),
        this.loadJsonFromRawfile(resourceMgr, 'char_index.json'),
        this.loadJsonFromRawfile(resourceMgr, 'essay.json'),
      ]);

      this.pinyinIndex = pinyinData as PinyinIndex;
      this.t9Index = t9Data as PinyinIndex;
      this.charIndex = charData as CharIndex;
      this.essayList = essayData as DictEntry[];

      const pinyinCount = Object.keys(this.pinyinIndex).length;
      const t9Count = Object.keys(this.t9Index).length;
      const charCount = Object.keys(this.charIndex).length;

      console.info(`DictionaryLoader: 词典加载完成 - 全拼索引:${pinyinCount}键, T9索引:${t9Count}键, 单字:${charCount}`);

      this.loaded = true;
    } catch (error) {
      console.error(`DictionaryLoader: 加载失败 - ${JSON.stringify(error)}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 从 rawfile 读取 JSON 文件
   */
  private async loadJsonFromRawfile(
    resourceMgr: resourceManager.ResourceManager,
    filename: string
  ): Promise<Object> {
    try {
      const buffer = await resourceMgr.getRawFileContent(filename);
      const textDecoder = new util.TextDecoder('utf-8');
      const text = textDecoder.decodeToString(buffer);
      return JSON.parse(text);
    } catch (error) {
      console.error(`DictionaryLoader: 加载 ${filename} 失败 - ${JSON.stringify(error)}`);
      return {};
    }
  }

  /**
   * 获取全拼索引
   */
  getPinyinIndex(): PinyinIndex {
    return this.pinyinIndex;
  }

  /**
   * 获取 T9 索引
   */
  getT9Index(): PinyinIndex {
    return this.t9Index;
  }

  /**
   * 获取单字索引
   */
  getCharIndex(): CharIndex {
    return this.charIndex;
  }

  /**
   * 获取词频表
   */
  getEssayList(): DictEntry[] {
    return this.essayList;
  }

  /**
   * 词典是否已加载
   */
  isLoaded(): boolean {
    return this.loaded;
  }

  /**
   * 词典是否正在加载
   */
  isLoading(): boolean {
    return this.loading;
  }

  /**
   * 获取词典统计信息
   */
  getStats(): DictStats {
    return {
      pinyinKeys: Object.keys(this.pinyinIndex).length,
      t9Keys: Object.keys(this.t9Index).length,
      charCount: Object.keys(this.charIndex).length,
      essayCount: this.essayList.length,
    } as DictStats;
  }
}
