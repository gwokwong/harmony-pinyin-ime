/**
 * QwertyKeyboard.ets
 * 鸿蒙拼音输入法 - 26键 QWERTY 全拼键盘
 *
 * 同时用于中文拼音模式和英文模式
 *
 * 布局：
 *   第1行: q w e r t y u i o p
 *   第2行: a s d f g h j k l
 *   第3行: Shift z x c v b n m Delete
 *   第4行: 中/英 123 符 9键 空格 . 换行
 */

import { KeyDef } from '../models/Models';
import { Constants } from '../utils/Constants';
import { KeyboardKey } from './KeyboardKey';

@Component
export struct QwertyKeyboard {
  onKeyPress: (key: KeyDef) => void = () => {};
  @Prop isUpperCase: boolean = false;
  @Prop isCapsLock: boolean = false;
  @Prop isPinyinMode: boolean = true;

  // 第1行字母键
  private row1Letters: string[] = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'];
  // 第2行字母键
  private row2Letters: string[] = ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'];
  // 第3行字母键
  private row3Letters: string[] = ['z', 'x', 'c', 'v', 'b', 'n', 'm'];

  private getDisplayChar(c: string): string {
    if (this.isUpperCase || this.isCapsLock) {
      return c.toUpperCase();
    }
    return c;
  }

  private makeCharKey(c: string): KeyDef {
    return {
      label: this.getDisplayChar(c),
      value: this.getDisplayChar(c),
      type: Constants.KEY_TYPE_CHAR,
      width: 1,
      colorType: 0,
    };
  }

  build() {
    Column({ space: Constants.KEY_MARGIN }) {
      // 第1行: q w e r t y u i o p
      Row({ space: Constants.KEY_MARGIN }) {
        ForEach(this.row1Letters, (c: string) => {
          KeyboardKey({
            keyDef: this.makeCharKey(c),
            onKeyPress: this.onKeyPress,
          }).layoutWeight(1)
        })
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第2行: a s d f g h j k l (稍缩进)
      Row({ space: Constants.KEY_MARGIN }) {
        Blank().width(15)
        ForEach(this.row2Letters, (c: string) => {
          KeyboardKey({
            keyDef: this.makeCharKey(c),
            onKeyPress: this.onKeyPress,
          }).layoutWeight(1)
        })
        Blank().width(15)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第3行: Shift z x c v b n m Delete
      Row({ space: Constants.KEY_MARGIN }) {
        // Shift 键
        KeyboardKey({
          keyDef: {
            label: this.isCapsLock ? '⇪' : '⇧',
            value: 'SHIFT',
            type: Constants.KEY_TYPE_SHIFT,
            width: 1.5,
            colorType: 1,
          },
          isActive: this.isUpperCase || this.isCapsLock,
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1.5)

        ForEach(this.row3Letters, (c: string) => {
          KeyboardKey({
            keyDef: this.makeCharKey(c),
            onKeyPress: this.onKeyPress,
          }).layoutWeight(1)
        })

        // 删除键
        KeyboardKey({
          keyDef: {
            label: '⌫',
            value: 'DELETE',
            type: Constants.KEY_TYPE_DELETE,
            width: 1.5,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1.5)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第4行: 中/英 123 符 9键 空格 . 换行
      Row({ space: Constants.KEY_MARGIN }) {
        // 中/英文切换
        KeyboardKey({
          keyDef: {
            label: this.isPinyinMode ? '中' : 'EN',
            value: 'LANG_SWITCH',
            type: Constants.KEY_TYPE_LANG,
            width: 1,
            colorType: 1,
          },
          isActive: !this.isPinyinMode,
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        // 数字键盘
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

        // 符号键盘
        KeyboardKey({
          keyDef: {
            label: '符',
            value: 'SYMBOL',
            type: Constants.KEY_TYPE_SYMBOL,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        // 9键切换
        KeyboardKey({
          keyDef: {
            label: '9键',
            value: 'SWITCH_LAYOUT',
            type: Constants.KEY_TYPE_SWITCH,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        // 空格键
        KeyboardKey({
          keyDef: {
            label: this.isPinyinMode ? '空格' : 'space',
            value: ' ',
            type: Constants.KEY_TYPE_SPACE,
            width: 2.5,
            colorType: 0,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(2.5)

        // 句号（拼音模式）/ 引号（英文模式）
        KeyboardKey({
          keyDef: {
            label: this.isPinyinMode ? '。' : '.',
            value: this.isPinyinMode ? '。' : '.',
            type: Constants.KEY_TYPE_CHAR,
            width: 1,
            colorType: 0,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        // 回车键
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
