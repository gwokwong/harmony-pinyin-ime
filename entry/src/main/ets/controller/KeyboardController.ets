/**
 * KeyboardController.ets
 * 鸿蒙拼音输入法 - 键盘面板生命周期控制器
 *
 * 职责：
 * 1. 创建/销毁输入法软键盘面板
 * 2. 注册/注销输入法框架事件监听
 * 3. 管理面板的显示/隐藏
 * 4. 协调引擎初始化和按键处理
 * 5. 管理键盘模式切换（26键/9键/英文/符号/数字）
 */

import { common } from '@kit.AbilityKit';
import { inputMethodAbility, InputMethodAbility, Panel, PanelType, PanelFlag, PanelInfo, InputClient } from '@kit.IMEKit';
import { display } from '@kit.ArkUI';
import { PinyinEngine } from '../engine/PinyinEngine';
import { T9Engine } from '../engine/T9Engine';
import { DictionaryLoader } from '../engine/DictionaryLoader';
import { InputController } from './InputController';
import { KeyDef, Candidate, InputState, createDefaultInputState } from '../models/Models';
import { Constants } from '../utils/Constants';

export class KeyboardController {
  private static instance: KeyboardController | null = null;
  private context: common.Context | null = null;

  // IME 组件
  private imeAbility: InputMethodAbility = inputMethodAbility;
  private panel: Panel | null = null;

  // 引擎
  private pinyinEngine: PinyinEngine;
  private t9Engine: T9Engine;
  private dictLoader: DictionaryLoader;

  // 输入控制器
  private inputController: InputController;

  // 输入状态
  private state: InputState;

  // 面板是否已显示
  private panelShown: boolean = false;
  private panelCreated: boolean = false;

  // 记录进入符号/数字键盘前的模式，用于返回
  private previousMode: number = Constants.MODE_QWERTY_26;

  private constructor() {
    this.pinyinEngine = new PinyinEngine();
    this.t9Engine = new T9Engine();
    this.dictLoader = DictionaryLoader.getInstance();
    this.inputController = new InputController();
    this.state = createDefaultInputState();
  }

  static getInstance(): KeyboardController {
    if (!KeyboardController.instance) {
      KeyboardController.instance = new KeyboardController();
    }
    return KeyboardController.instance;
  }

  /**
   * 初始化（在 InputMethodExtensionAbility.onCreate 中调用）
   */
  async onCreate(context: common.Context): Promise<void> {
    this.context = context;
    console.info('KeyboardController: onCreate');

    // 1. 先注册输入法事件监听（防止异步加载期间丢失 inputStart 事件）
    this.registerListeners();

    // 2. 创建面板
    await this.createPanel();

    // 3. 初始化词典
    this.dictLoader.setContext(context);
    await this.dictLoader.loadAll();

    // 4. 初始化引擎
    await this.pinyinEngine.init();
    await this.t9Engine.init();

    console.info('KeyboardController: 初始化完成');
  }

  /**
   * 销毁（在 InputMethodExtensionAbility.onDestroy 中调用）
   */
  async onDestroy(): Promise<void> {
    console.info('KeyboardController: onDestroy');

    // 注销监听
    this.unregisterListeners();

    // 清理输入客户端
    this.inputController.setClient(null);

    // 销毁面板
    if (this.panel && this.panelCreated) {
      try {
        await this.panel.hide();
        await this.imeAbility.destroyPanel(this.panel);
        this.panel = null;
        this.panelCreated = false;
      } catch (error) {
        console.error(`KeyboardController: destroyPanel failed - ${JSON.stringify(error)}`);
      }
    }
  }

  /**
   * 注册输入法框架事件监听
   */
  private registerListeners(): void {
    // 输入开始事件 - 用户点击了输入框
    // 回调参数: (kbController, inputClient)
    this.imeAbility.on('inputStart', (_kbController: Object, inputClient: InputClient) => {
      console.info('KeyboardController: inputStart');
      // 保存 InputClient，供 InputController 使用
      this.inputController.setClient(inputClient);
      this.showPanel().catch((error: object) => {
        console.error(`KeyboardController: showPanel on inputStart failed - ${JSON.stringify(error)}`);
      });
    });

    // 输入结束事件 - 用户离开了输入框
    this.imeAbility.on('inputStop', () => {
      console.info('KeyboardController: inputStop');
      this.inputController.setClient(null);
      this.hidePanel().catch((error: object) => {
        console.error(`KeyboardController: hidePanel on inputStop failed - ${JSON.stringify(error)}`);
      });
    });
  }

  /**
   * 注销事件监听
   */
  private unregisterListeners(): void {
    this.imeAbility.off('inputStart');
    this.imeAbility.off('inputStop');
  }

