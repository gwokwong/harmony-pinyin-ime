/**
 * Models.ets
 * 鸿蒙拼音输入法 - 数据模型定义
 */

import { Constants } from '../utils/Constants';

/**
 * 词典词条
 */
export interface DictEntry {
  /** 词语 */
  w: string;
  /** 词频 */
  f: number;
}

/**
 * 词典索引数据结构
 */
export interface PinyinIndex {
  [key: string]: DictEntry[];
}

/**
 * 单字索引
 */
export interface CharIndex {
  [char: string]: {
    pinyin: string;
    freq: number;
  };
}

/**
 * 候选词
 */
export interface Candidate {
  /** 词语 */
  word: string;
  /** 拼音 */
  pinyin: string;
  /** 词频 */
  freq: number;
  /** 匹配的拼音长度（用于高亮显示） */
  matchedLength: number;
}

/**
 * 按键定义
 */
export interface KeyDef {
  /** 主标签 */
  label: string;
  /** 副标签（T9键的字母提示） */
  subLabel?: string;
  /** 按键值 */
  value: string;
  /** 按键类型 */
  type: number;
  /** 按键宽度权重（默认1） */
  width: number;
  /** 按键颜色类型: 0=普通, 1=特殊功能键, 2=强调 */
  colorType: number;
}

/**
 * 输入法面板配置
 */
export interface PanelConfig {
  type: number;
  flag: number;
}

/**
 * 搜索结果
 */
export interface SearchResult {
  /** 候选词列表 */
  candidates: Candidate[];
  /** 精确匹配的候选词 */
  exactMatches: Candidate[];
  /** 模糊匹配的候选词 */
  fuzzyMatches: Candidate[];
}

/**
 * 输入状态
 */
export interface InputState {
  /** 当前输入的拼音串 */
  inputBuffer: string;
  /** 已确认上屏的文本 */
  committedText: string;
  /** 当前键盘模式 */
  keyboardMode: number;
  /** 是否大写 */
  isUpperCase: boolean;
  /** 是否双击Shift锁定大写 */
  isCapsLock: boolean;
  /** 是否在拼音输入模式 */
  isPinyinMode: boolean;
  /** 候选词列表 */
  candidates: Candidate[];
  /** 当前选中的候选词索引 */
  candidateIndex: number;
  /** 候选词当前页 */
  candidatePage: number;
}

/**
 * 创建默认输入状态
 */
export function createDefaultInputState(): InputState {
  return {
    inputBuffer: '',
    committedText: '',
    keyboardMode: Constants.MODE_QWERTY_26,
    isUpperCase: false,
    isCapsLock: false,
    isPinyinMode: true,
    candidates: [],
    candidateIndex: 0,
    candidatePage: 0,
  };
}

