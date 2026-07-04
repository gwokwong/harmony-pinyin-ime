/**
 * KeyboardPage.ets
 * 鸿蒙拼音输入法 - 键盘面板 UI 页面
 *
 * 此页面作为软键盘面板的 UI 内容
 * 通过 KeyboardController 获取状态和回调
 */

import { KeyboardController } from '../controller/KeyboardController';
import { KeyboardView } from '../views/KeyboardView';
import { KeyDef, Candidate } from '../models/Models';
import { Constants } from '../utils/Constants';

@Entry
@Component
struct KeyboardPage {
  private controller: KeyboardController = KeyboardController.getInstance();

  @State inputBuffer: string = '';
  @State pinyinDisplay: string = '';
  @State candidates: Candidate[] = [];
  @State keyboardMode: number = Constants.MODE_QWERTY_26;
  @State isUpperCase: boolean = false;
  @State isCapsLock: boolean = false;
  @State isPinyinMode: boolean = true;

  aboutToAppear() {
    this.refreshState();
  }

  /**
   * 刷新 UI 状态
   */
  private refreshState() {
    const state = this.controller.getState();
    this.inputBuffer = state.inputBuffer;
    this.candidates = this.controller.getCandidates();
    this.pinyinDisplay = this.controller.getPinyinDisplay();
    this.keyboardMode = this.controller.getKeyboardMode();
    this.isUpperCase = this.controller.isUpperCase();
    this.isCapsLock = this.controller.isCapsLock();
    this.isPinyinMode = this.controller.isPinyinMode();
  }

  build() {
    Column() {
      KeyboardView({
        inputBuffer: this.inputBuffer,
        pinyinDisplay: this.pinyinDisplay,
        candidates: this.candidates,
        keyboardMode: this.keyboardMode,
        isUpperCase: this.isUpperCase,
        isCapsLock: this.isCapsLock,
        isPinyinMode: this.isPinyinMode,
        onKeyPress: (key: KeyDef) => {
          this.controller.handleKeyPress(key);
          this.refreshState();
        },
        onSelectCandidate: (candidate: Candidate) => {
          this.controller.selectCandidate(candidate);
          this.refreshState();
        },
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.COLOR_BG)
  }
}
