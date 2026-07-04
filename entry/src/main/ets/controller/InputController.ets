/**
 * InputController.ets
 * 鸿蒙拼音输入法 - 输入控制器
 *
 * 封装与编辑框的交互：插入文本、删除文本、光标控制等
 * 所有文本操作通过 InputClient 完成（从 inputStart 事件获取）
 * InputClient 的方法返回 Promise，需正确处理异步错误
 */

import { InputClient } from '@kit.IMEKit';

export class InputController {
  private inputClient: InputClient | null = null;

  /**
   * 设置当前输入客户端（在 inputStart 事件触发时调用）
   */
  setClient(client: InputClient | null): void {
    this.inputClient = client;
  }

  /**
   * 向编辑框插入文本
   */
  insertText(text: string): void {
    if (!this.inputClient || !text) {
      return;
    }
    try {
      this.inputClient.insertText(text).catch((error: object) => {
        console.error(`InputController: insertText failed - ${JSON.stringify(error)}`);
      });
    } catch (error) {
      console.error(`InputController: insertText sync error - ${JSON.stringify(error)}`);
    }
  }

  /**
   * 向前删除（删除光标前面的字符，即退格）
   * @param length 删除长度
   */
  deleteBackward(length: number): void {
    if (!this.inputClient || length <= 0) {
      return;
    }
    try {
      this.inputClient.deleteBackward(length).catch((error: object) => {
        console.error(`InputController: deleteBackward failed - ${JSON.stringify(error)}`);
      });
    } catch (error) {
      console.error(`InputController: deleteBackward sync error - ${JSON.stringify(error)}`);
    }
  }

  /**
   * 向后删除（删除光标后面的字符）
   * @param length 删除长度
   */
  deleteForward(length: number): void {
    if (!this.inputClient || length <= 0) {
      return;
    }
    try {
      this.inputClient.deleteForward(length).catch((error: object) => {
        console.error(`InputController: deleteForward failed - ${JSON.stringify(error)}`);
      });
    } catch (error) {
      console.error(`InputController: deleteForward sync error - ${JSON.stringify(error)}`);
    }
  }

  /**
   * 获取光标前的文本
   * @param length 获取长度
   */
  getForwardText(length: number): Promise<string> {
    if (!this.inputClient) {
      return Promise.resolve('');
    }
    return this.inputClient.getForward(length).catch((error: object) => {
      console.error(`InputController: getForwardText failed - ${JSON.stringify(error)}`);
      return '';
    });
  }

  /**
   * 获取光标后的文本
   * @param length 获取长度
   */
  getBackwardText(length: number): Promise<string> {
    if (!this.inputClient) {
      return Promise.resolve('');
    }
    return this.inputClient.getBackward(length).catch((error: object) => {
      console.error(`InputController: getBackwardText failed - ${JSON.stringify(error)}`);
      return '';
    });
  }
}
