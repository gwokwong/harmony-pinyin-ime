/**
 * CandidateBar.ets
 * 鸿蒙拼音输入法 - 候选词栏组件
 *
 * 横向滚动显示候选词，用户可以点击选择
 * 左侧显示当前拼音输入，右侧显示候选词列表
 */

import { Candidate } from '../models/Models';
import { Constants } from '../utils/Constants';

@Component
export struct CandidateBar {
  @Prop @Watch('onCandidatesChange') candidates: Candidate[] = [];
  @Prop inputBuffer: string = '';
  @Prop pinyinDisplay: string = '';  // 切分后的拼音显示
  onSelectCandidate: (candidate: Candidate) => void = () => {};
  @State selectedIndex: number = 0;

  /**
   * 候选词列表变化时，重置选中索引
   */
  onCandidatesChange(): void {
    this.selectedIndex = 0;
  }

  build() {
    Row() {
      // 左侧：拼音显示区
      if (this.inputBuffer.length > 0) {
        Text(this.pinyinDisplay || this.inputBuffer)
          .fontSize(Constants.FONT_PINYIN_DISPLAY)
          .fontColor(Constants.COLOR_CANDIDATE_HIGHLIGHT)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .padding({ left: 12, right: 8 })
          .constraintSize({ maxWidth: 100 })
      }

      // 分隔线
      if (this.inputBuffer.length > 0 && this.candidates.length > 0) {
        Divider()
          .vertical(true)
          .height(24)
          .color(Constants.COLOR_DIVIDER)
          .margin({ left: 2, right: 2 })
      }

      // 右侧：候选词列表（横向滚动）
      if (this.candidates.length > 0) {
        Scroll() {
          Row() {
            ForEach(this.candidates, (candidate: Candidate, index: number) => {
              Text(candidate.word)
                .fontSize(Constants.FONT_CANDIDATE)
                .fontColor(index === this.selectedIndex
                  ? Constants.COLOR_CANDIDATE_HIGHLIGHT
                  : Constants.COLOR_CANDIDATE_TEXT)
                .fontWeight(index === 0 ? FontWeight.Bold : FontWeight.Normal)
                .padding({ left: 10, right: 10 })
                .onClick(() => {
                  this.selectedIndex = index;
                  this.onSelectCandidate(candidate);
                })
            })
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Start)
      } else if (this.inputBuffer.length === 0) {
        // 空状态提示
        Text('')
          .layoutWeight(1)
      } else {
        // 有输入但无候选词
        Text('无匹配')
          .fontSize(Constants.FONT_CANDIDATE)
          .fontColor('#999999')
          .padding({ left: 10 })
          .layoutWeight(1)
      }
    }
    .width('100%')
    .height(Constants.CANDIDATE_BAR_HEIGHT)
    .backgroundColor(Constants.COLOR_CANDIDATE_BG)
    .alignItems(VerticalAlign.Center)
    .border({ width: { bottom: 0.5 }, color: Constants.COLOR_DIVIDER })
  }
}