  /**
   * 创建软键盘面板
   */
  private async createPanel(): Promise<void> {
    if (!this.context) {
      console.error('KeyboardController: context is null, cannot create panel');
      return;
    }
    try {
      const panelInfo: PanelInfo = {
        type: PanelType.SOFT_KEYBOARD,
        flag: PanelFlag.FLAG_FIXED,
      };

      // createPanel 需要传入 context
      this.panel = await this.imeAbility.createPanel(this.context, panelInfo);

      // 获取屏幕尺寸，计算键盘面板位置和大小
      const displayInfo = display.getDefaultDisplaySync();
      const screenWidth = displayInfo.width;
      const screenHeight = displayInfo.height;
      // 键盘高度：屏幕高度的 45%
      const keyboardHeight = Math.floor(screenHeight * 0.45);
      const posY = screenHeight - keyboardHeight;

      // 调整面板大小和位置
      await this.panel.resize(screenWidth, keyboardHeight);
      await this.panel.moveTo(0, posY);

      // 设置面板 UI 内容
      await this.panel.setUiContent('pages/KeyboardPage');

      this.panelCreated = true;
      console.info('KeyboardController: 面板创建成功');
    } catch (error) {
      console.error(`KeyboardController: createPanel failed - ${JSON.stringify(error)}`);
    }
  }

  /**
   * 显示键盘面板
   */
  async showPanel(): Promise<void> {
    if (!this.panel || !this.panelCreated) {
      console.warn('KeyboardController: panel not created, skip show');
      return;
    }
    if (this.panelShown) {
      return;
    }
    try {
      await this.panel.show();
      this.panelShown = true;
      console.info('KeyboardController: 面板已显示');
    } catch (error) {
      console.error(`KeyboardController: showPanel failed - ${JSON.stringify(error)}`);
    }
  }

  /**
   * 隐藏键盘面板
   */
  async hidePanel(): Promise<void> {
    if (!this.panel || !this.panelCreated) {
      return;
    }
    if (!this.panelShown) {
      return;
    }
    try {
      await this.panel.hide();
      this.panelShown = false;
      console.info('KeyboardController: 面板已隐藏');
    } catch (error) {
      console.error(`KeyboardController: hidePanel failed - ${JSON.stringify(error)}`);
    }
  }

  // ============================================================
  // 按键处理
  // ============================================================

  /**
   * 处理按键事件
   */
  handleKeyPress(key: KeyDef): void {
    switch (key.type) {
      case Constants.KEY_TYPE_CHAR:
        this.handleCharKey(key.value);
        break;
      case Constants.KEY_TYPE_SHIFT:
        this.handleShiftKey();
        break;
      case Constants.KEY_TYPE_DELETE:
        this.handleDeleteKey();
        break;
      case Constants.KEY_TYPE_ENTER:
        this.handleEnterKey();
        break;
      case Constants.KEY_TYPE_SPACE:
        this.handleSpaceKey();
        break;
      case Constants.KEY_TYPE_SYMBOL:
        this.handleSymbolKey();
        break;
      case Constants.KEY_TYPE_SWITCH:
        this.handleSwitchKey();
        break;
      case Constants.KEY_TYPE_LANG:
        this.handleLangSwitchKey();
        break;
      case Constants.KEY_TYPE_NUMBER:
        this.handleNumberKey();
        break;
      case Constants.KEY_TYPE_BACK:
        this.handleBackKey();
        break;
      case Constants.KEY_TYPE_SYMBOL_TAB:
        // 符号分类切换在 SymbolKeyboard 组件内部处理
        break;
      default:
        break;
    }
  }

