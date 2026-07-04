/**
 * Constants.ets
 * 鸿蒙拼音输入法 - 全局常量定义
 */

export class Constants {
  // 键盘模式
  static readonly MODE_QWERTY_26: number = 0;  // 26键全拼
  static readonly MODE_T9_9: number = 1;        // 9键T9
  static readonly MODE_ENGLISH: number = 2;     // 英文26键
  static readonly MODE_SYMBOL: number = 3;      // 符号键盘
  static readonly MODE_NUMBER: number = 4;      // 数字键盘

  // 键盘面板类型
  static readonly PANEL_TYPE_SOFT_KEYBOARD: number = 0;
  static readonly PANEL_TYPE_STATUS_BAR: number = 1;

  // 候选词最大显示数量
  static readonly MAX_CANDIDATES: number = 50;

  // 候选词栏单页显示数量
  static readonly CANDIDATES_PER_PAGE: number = 30;

  // 词典文件名
  static readonly DICT_PINYIN: string = 'pinyin_index.json';
  static readonly DICT_T9: string = 't9_index.json';
  static readonly DICT_CHAR: string = 'char_index.json';
  static readonly DICT_ESSAY: string = 'essay.json';

  // 键盘尺寸 (vp)
  static readonly KEYBOARD_HEIGHT_26: number = 280;
  static readonly KEYBOARD_HEIGHT_9: number = 280;
  static readonly KEYBOARD_HEIGHT_SYMBOL: number = 320;
  static readonly KEYBOARD_HEIGHT_NUMBER: number = 240;
  static readonly CANDIDATE_BAR_HEIGHT: number = 44;

  // 按键尺寸
  static readonly KEY_HEIGHT: number = 48;
  static readonly KEY_MARGIN: number = 3;
  static readonly KEY_RADIUS: number = 8;

  // 颜色
  static readonly COLOR_BG: string = '#E8E8E8';
  static readonly COLOR_KEY_BG: string = '#FFFFFF';
  static readonly COLOR_KEY_BG_SPECIAL: string = '#BABABA';
  static readonly COLOR_KEY_BG_ACTIVE: string = '#4A90D9';
  static readonly COLOR_KEY_TEXT: string = '#000000';
  static readonly COLOR_KEY_TEXT_SPECIAL: string = '#333333';
  static readonly COLOR_CANDIDATE_BG: string = '#FFFFFF';
  static readonly COLOR_CANDIDATE_TEXT: string = '#333333';
  static readonly COLOR_CANDIDATE_HIGHLIGHT: string = '#4A90D9';
  static readonly COLOR_DIVIDER: string = '#D0D0D0';

  // 字体大小
  static readonly FONT_KEY: number = 18;
  static readonly FONT_KEY_SPECIAL: number = 14;
  static readonly FONT_CANDIDATE: number = 16;
  static readonly FONT_PINYIN_DISPLAY: number = 14;

  // 按键类型
  static readonly KEY_TYPE_CHAR: number = 0;      // 普通字符键
  static readonly KEY_TYPE_SHIFT: number = 1;      // Shift键
  static readonly KEY_TYPE_DELETE: number = 2;     // 删除键
  static readonly KEY_TYPE_ENTER: number = 3;      // 回车键
  static readonly KEY_TYPE_MODE: number = 4;       // 模式切换键
  static readonly KEY_TYPE_SPACE: number = 5;      // 空格键
  static readonly KEY_TYPE_SYMBOL: number = 6;     // 符号键
  static readonly KEY_TYPE_SWITCH: number = 7;     // 键盘切换键(26键/9键)
  static readonly KEY_TYPE_LANG: number = 8;       // 中/英文切换键
  static readonly KEY_TYPE_NUMBER: number = 9;     // 数字键盘切换键
  static readonly KEY_TYPE_BACK: number = 10;      // 返回主键盘键
  static readonly KEY_TYPE_SYMBOL_TAB: number = 11; // 符号分类切换
}

/**
 * T9 九键映射
 * 数字键 -> 对应字母
 */
export class T9KeyMap {
  static readonly MAP: Record<string, string> = {
    '2': 'abc',
    '3': 'def',
    '4': 'ghi',
    '5': 'jkl',
    '6': 'mno',
    '7': 'pqrs',
    '8': 'tuv',
    '9': 'wxyz',
  };

  static readonly LETTERS: Record<string, string> = {
    'a': '2', 'b': '2', 'c': '2',
    'd': '3', 'e': '3', 'f': '3',
    'g': '4', 'h': '4', 'i': '4',
    'j': '5', 'k': '5', 'l': '5',
    'm': '6', 'n': '6', 'o': '6',
    'p': '7', 'q': '7', 'r': '7', 's': '7',
    't': '8', 'u': '8', 'v': '8',
    'w': '9', 'x': '9', 'y': '9', 'z': '9',
  };

  static getDigitForLetter(letter: string): string {
    return T9KeyMap.LETTERS[letter.toLowerCase()] || '';
  }

  static getLettersForDigit(digit: string): string {
    return T9KeyMap.MAP[digit] || '';
  }
}
