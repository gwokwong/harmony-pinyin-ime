/**
 * SymbolKeyboard.ets
 * 鸿蒙拼音输入法 - 符号键盘
 *
 * 布局：
 *   第1行: 分类Tab（常用 | 中文 | 英文 | 数学 | 特殊）
 *   第2~7行: 符号网格（6列 x 6行）
 *   第8行: 返回 | 123 | 空格 | 换行
 */

import { KeyDef } from '../models/Models';
import { Constants } from '../utils/Constants';
import { KeyboardKey } from './KeyboardKey';

@Component
export struct SymbolKeyboard {
  onKeyPress: (key: KeyDef) => void = () => {};
  @State currentTab: number = 0;

  // 符号分类
  private tabs: string[] = ['常用', '中文', '英文', '数学', '特殊'];

  // 各分类的符号列表
  private symbolData: string[][] = [
    // 常用标点
    ['，', '。', '、', '；', '：', '？', '！', '…', '—', '～', '·', '』', '『', '「', '」', '【', '】', '（', '）', '《', '》', '"', '"', '\'', '\'', '＜', '＞', '＝', '＋', '－', '×', '÷', '℃', '°', '‰', '％'],
    // 中文标点
    ['〈', '〉', '〔', '〕', '〖', '〗', '〘', '〙', '〚', '〛', '〝', '〞', '〟', '〠', '﹁', '﹂', '﹃', '﹄', '︵', '︶', '︷', '︸', '︹', '︺', '︻', '︼', '︽', '︾', '︿', '﹀', '﹇', '﹈', '﹍', '﹎', '﹏', '＿'],
    // 英文标点
    [',', '.', ';', ':', '?', '!', '"', '\'', '`', '~', '@', '#', '$', '%', '^', '&', '*', '(', ')', '-', '_', '+', '=', '[', ']', '{', '}', '|', '\\', '/', '<', '>', '§', '¶', '•', '·'],
    // 数学符号
    ['＋', '－', '×', '÷', '＝', '≠', '≈', '≡', '≤', '≥', '±', '∓', '∞', '√', '∛', '∝', '∑', '∏', '∫', '∮', 'π', '∂', '∇', 'Δ', 'α', 'β', 'γ', 'θ', 'λ', 'μ', 'σ', 'φ', 'ω', '∈', '∉', '∀'],
    // 特殊符号
    ['★', '☆', '♠', '♥', '♦', '♣', '♪', '♫', '♬', '◆', '◇', '○', '●', '△', '▲', '▽', '▼', '□', '■', '◎', '⊙', '⊕', '⊗', '※', '✓', '✗', '✦', '✧', '✪', '✿', '❀', '❁', '❂', '❃', '❄', '❅'],
  ];

  private makeSymbolKey(symbol: string): KeyDef {
    return {
      label: symbol,
      value: symbol,
      type: Constants.KEY_TYPE_CHAR,
      width: 1,
      colorType: 0,
    };
  }

  /**
   * 获取指定行列位置的符号，不存在则返回空字符串
   * 注意：build() 中不能声明 const/let 变量，用方法调用来替代
   */
  private getSymbolAt(rowIdx: number, colIdx: number): string {
    const flatIdx = rowIdx * 6 + colIdx;
    const symbols = this.symbolData[this.currentTab];
    if (flatIdx < symbols.length) {
      return symbols[flatIdx];
    }
    return '';
  }

  private makeTabKey(label: string, tabIndex: number): KeyDef {
    return {
      label: label,
      value: `TAB_${tabIndex}`,
      type: Constants.KEY_TYPE_SYMBOL_TAB,
      width: 1,
      colorType: this.currentTab === tabIndex ? 2 : 1,
    };
  }

  build() {
    Column({ space: Constants.KEY_MARGIN }) {
      // 分类Tab栏
      Row({ space: Constants.KEY_MARGIN }) {
        ForEach(this.tabs, (tab: string, index: number) => {
          KeyboardKey({
            keyDef: this.makeTabKey(tab, index),
            isActive: this.currentTab === index,
            onKeyPress: (key: KeyDef) => {
              this.currentTab = index;
            },
          }).layoutWeight(1)
        })
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 符号网格：每行6个，共6行
      ForEach([0, 1, 2, 3, 4, 5], (rowIdx: number) => {
        Row({ space: Constants.KEY_MARGIN }) {
          ForEach([0, 1, 2, 3, 4, 5], (colIdx: number) => {
            if (this.getSymbolAt(rowIdx, colIdx) !== '') {
              KeyboardKey({
                keyDef: this.makeSymbolKey(this.getSymbolAt(rowIdx, colIdx)),
                onKeyPress: this.onKeyPress,
              }).layoutWeight(1)
            } else {
              Blank().layoutWeight(1)
            }
          })
        }
        .width('100%')
        .height(Constants.KEY_HEIGHT)
        .justifyContent(FlexAlign.Center)
      })

      // 底部栏: 返回 123 空格 换行
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: {
            label: '返回',
            value: 'BACK',
            type: Constants.KEY_TYPE_BACK,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        KeyboardKey({
          keyDef: {
            label: '123',
            value: 'NUMBER',
            type: Constants.KEY_TYPE_NUMBER,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        KeyboardKey({
          keyDef: {
            label: '空格',
            value: ' ',
            type: Constants.KEY_TYPE_SPACE,
            width: 3,
            colorType: 0,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(3)

        KeyboardKey({
          keyDef: {
            label: '换行',
            value: 'ENTER',
            type: Constants.KEY_TYPE_ENTER,
            width: 1.5,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1.5)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding({ left: 5, right: 5, top: 6, bottom: 10 })
    .backgroundColor(Constants.COLOR_BG)
  }
}