  /**
   * 处理字符键
   */
  private handleCharKey(value: string): void {
    const mode = this.state.keyboardMode;

    if (mode === Constants.MODE_SYMBOL || mode === Constants.MODE_NUMBER) {
      // 符号/数字模式：直接上屏
      this.inputController.insertText(value);
      return;
    }

    if (mode === Constants.MODE_ENGLISH) {
      // 英文模式：直接上屏，支持大小写
      const char = this.state.isUpperCase || this.state.isCapsLock
        ? value.toUpperCase()
        : value.toLowerCase();
      this.inputController.insertText(char);
      // 大写状态下输入后恢复小写
      if (this.state.isUpperCase && !this.state.isCapsLock) {
        this.state.isUpperCase = false;
      }
      return;
    }

    if (mode === Constants.MODE_T9_9) {
      // T9 模式
      if (this.state.isPinyinMode) {
        // 中文T9：数字键追加到缓冲区进行拼音搜索
        if (this.isPinyinInput(value)) {
          this.state.inputBuffer += value;
          this.updateCandidatesT9();
        } else {
          // 非数字字符：先提交缓冲区，再上屏
          this.commitBufferBeforeInsert();
          this.inputController.insertText(value);
        }
      } else {
        // 英文T9：数字直接上屏
        this.inputController.insertText(value);
      }
      return;
    }

    // MODE_QWERTY_26 模式
    if (this.state.isPinyinMode) {
      // 拼音模式：字母追加到缓冲区
      const char = this.state.isUpperCase || this.state.isCapsLock
        ? value.toUpperCase()
        : value.toLowerCase();

      if (/^[a-zA-Z]$/.test(char)) {
        this.state.inputBuffer += char.toLowerCase();
        this.updateCandidatesPinyin();
      } else {
        // 标点符号：先提交未确认的拼音缓冲区，再上屏标点
        this.commitBufferBeforeInsert();
        this.inputController.insertText(value);
      }
    } else {
      // 英文模式：直接上屏
      this.inputController.insertText(
        this.state.isUpperCase || this.state.isCapsLock
          ? value.toUpperCase()
          : value.toLowerCase()
      );
    }

    // 大写状态下输入后恢复小写
    if (this.state.isUpperCase && !this.state.isCapsLock) {
      this.state.isUpperCase = false;
    }
  }

  /**
   * 处理 Shift 键
   */
  private handleShiftKey(): void {
    if (this.state.isCapsLock) {
      this.state.isCapsLock = false;
      this.state.isUpperCase = false;
    } else if (this.state.isUpperCase) {
      this.state.isCapsLock = true;
    } else {
      this.state.isUpperCase = true;
    }
  }

  /**
   * 处理删除键
   */
  private handleDeleteKey(): void {
    if (this.state.inputBuffer.length > 0) {
      // 删除缓冲区最后一个字符
      this.state.inputBuffer = this.state.inputBuffer.substring(0, this.state.inputBuffer.length - 1);
      // 更新候选词
      if (this.state.keyboardMode === Constants.MODE_T9_9) {
        this.updateCandidatesT9();
      } else {
        this.updateCandidatesPinyin();
      }
    } else {
      // 缓冲区为空，删除编辑框中的字符
      this.inputController.deleteBackward(1);
    }
  }

  /**
   * 处理回车键
   */
  private handleEnterKey(): void {
    if (this.state.inputBuffer.length > 0) {
      // 有未确认的拼音，选择第一个候选词
      if (this.state.candidates.length > 0) {
        this.selectCandidate(this.state.candidates[0]);
      } else {
        // 无候选词，将拼音串直接上屏
        this.inputController.insertText(this.state.inputBuffer);
        this.clearBuffer();
      }
    } else {
      // 发送回车
      this.inputController.insertText('\n');
    }
  }

  /**
   * 处理空格键
   */
  private handleSpaceKey(): void {
    if (this.state.inputBuffer.length > 0 && this.state.candidates.length > 0) {
      // 有候选词时，空格选择第一个候选词（仅拼音模式）
      this.selectCandidate(this.state.candidates[0]);
    } else if (this.state.inputBuffer.length > 0) {
      // 有拼音但无候选词，上屏拼音串 + 空格
      this.inputController.insertText(this.state.inputBuffer + ' ');
      this.clearBuffer();
    } else {
      // 直接输入空格
      this.inputController.insertText(' ');
    }
  }

  /**
   * 处理符号键 - 切换到符号键盘
   */
  private handleSymbolKey(): void {
    // 先确认未完成的拼音输入
    if (this.state.inputBuffer.length > 0 && this.state.candidates.length > 0) {
      this.selectCandidate(this.state.candidates[0]);
    }
    // 如果已经在数字键盘，直接切换到符号（保持 previousMode 不变）
    if (this.state.keyboardMode === Constants.MODE_NUMBER) {
      this.state.keyboardMode = Constants.MODE_SYMBOL;
      return;
    }
    // 记录当前模式，用于返回
    this.previousMode = this.state.keyboardMode;
    // 切换到符号键盘
    this.state.keyboardMode = Constants.MODE_SYMBOL;
  }

  /**
   * 处理键盘切换键（26键/9键）
   */
  private handleSwitchKey(): void {
    if (this.state.keyboardMode === Constants.MODE_QWERTY_26 ||
        this.state.keyboardMode === Constants.MODE_ENGLISH) {
      this.state.keyboardMode = Constants.MODE_T9_9;
    } else if (this.state.keyboardMode === Constants.MODE_T9_9) {
      // 返回拼音或英文模式
      this.state.keyboardMode = this.state.isPinyinMode
        ? Constants.MODE_QWERTY_26
        : Constants.MODE_ENGLISH;
    }
    this.clearBuffer();
  }

