/**
 * T9Keyboard.ets
 * 鸿蒙拼音输入法 - 9键 T9 键盘
 *
 * 布局：
 *   第1行: 1(标点)  2(abc)  3(def)
 *   第2行: 4(ghi)   5(jkl)  6(mno)
 *   第3行: 7(pqrs)  8(tuv)  9(wxyz)
 *   第4行: 26键切换  0(空格) 删除
 *   第5行: 中/英  符号  空格  换行
 */

import { KeyDef } from '../models/Models';
import { Constants } from '../utils/Constants';
import { KeyboardKey } from './KeyboardKey';

@Component
export struct T9Keyboard {
  onKeyPress: (key: KeyDef) => void = () => {};
  @Prop isPinyinMode: boolean = true;

  private makeT9Key(digit: string, letters: string): KeyDef {
    if (digit === '0') {
      return {
        label: '0',
        subLabel: '空格',
        value: ' ',
        type: Constants.KEY_TYPE_SPACE,
        width: 1,
        colorType: 0,
      };
    }
    if (digit === '1') {
      return {
        label: '1',
        subLabel: '标点',
        value: '1',
        type: Constants.KEY_TYPE_SYMBOL,
        width: 1,
        colorType: 0,
      };
    }
    return {
      label: digit,
      subLabel: letters,
      value: digit,
      type: Constants.KEY_TYPE_CHAR,
      width: 1,
      colorType: 0,
    };
  }

  build() {
    Column({ space: Constants.KEY_MARGIN }) {
      // 第1行: 1(标点)  2(abc)  3(def)
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: this.makeT9Key('1', ''),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeT9Key('2', 'abc'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeT9Key('3', 'def'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第2行: 4(ghi)  5(jkl)  6(mno)
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: this.makeT9Key('4', 'ghi'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeT9Key('5', 'jkl'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeT9Key('6', 'mno'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第3行: 7(pqrs)  8(tuv)  9(wxyz)
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: this.makeT9Key('7', 'pqrs'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeT9Key('8', 'tuv'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeT9Key('9', 'wxyz'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第4行: 26键切换  0(空格)  删除
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: {
            label: '26键',
            value: 'SWITCH_LAYOUT',
            type: Constants.KEY_TYPE_SWITCH,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeT9Key('0', ''),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: {
            label: '⌫',
            value: 'DELETE',
            type: Constants.KEY_TYPE_DELETE,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第5行: 中/英  符号  空格  换行
      Row({ space: Constants.KEY_MARGIN }) {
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

        KeyboardKey({
          keyDef: {
            label: '符号',
            value: 'SYMBOL',
            type: Constants.KEY_TYPE_SYMBOL,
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
    .padding({ left: 8, right: 8, top: 6, bottom: 10 })
    .backgroundColor(Constants.COLOR_BG)
  }
}
