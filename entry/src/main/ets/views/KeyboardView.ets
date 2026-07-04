/**
 * KeyboardView.ets
 * 鸿蒙拼音输入法 - 主键盘视图
 *
 * 根据当前模式切换显示不同键盘：
 *   - 26键拼音 (MODE_QWERTY_26)
 *   - 英文26键 (MODE_ENGLISH)
 *   - 9键T9    (MODE_T9_9)
 *   - 符号键盘 (MODE_SYMBOL)
 *   - 数字键盘 (MODE_NUMBER)
 *
 * 包含候选词栏 + 键盘布局
 */

import { KeyDef, Candidate } from '../models/Models';
import { Constants } from '../utils/Constants';
import { QwertyKeyboard } from './QwertyKeyboard';
import { T9Keyboard } from './T9Keyboard';
import { SymbolKeyboard } from './SymbolKeyboard';
import { NumberKeyboard } from './NumberKeyboard';
import { CandidateBar } from './CandidateBar';

@Component
export struct KeyboardView {
  // 从父组件接收的状态属性（单向绑定）
  @Prop inputBuffer: string = '';
  @Prop pinyinDisplay: string = '';
  @Prop candidates: Candidate[] = [];
  @Prop keyboardMode: number = Constants.MODE_QWERTY_26;
  @Prop isUpperCase: boolean = false;
  @Prop isCapsLock: boolean = false;
  @Prop isPinyinMode: boolean = true;

  // 回调函数
  onKeyPress: (key: KeyDef) => void = () => {};
  onSelectCandidate: (candidate: Candidate) => void = () => {};

  build() {
    Column() {
      // 候选词栏（符号/数字模式时不显示）
      if (this.keyboardMode !== Constants.MODE_SYMBOL &&
          this.keyboardMode !== Constants.MODE_NUMBER) {
        CandidateBar({
          candidates: this.candidates,
          inputBuffer: this.inputBuffer,
          pinyinDisplay: this.pinyinDisplay,
          onSelectCandidate: this.onSelectCandidate,
        })
      }

      // 键盘区域
      if (this.keyboardMode === Constants.MODE_QWERTY_26) {
        QwertyKeyboard({
          onKeyPress: this.onKeyPress,
          isUpperCase: this.isUpperCase,
          isCapsLock: this.isCapsLock,
          isPinyinMode: true,
        })
      } else if (this.keyboardMode === Constants.MODE_ENGLISH) {
        QwertyKeyboard({
          onKeyPress: this.onKeyPress,
          isUpperCase: this.isUpperCase,
          isCapsLock: this.isCapsLock,
          isPinyinMode: false,
        })
      } else if (this.keyboardMode === Constants.MODE_T9_9) {
        T9Keyboard({
          onKeyPress: this.onKeyPress,
          isPinyinMode: this.isPinyinMode,
        })
      } else if (this.keyboardMode === Constants.MODE_SYMBOL) {
        SymbolKeyboard({
          onKeyPress: this.onKeyPress,
        })
      } else if (this.keyboardMode === Constants.MODE_NUMBER) {
        NumberKeyboard({
          onKeyPress: this.onKeyPress,
        })
      }
    }
    .width('100%')
    .backgroundColor(Constants.COLOR_BG)
  }
}