  /**
   * 处理中/英文切换键
   */
  private handleLangSwitchKey(): void {
    // 先确认未完成的拼音输入
    if (this.state.inputBuffer.length > 0 && this.state.candidates.length > 0) {
      this.selectCandidate(this.state.candidates[0]);
    }

    this.state.isPinyinMode = !this.state.isPinyinMode;

    // 根据当前模式切换
    if (this.state.keyboardMode === Constants.MODE_QWERTY_26) {
      // 中文26键 -> 英文26键
      this.state.keyboardMode = Constants.MODE_ENGLISH;
    } else if (this.state.keyboardMode === Constants.MODE_ENGLISH) {
      // 英文26键 -> 中文26键
      this.state.keyboardMode = Constants.MODE_QWERTY_26;
    }
    // T9 模式下仅切换 isPinyinMode 标志，键盘布局不变

    this.clearBuffer();
    console.info(`KeyboardController: 语言切换 -> isPinyinMode=${this.state.isPinyinMode}, mode=${this.state.keyboardMode}`);
  }

  /**
   * 处理数字键盘切换键
   */
  private handleNumberKey(): void {
    // 先确认未完成的拼音输入
    if (this.state.inputBuffer.length > 0 && this.state.candidates.length > 0) {
      this.selectCandidate(this.state.candidates[0]);
    }
    // 如果已经在符号键盘，直接切换到数字（保持 previousMode 不变）
    if (this.state.keyboardMode === Constants.MODE_SYMBOL) {
      this.state.keyboardMode = Constants.MODE_NUMBER;
      return;
    }
    // 记录当前模式
    this.previousMode = this.state.keyboardMode;
    // 切换到数字键盘
    this.state.keyboardMode = Constants.MODE_NUMBER;
  }

  /**
   * 处理返回键（从符号/数字键盘返回）
   */
  private handleBackKey(): void {
    this.state.keyboardMode = this.previousMode;
  }

  /**
   * 选择候选词
   */
  selectCandidate(candidate: Candidate): void {
    this.inputController.insertText(candidate.word);
    this.clearBuffer();
  }

  /**
   * 清空输入缓冲区
   */
  private clearBuffer(): void {
    this.state.inputBuffer = '';
    this.state.candidates = [];
    this.state.candidateIndex = 0;
  }

  /**
   * 在插入标点等非拼音字符前，先提交未确认的拼音缓冲区
   * - 有候选词时选择第一个候选词上屏
   * - 无候选词时将原始拼音串上屏
   * - 然后清空缓冲区
   */
  private commitBufferBeforeInsert(): void {
    if (this.state.inputBuffer.length === 0) {
      return;
    }
    if (this.state.candidates.length > 0) {
      this.inputController.insertText(this.state.candidates[0].word);
    } else {
      this.inputController.insertText(this.state.inputBuffer);
    }
    this.clearBuffer();
  }

  // ============================================================
  // 候选词更新
  // ============================================================

  /**
   * 更新候选词（全拼模式）
   */
  private updateCandidatesPinyin(): void {
    if (this.state.inputBuffer.length === 0) {
      this.state.candidates = [];
      return;
    }
    this.state.candidates = this.pinyinEngine.search(this.state.inputBuffer);
  }

  /**
   * 更新候选词（T9模式）
   */
  private updateCandidatesT9(): void {
    if (this.state.inputBuffer.length === 0) {
      this.state.candidates = [];
      return;
    }
    this.state.candidates = this.t9Engine.search(this.state.inputBuffer);
  }

  // ============================================================
  // 状态访问
  // ============================================================

  /**
   * 判断是否是拼音输入
   */
  private isPinyinInput(value: string): boolean {
    return /^[2-9]$/.test(value);
  }

  /**
   * 获取当前输入状态
   */
  getState(): InputState {
    return this.state;
  }

  /**
   * 获取当前拼音显示
   */
  getPinyinDisplay(): string {
    if (this.state.inputBuffer.length === 0) {
      return '';
    }
    if (this.state.keyboardMode === Constants.MODE_QWERTY_26) {
      return this.pinyinEngine.getSplittedDisplay(this.state.inputBuffer);
    } else {
      return this.state.inputBuffer;
    }
  }

  /**
   * 获取候选词列表
   */
  getCandidates(): Candidate[] {
    return this.state.candidates;
  }

  /**
   * 获取当前键盘模式
   */
  getKeyboardMode(): number {
    return this.state.keyboardMode;
  }

  /**
   * 是否大写
   */
  isUpperCase(): boolean {
    return this.state.isUpperCase;
  }

  /**
   * 是否锁定大写
   */
  isCapsLock(): boolean {
    return this.state.isCapsLock;
  }

  /**
   * 是否拼音模式
   */
  isPinyinMode(): boolean {
    return this.state.isPinyinMode;
  }
}
