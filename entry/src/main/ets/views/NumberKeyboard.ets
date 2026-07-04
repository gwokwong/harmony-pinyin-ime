/**
 * NumberKeyboard.ets
 * 鸿蒙拼音输入法 - 数字键盘
 *
 * 布局：
 *   第1行: 7  8  9  ⌫
 *   第2行: 4  5  6  -
 *   第3行: 1  2  3  .
 *   第4行: 返回  符  0  空格  换行
 *
 * 支持直接输入数字和基本运算符号
 */

import { KeyDef } from '../models/Models';
import { Constants } from '../utils/Constants';
import { KeyboardKey } from './KeyboardKey';

@Component
export struct NumberKeyboard {
  onKeyPress: (key: KeyDef) => void = () => {};

  private makeNumKey(num: string): KeyDef {
    return {
      label: num,
      value: num,
      type: Constants.KEY_TYPE_CHAR,
      width: 1,
      colorType: 0,
    };
  }

  private makeOpKey(op: string): KeyDef {
    return {
      label: op,
      value: op,
      type: Constants.KEY_TYPE_CHAR,
      width: 1,
      colorType: 1,
    };
  }

  build() {
    Column({ space: Constants.KEY_MARGIN }) {
      // 第1行: 7 8 9 ⌫
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: this.makeNumKey('7'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeNumKey('8'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeNumKey('9'),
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

      // 第2行: 4 5 6 -
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: this.makeNumKey('4'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeNumKey('5'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeNumKey('6'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeOpKey('-'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第3行: 1 2 3 .
      Row({ space: Constants.KEY_MARGIN }) {
        KeyboardKey({
          keyDef: this.makeNumKey('1'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeNumKey('2'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeNumKey('3'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
        KeyboardKey({
          keyDef: this.makeOpKey('.'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
      }
      .width('100%')
      .height(Constants.KEY_HEIGHT)
      .justifyContent(FlexAlign.Center)

      // 第4行: 返回 符 0 空格 换行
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
            label: '符',
            value: 'SYMBOL',
            type: Constants.KEY_TYPE_SYMBOL,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        KeyboardKey({
          keyDef: this.makeNumKey('0'),
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        KeyboardKey({
          keyDef: {
            label: '空格',
            value: ' ',
            type: Constants.KEY_TYPE_SPACE,
            width: 1,
            colorType: 0,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)

        KeyboardKey({
          keyDef: {
            label: '换行',
            value: 'ENTER',
            type: Constants.KEY_TYPE_ENTER,
            width: 1,
            colorType: 1,
          },
          onKeyPress: this.onKeyPress,
        }).layoutWeight(1)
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
