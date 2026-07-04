/**
 * InputMethodService.ets
 * 鸿蒙拼音输入法 - 输入法扩展能力服务
 *
 * 这是输入法应用的核心入口，继承自 InputMethodExtensionAbility
 * 系统在启动输入法时会调用 onCreate，关闭时调用 onDestroy
 */

import { Want } from '@kit.AbilityKit';
import { InputMethodExtensionAbility } from '@kit.IMEKit';
import { KeyboardController } from '../controller/KeyboardController';

export default class InputMethodService extends InputMethodExtensionAbility {
  private keyboardController: KeyboardController = KeyboardController.getInstance();

  onCreate(want: Want): void {
    console.info('InputMethodService: onCreate');
    // 异步初始化键盘控制器
    this.keyboardController.onCreate(this.context).then(() => {
      console.info('InputMethodService: 键盘控制器初始化完成');
    }).catch((error: object) => {
      console.error(`InputMethodService: 初始化失败 - ${JSON.stringify(error)}`);
    });
  }

  onDestroy(): void {
    console.info('InputMethodService: onDestroy');
    this.keyboardController.onDestroy().then(() => {
      console.info('InputMethodService: 键盘控制器已销毁');
    }).catch((error: object) => {
      console.error(`InputMethodService: 销毁失败 - ${JSON.stringify(error)}`);
    });
  }
}
