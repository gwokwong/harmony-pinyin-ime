/**
 * KeyboardKey.ets
 * 鸿蒙拼音输入法 - 可复用按键组件
 */

import { KeyDef } from '../models/Models';
import { Constants } from '../utils/Constants';

@Component
export struct KeyboardKey {
  @Prop keyDef: KeyDef = { label: '', value: '', type: 0, width: 1, colorType: 0 };
  @State isPressed: boolean = false;
  @Prop isActive: boolean = false;
  onKeyPress: (key: KeyDef) => void = () => {};
  onKeyLongPress: (key: KeyDef) => void = () => {};

  build() {
    Button({ type: ButtonType.Capsule }) {
      Column() {
        if (this.keyDef.subLabel) {
          // T9 键：显示数字 + 字母
          Text(this.keyDef.label)
            .fontSize(Constants.FONT_KEY)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getTextColor())
          Text(this.keyDef.subLabel)
            .fontSize(10)
            .fontColor(this.getSubTextColor())
            .margin({ top: 1 })
        } else {
          // 普通键
          Text(this.keyDef.label)
            .fontSize(this.getFontSize())
            .fontWeight(this.keyDef.type === Constants.KEY_TYPE_CHAR ? FontWeight.Normal : FontWeight.Medium)
            .fontColor(this.getTextColor())
        }
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgColor())
    .borderRadius(Constants.KEY_RADIUS)
    .opacity(this.isPressed ? 0.7 : 1.0)
    .scale(this.isPressed ? { x: 0.95, y: 0.95 } : { x: 1.0, y: 1.0 })
    .animation({ duration: 100, curve: Curve.EaseOut })
    .onClick(() => {
      this.onKeyPress(this.keyDef);
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false;
      }
    })
    .gesture(
      LongGesture()
        .repeat(false)
        .duration(500)
        .onAction(() => {
          this.onKeyLongPress(this.keyDef);
        })
    )
  }

  private getBgColor(): string {
    if (this.isActive) {
      return Constants.COLOR_KEY_BG_ACTIVE;
    }
    switch (this.keyDef.colorType) {
      case 1: // 特殊功能键
        return Constants.COLOR_KEY_BG_SPECIAL;
      case 2: // 强调
        return Constants.COLOR_KEY_BG_ACTIVE;
      default:
        return Constants.COLOR_KEY_BG;
    }
  }

  private getTextColor(): string {
    if (this.isActive || this.keyDef.colorType === 1) {
      return '#FFFFFF';
    }
    return Constants.COLOR_KEY_TEXT;
  }

  private getSubTextColor(): string {
    if (this.isActive) {
      return '#D0E8FF';
    }
    return '#888888';
  }

  private getFontSize(): number {
    if (this.keyDef.type === Constants.KEY_TYPE_CHAR) {
      return Constants.FONT_KEY;
    }
    return Constants.FONT_KEY_SPECIAL;
  }
}
