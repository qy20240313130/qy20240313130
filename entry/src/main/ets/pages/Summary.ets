import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { RecordRepository, SummaryStats, CategoryItem } from '../service/RecordRepository';
import { PrefsRecordStorage } from '../service/PrefsRecordStorage';
import { RecordRouteParams } from '../model/RecordRouteParams';
import { todayString } from '../common/DateUtil';

const PIE_COLORS: string[] = ['#3B6EF3', '#E8890C', '#22A06B', '#8E5BD9', '#E5484D', '#3AA6B9'];

@Entry
@Component
struct Summary {
  @State stats: SummaryStats = new SummaryStats();
  @State month: string = '';
  @State canvasReady: boolean = false;
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private repo: RecordRepository = RecordRepository.getInstance();

  aboutToAppear(): void {
    this.month = todayString().substring(0, 7);
    this.repo.init(new PrefsRecordStorage(getContext(this) as common.UIAbilityContext));
    this.refresh();
  }

  onPageShow(): void {
    this.refresh();
  }

  async refresh(): Promise<void> {
    await this.repo.loadAll();
    this.stats = this.repo.summary(this.month);
    if (this.canvasReady) {
      this.drawPie();
    }
  }

  /** Canvas 绘制环形饼图：按分类金额占比计算扇形角度 */
  drawPie(): void {
    const size: number = 160;
    const cx: number = size / 2;
    const cy: number = size / 2;
    const radius: number = 62;
    this.ctx.clearRect(0, 0, size, size);
    if (this.stats.categories.length === 0) {
      this.ctx.beginPath();
      this.ctx.arc(cx, cy, radius, 0, Math.PI * 2);
      this.ctx.fillStyle = '#EDEFF3';
      this.ctx.fill();
      return;
    }
    let start: number = -Math.PI / 2;
    for (let i = 0; i < this.stats.categories.length; i++) {
      const item: CategoryItem = this.stats.categories[i];
      const angle: number = item.percent * Math.PI * 2;
      this.ctx.beginPath();
      this.ctx.moveTo(cx, cy);
      this.ctx.arc(cx, cy, radius, start, start + angle);
      this.ctx.closePath();
      this.ctx.fillStyle = PIE_COLORS[i % PIE_COLORS.length];
      this.ctx.fill();
      start += angle;
    }
    // 中心挖空，做成环形图并留出总支出文字位置
    this.ctx.beginPath();
    this.ctx.arc(cx, cy, 30, 0, Math.PI * 2);
    this.ctx.fillStyle = '#FFFFFF';
    this.ctx.fill();
  }

  monthText(): string {
    return this.month.substring(0, 4) + '年' + this.month.substring(5, 7) + '月';
  }

  pickMonth(): void {
    const selected: Date = new Date(this.month + '-01T00:00:00');
    DatePickerDialog.show({
      start: new Date(2020, 0, 1),
      end: new Date(2030, 11, 31),
      selected: selected,
      onDateAccept: (value: Date) => {
        this.month = value.getFullYear() + '-' + (value.getMonth() + 1 < 10 ? '0' : '') + (value.getMonth() + 1);
        this.refresh();
      }
    });
  }

  build() {
    Column({ space: 14 }) {
      Row() {
        Text('记账本').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#1F2329')
        Blank()
        Text(this.monthText())
          .fontSize(13)
          .fontColor('#3B6EF3')
          .backgroundColor('#EEF3FF')
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius(14)
          .onClick(() => {
            this.pickMonth();
          })
      }
      .width('100%')
      .margin({ top: 10 })

      Row({ space: 10 }) {
        StatCard({ label: '本月收入', value: this.stats.income, color: '#22A06B' })
        StatCard({ label: '本月支出', value: this.stats.expend, color: '#E5484D' })
        StatCard({ label: '本月结余', value: this.stats.balance, color: this.stats.balance >= 0 ? '#22A06B' : '#E5484D' })
      }
      .width('100%')

      Column() {
        Text('支出分类占比').fontSize(13).fontColor('#41464F').width('100%')
        Row() {
          Stack() {
            Canvas(this.ctx)
              .width(160)
              .height(160)
              .onReady(() => {
                this.canvasReady = true;
                this.drawPie();
              })
            Column() {
              Text('总支出').fontSize(10).fontColor('#9AA0A6')
              Text('¥' + this.stats.expend.toFixed(2)).fontSize(12).fontColor('#1F2329').fontWeight(FontWeight.Medium)
            }
          }
          .width(160)
          .height(160)

          Column({ space: 6 }) {
            ForEach(this.stats.categories, (item: CategoryItem, index: number) => {
              Row({ space: 6 }) {
                Circle().width(8).height(8).fill(PIE_COLORS[index % PIE_COLORS.length])
                Text(item.name).fontSize(12).fontColor('#41464F')
                Blank()
                Text((item.percent * 100).toFixed(1) + '%').fontSize(11).fontColor('#6E7B91')
              }
              .width('100%')
            }, (item: CategoryItem) => item.name + '_' + item.percent)
            if (this.stats.categories.length === 0) {
              Text('本月还没有支出记录').fontSize(12).fontColor('#9AA0A6')
            }
          }
          .layoutWeight(1)
          .padding({ left: 8 })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .width('100%')
      .padding(14)
      .backgroundColor(Color.White)
      .borderRadius(12)

      Blank()

      Row({ space: 12 }) {
        Button('记一笔')
          .layoutWeight(1)
          .height(46)
          .backgroundColor('#3B6EF3')
          .onClick(() => {
            router.pushUrl({ url: 'pages/AddRecord', params: new RecordRouteParams(-1) });
          })
        Button('全部记录')
          .layoutWeight(1)
          .height(46)
          .backgroundColor('#E9EEFB')
          .fontColor('#3B6EF3')
          .onClick(() => {
            router.pushUrl({ url: 'pages/RecordList' });
          })
      }
      .width('100%')
      .margin({ bottom: 16 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16 })
    .backgroundColor('#F3F4F8')
  }
}

/** 汇总数字卡片：用 @Prop 接收数值，状态变化时能刷新 */
@Component
struct StatCard {
  @Prop label: string = '';
  @Prop value: number = 0;
  @Prop color: string = '#1F2329';

  build() {
    Column() {
      Text(this.label).fontSize(12).fontColor('#6E7B91')
      Text('¥' + this.value.toFixed(2))
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.color)
        .margin({ top: 6 })
    }
    .layoutWeight(1)
    .padding({ top: 14, bottom: 14 })
    .backgroundColor(Color.White)
    .borderRadius(12)
  }
}
